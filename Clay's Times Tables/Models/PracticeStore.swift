import Combine
import Foundation

@MainActor
final class PracticeStore: ObservableObject {
    @Published var wrongFacts: [String: Fact] = [:] { didSet { save() } }
    @Published var practiceFailed = false { didSet { save() } }
    @Published var practiceCompleted = false { didSet { save() } }
    @Published var minFactor = 1 { didSet { save() } }
    @Published var maxFactor = 12 { didSet { save() } }
    @Published var timerEnabled = false { didSet { save() } }
    @Published var timerSeconds = 5 { didSet { save() } }

    private let defaults: UserDefaults
    private static let storageKey = "@times-tables/practice/v1"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        guard
            let data = defaults.data(forKey: Self.storageKey),
            let state = try? JSONDecoder().decode(PracticeStorageState.self, from: data)
        else {
            return
        }

        if state.minFactor >= 1, state.maxFactor <= 20, state.minFactor < state.maxFactor {
            minFactor = state.minFactor
            maxFactor = state.maxFactor
        }

        var normalized: [String: Fact] = [:]
        for fact in state.wrongFacts.values
        where fact.a >= 1 && fact.a <= 20 && fact.b >= 1 && fact.b <= 20 && fact.streak >= 0 {
            normalized[Fact.key(fact.a, fact.b)] = Fact(
                a: fact.a,
                b: fact.b,
                streak: fact.streak
            )
        }
        wrongFacts = normalized

        practiceFailed = state.practiceFailed
        practiceCompleted = (state.practiceCompleted ?? false) && normalized.isEmpty
        timerEnabled = state.timerEnabled
        timerSeconds = min(30, max(3, state.timerSeconds))
    }

    var activeWrongFacts: [String: Fact] {
        wrongFacts.filter { $0.value.low >= minFactor && $0.value.high <= maxFactor }
    }

    var wrongCount: Int {
        activeWrongFacts.count
    }

    func addWrong(_ a: Int, _ b: Int) {
        wrongFacts[Fact.key(a, b)] = Fact(a: a, b: b, streak: 0)
        practiceCompleted = false
    }

    func recordCorrect(_ a: Int, _ b: Int) {
        let key = Fact.key(a, b)
        guard let existing = wrongFacts[key] else { return }

        let streak = existing.streak + 1
        if streak >= 3 {
            wrongFacts.removeValue(forKey: key)
            practiceCompleted = wrongFacts.isEmpty
        } else {
            wrongFacts[key] = Fact(a: existing.a, b: existing.b, streak: streak)
            practiceCompleted = false
        }
    }

    func practiceFact() -> (a: Int, b: Int)? {
        guard let fact = activeWrongFacts.values.randomElement() else { return nil }
        return Bool.random() ? (fact.a, fact.b) : (fact.b, fact.a)
    }

    func resetAll() {
        wrongFacts = [:]
        practiceFailed = false
        practiceCompleted = false
    }

    private func save() {
        let state = PracticeStorageState(
            wrongFacts: wrongFacts,
            practiceFailed: practiceFailed,
            practiceCompleted: practiceCompleted,
            minFactor: minFactor,
            maxFactor: maxFactor,
            timerEnabled: timerEnabled,
            timerSeconds: timerSeconds
        )
        guard let data = try? JSONEncoder().encode(state) else { return }
        defaults.set(data, forKey: Self.storageKey)
    }
}

private struct PracticeStorageState: Codable {
    var wrongFacts: [String: Fact]
    var practiceFailed: Bool
    var practiceCompleted: Bool?
    var minFactor: Int
    var maxFactor: Int
    var timerEnabled: Bool
    var timerSeconds: Int
}
