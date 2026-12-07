import Foundation

enum AnswerInput {
    static let maxDigits = 4

    static func sanitize(_ input: String) -> String {
        let digits = input.compactMap { character -> Character? in
            guard let value = character.wholeNumberValue, (0...9).contains(value) else {
                return nil
            }
            return Character(String(value))
        }
        return String(digits.prefix(maxDigits))
    }
}
