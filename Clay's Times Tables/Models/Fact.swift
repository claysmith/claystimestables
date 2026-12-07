import Foundation

struct Fact: Codable, Identifiable, Hashable {
    let a: Int
    let b: Int
    var streak: Int

    init(a: Int, b: Int, streak: Int = 0) {
        self.a = a
        self.b = b
        self.streak = streak
    }

    var id: String { Self.key(a, b) }
    var low: Int { min(a, b) }
    var high: Int { max(a, b) }

    /// Normalizes order so 2×5 and 5×2 share one key.
    static func key(_ a: Int, _ b: Int) -> String {
        "\(min(a, b))×\(max(a, b))"
    }
}
