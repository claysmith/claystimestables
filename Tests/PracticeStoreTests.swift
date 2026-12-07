import XCTest
@testable import Clay_s_Times_Tables

@MainActor
final class PracticeStoreTests: XCTestCase {
    private func makeStore() -> (store: PracticeStore, defaults: UserDefaults, suite: String) {
        let suite = "PracticeStoreTests.\(UUID().uuidString)"
        guard let defaults = UserDefaults(suiteName: suite) else {
            fatalError("Unable to create test defaults")
        }
        defaults.removePersistentDomain(forName: suite)
        return (PracticeStore(defaults: defaults), defaults, suite)
    }

    private func removeDefaults(_ defaults: UserDefaults, suite: String) {
        defaults.removePersistentDomain(forName: suite)
    }

    func testFactKeysNormalizeOrder() {
        XCTAssertEqual(Fact.key(2, 5), "2×5")
        XCTAssertEqual(Fact.key(5, 2), "2×5")
        XCTAssertEqual(Fact(a: 5, b: 2).id, Fact(a: 2, b: 5).id)
    }

    func testCompletingLastFactSetsCompleted() {
        let (store, defaults, suite) = makeStore()
        defer { removeDefaults(defaults, suite: suite) }

        store.practiceFailed = true
        store.addWrong(2, 5)
        XCTAssertFalse(store.practiceCompleted)

        store.recordCorrect(2, 5)
        store.recordCorrect(5, 2)
        XCTAssertEqual(store.wrongCount, 1)
        XCTAssertFalse(store.practiceCompleted)

        store.recordCorrect(2, 5)
        XCTAssertTrue(store.wrongFacts.isEmpty)
        XCTAssertTrue(store.practiceCompleted)
    }

    func testWrongAnswerClearsCompletion() {
        let (store, defaults, suite) = makeStore()
        defer { removeDefaults(defaults, suite: suite) }

        store.practiceFailed = true
        store.addWrong(2, 5)
        store.recordCorrect(2, 5)
        store.recordCorrect(2, 5)
        store.recordCorrect(2, 5)
        XCTAssertTrue(store.practiceCompleted)

        store.addWrong(2, 5)
        XCTAssertFalse(store.practiceCompleted)
        XCTAssertEqual(store.wrongFacts[Fact.key(2, 5)]?.streak, 0)
    }

    func testOutOfRangeFactsAreNotActiveOrPracticeable() {
        let (store, defaults, suite) = makeStore()
        defer { removeDefaults(defaults, suite: suite) }

        store.addWrong(7, 3)
        store.minFactor = 5
        store.maxFactor = 12

        XCTAssertEqual(store.wrongCount, 0)
        XCTAssertEqual(store.wrongFacts.count, 1)
        XCTAssertNil(store.practiceFact())
        XCTAssertFalse(store.practiceCompleted)
    }

    func testPersistedStateRoundTrips() {
        let (store, defaults, suite) = makeStore()
        defer { removeDefaults(defaults, suite: suite) }

        store.practiceFailed = true
        store.minFactor = 3
        store.maxFactor = 9
        store.timerEnabled = true
        store.timerSeconds = 17
        store.addWrong(3, 9)

        let reloaded = PracticeStore(defaults: defaults)
        XCTAssertEqual(reloaded.minFactor, 3)
        XCTAssertEqual(reloaded.maxFactor, 9)
        XCTAssertTrue(reloaded.timerEnabled)
        XCTAssertEqual(reloaded.timerSeconds, 17)
        XCTAssertTrue(reloaded.practiceFailed)
        XCTAssertEqual(reloaded.wrongCount, 1)
        XCTAssertFalse(reloaded.practiceCompleted)
    }

    func testCompletedStatePersistsAfterReload() {
        let (store, defaults, suite) = makeStore()
        defer { removeDefaults(defaults, suite: suite) }

        store.addWrong(2, 5)
        store.recordCorrect(2, 5)
        store.recordCorrect(2, 5)
        store.recordCorrect(2, 5)
        XCTAssertTrue(store.practiceCompleted)

        let reloaded = PracticeStore(defaults: defaults)
        XCTAssertTrue(reloaded.wrongFacts.isEmpty)
        XCTAssertTrue(reloaded.practiceCompleted)
    }

    func testResetAllClearsTrackedAndCompletedState() {
        let (store, defaults, suite) = makeStore()
        defer { removeDefaults(defaults, suite: suite) }

        store.practiceFailed = true
        store.addWrong(2, 5)
        store.recordCorrect(2, 5)
        store.recordCorrect(2, 5)
        store.recordCorrect(2, 5)
        XCTAssertTrue(store.practiceCompleted)

        store.resetAll()

        XCTAssertTrue(store.wrongFacts.isEmpty)
        XCTAssertFalse(store.practiceFailed)
        XCTAssertFalse(store.practiceCompleted)
    }

    func testLegacyStateWithoutCompletionFieldLoads() {
        let suite = "PracticeStoreTests.\(UUID().uuidString)"
        guard let defaults = UserDefaults(suiteName: suite) else {
            XCTFail("Unable to create test defaults")
            return
        }
        defer { defaults.removePersistentDomain(forName: suite) }

        let legacyJSON = """
        {
          "wrongFacts": { "2×5": { "a": 2, "b": 5, "streak": 0 } },
          "practiceFailed": true,
          "minFactor": 1,
          "maxFactor": 12,
          "timerEnabled": false,
          "timerSeconds": 5
        }
        """
        defaults.set(Data(legacyJSON.utf8), forKey: "@times-tables/practice/v1")

        let store = PracticeStore(defaults: defaults)
        XCTAssertEqual(store.wrongCount, 1)
        XCTAssertFalse(store.practiceCompleted)
    }

    func testTimerIsClampedAndInvalidRangeFallsBack() {
        let suite = "PracticeStoreTests.\(UUID().uuidString)"
        guard let defaults = UserDefaults(suiteName: suite) else {
            XCTFail("Unable to create test defaults")
            return
        }
        defer { defaults.removePersistentDomain(forName: suite) }

        let invalidJSON = """
        {
          "wrongFacts": {},
          "practiceFailed": false,
          "practiceCompleted": false,
          "minFactor": 5,
          "maxFactor": 5,
          "timerEnabled": true,
          "timerSeconds": 99
        }
        """
        defaults.set(Data(invalidJSON.utf8), forKey: "@times-tables/practice/v1")

        let store = PracticeStore(defaults: defaults)
        XCTAssertEqual(store.minFactor, 1)
        XCTAssertEqual(store.maxFactor, 12)
        XCTAssertEqual(store.timerSeconds, 30)
    }
}

@MainActor
final class AnswerInputTests: XCTestCase {
    func testNormalizesDecimalDigitsToASCIIAndCapsAtFour() {
        XCTAssertEqual(AnswerInput.sanitize("12a34"), "1234")
        XCTAssertEqual(AnswerInput.sanitize("١٢٣"), "123")
        XCTAssertEqual(AnswerInput.sanitize("１２３"), "123")
        XCTAssertEqual(AnswerInput.sanitize("12345"), "1234")
        XCTAssertEqual(AnswerInput.sanitize(""), "")
    }
}
