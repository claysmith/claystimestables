import SwiftUI

struct PracticeView: View {
    @EnvironmentObject private var practice: PracticeStore
    @EnvironmentObject private var theme: ThemeStore
    @Environment(\.colorScheme) private var colorScheme
    @FocusState private var answerFocused: Bool

    @State private var num1 = 1
    @State private var num2 = 1
    @State private var answer = ""
    @State private var submitted = false
    @State private var correctCount = 0
    @State private var totalCount = 0
    @State private var allDone = false
    @State private var timeLeft = 0
    @State private var questionID = 0
    @State private var didStart = false

    private var palette: Palette { theme.palette(for: colorScheme) }

    private var correctAnswer: Int { num1 * num2 }
    private var isCorrect: Bool { Int(answer) == correctAnswer }
    private var isMasteredScreen: Bool {
        practice.practiceFailed
            && practice.wrongCount == 0
            && practice.practiceCompleted
            && allDone
    }
    private var isEmptyPracticeScreen: Bool {
        practice.practiceFailed
            && practice.wrongCount == 0
            && !practice.practiceCompleted
            && allDone
    }
    private var isPracticeSummaryScreen: Bool {
        isMasteredScreen || isEmptyPracticeScreen
    }

    private var percentage: Int {
        guard totalCount > 0 else { return 0 }
        return Int((Double(correctCount) / Double(totalCount) * 100).rounded(.down))
    }

    private var doneCondition: Bool {
        practice.practiceFailed && practice.wrongCount == 0
    }

    private var timerFraction: Double {
        guard practice.timerEnabled, !submitted, practice.timerSeconds > 0 else { return 0 }
        return Double(timeLeft) / Double(practice.timerSeconds)
    }

    private var timerColor: Color {
        if timerFraction > 0.5 { return .correct }
        if timerFraction > 0.25 { return .timerWarning }
        return .incorrect
    }

    private var timerTaskID: String {
        "\(questionID)-\(practice.timerEnabled)-\(practice.timerSeconds)-\(submitted)"
    }

    var body: some View {
        Group {
            if isMasteredScreen {
                masteredView
            } else if isEmptyPracticeScreen {
                emptyPracticeView
            } else {
                quizView
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(palette.background.ignoresSafeArea())
        .onAppear {
            guard !didStart else { return }
            didStart = true
            startRandomQuestion()
        }
        .onChange(of: practice.minFactor) { _, _ in startRandomQuestion() }
        .onChange(of: practice.maxFactor) { _, _ in startRandomQuestion() }
        .onChange(of: practice.timerEnabled) { _, _ in resetTimer() }
        .onChange(of: practice.timerSeconds) { _, _ in resetTimer() }
        .onChange(of: doneCondition, initial: true) { _, newValue in allDone = newValue }
        .task(id: timerTaskID) { await runTimer() }
        #if os(iOS)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Submit") { submit() }
                    .disabled(answer.isEmpty || submitted)
            }
        }
        #endif
    }

    private var quizView: some View {
        VStack(spacing: 0) {
            header

            VStack(spacing: 16) {
                Text(practice.practiceFailed ? "Practice" : "What is")
                    .font(.system(size: 20))
                    .foregroundStyle(palette.text)

                Text("\(num1) × \(num2)")
                    .font(.system(size: 48, weight: .semibold))
                    .monospacedDigit()
                    .foregroundStyle(palette.text)

                answerField

                if submitted {
                    Text(feedbackText)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(isCorrect ? Color.correct : Color.incorrect)

                    FilledButton(title: "Next →", palette: palette) {
                        nextQuestion()
                    }
                } else {
                    FilledButton(title: "Submit", palette: palette) {
                        submit()
                    }
                    .disabled(answer.isEmpty)
                    .opacity(answer.isEmpty ? 0.5 : 1)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(maxWidth: 800)
        .padding(.horizontal, 24)
    }

    private var header: some View {
        VStack(spacing: 4) {
            Text(practice.practiceFailed ? "Practice Failed" : "Clay's Times Tables")
                .font(.system(size: 32, weight: .semibold))
                .foregroundStyle(palette.text)
                .multilineTextAlignment(.center)

            HStack(spacing: 4) {
                Text("\(practice.minFactor)–\(practice.maxFactor)")
                Text("·")
                Text("✓ \(correctCount)/\(totalCount)")
                if totalCount > 0 {
                    Text("\(percentage)%")
                }
                if practice.practiceFailed && practice.wrongCount > 0 {
                    Text("\(practice.wrongCount) left")
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(
                            palette.backgroundElement,
                            in: RoundedRectangle(cornerRadius: 8)
                        )
                }
            }
            .font(.system(size: 14, weight: .medium))
            .foregroundStyle(palette.text)

            if practice.timerEnabled && !submitted {
                timerBar
                    .padding(.top, 4)
                    .padding(.horizontal, 24)
            }
        }
        .padding(.vertical, 24)
        .frame(maxWidth: .infinity)
    }

    private var timerBar: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.gray.opacity(0.3))

                Capsule()
                    .fill(timerColor)
                    .frame(width: proxy.size.width * timerFraction)
            }
        }
        .frame(height: 4)
    }

    private var answerField: some View {
        TextField("?", text: $answer)
            .focused($answerFocused)
            .font(.system(size: 48, weight: .semibold))
            .multilineTextAlignment(.center)
            .foregroundStyle(palette.text)
            .frame(width: 200, height: 80)
            .background(palette.backgroundElement, in: RoundedRectangle(cornerRadius: 24))
            .overlay {
                RoundedRectangle(cornerRadius: 24)
                    .strokeBorder(borderColor, lineWidth: 2)
            }
            .disabled(submitted)
            .onSubmit(submit)
            .onChange(of: answer) { _, newValue in
                let digits = AnswerInput.sanitize(newValue)
                if digits != newValue {
                    answer = digits
                }
            }
            #if os(iOS)
            .keyboardType(.numberPad)
            #endif
    }

    private var borderColor: Color {
        guard submitted else { return palette.backgroundSelected }
        return isCorrect ? .correct : .incorrect
    }

    private var feedbackText: String {
        if isCorrect {
            return "✓ Correct!"
        }
        if answer.isEmpty {
            return "⏱ \(num1) × \(num2) = \(correctAnswer)"
        }
        return "\(num1) × \(num2) = \(correctAnswer)"
    }

    private var masteredView: some View {
        VStack(spacing: 16) {
            Text("All mastered!")
                .font(.system(size: 48, weight: .semibold))
                .foregroundStyle(palette.text)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.8)

            Text("You got every fact right 3 times. Tap Normal practice to keep going, or reset practice progress from Settings.")
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(palette.text)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)

            FilledButton(title: "Normal practice", palette: palette) {
                allDone = false
                startRandomQuestion()
            }
            .padding(.top, 8)
        }
        .frame(maxWidth: 800)
        .padding(24)
    }

    private var emptyPracticeView: some View {
        VStack(spacing: 16) {
            Text("No facts to practice")
                .font(.system(size: 40, weight: .semibold))
                .foregroundStyle(palette.text)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.8)

            Text(emptyPracticeMessage)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(palette.text)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)

            FilledButton(title: "Normal practice", palette: palette) {
                allDone = false
                startRandomQuestion()
            }
            .padding(.top, 8)
        }
        .frame(maxWidth: 800)
        .padding(24)
    }

    private var emptyPracticeMessage: String {
        if practice.wrongFacts.isEmpty {
            return "Answer some questions in normal practice first. Any mistakes will appear here for extra practice."
        }
        return "No tracked facts are inside the \(practice.minFactor)–\(practice.maxFactor) range. Adjust the range in Settings to practice them."
    }

    private func randomFactor() -> Int {
        Int.random(in: practice.minFactor...practice.maxFactor)
    }

    private func startRandomQuestion() {
        questionID += 1
        num1 = randomFactor()
        num2 = randomFactor()
        clearAnswer()
    }

    private func nextQuestion() {
        questionID += 1

        if
            practice.practiceFailed,
            practice.wrongCount > 0,
            let fact = practice.practiceFact()
        {
            num1 = fact.a
            num2 = fact.b
        } else {
            num1 = randomFactor()
            num2 = randomFactor()
        }

        clearAnswer()
    }

    private func clearAnswer() {
        answer = ""
        submitted = false
        answerFocused = false
        resetTimer()
    }

    private func resetTimer() {
        timeLeft = practice.timerEnabled ? practice.timerSeconds : 0
    }

    private func submit() {
        guard !submitted, !answer.isEmpty else { return }

        answerFocused = false
        submitted = true
        totalCount += 1

        if isCorrect {
            correctCount += 1
            if practice.practiceFailed {
                practice.recordCorrect(num1, num2)
            }
        } else {
            practice.addWrong(num1, num2)
        }
    }

    private func handleTimeout() {
        guard !submitted else { return }

        answerFocused = false
        submitted = true
        totalCount += 1
        practice.addWrong(num1, num2)
    }

    private func runTimer() async {
        guard practice.timerEnabled, !submitted, !isPracticeSummaryScreen else { return }

        while !Task.isCancelled, !submitted, timeLeft > 0 {
            try? await Task.sleep(for: .seconds(1))
            guard !Task.isCancelled, !submitted, !isPracticeSummaryScreen else { return }
            timeLeft = max(0, timeLeft - 1)
        }

        guard
            !Task.isCancelled,
            !submitted,
            practice.timerEnabled,
            timeLeft == 0,
            !isPracticeSummaryScreen
        else {
            return
        }

        handleTimeout()
    }
}
