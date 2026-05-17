import Foundation

enum Game_Mode: String, CaseIterable, Identifiable {
    case classic = "Classic"
    case challenge = "Challenge"
    case timeAttack = "Time Attack"

    var id: String { rawValue }
}

enum Game_LogicOperation: String, CaseIterable, Identifiable {
    case and = "AND"
    case or = "OR"
    case xor = "XOR"
    case not = "NOT"

    var id: String { rawValue }

    func result(first: [Game_BinaryTile], second: [Game_BinaryTile]) -> [Game_BinaryTile] {
        switch self {
        case .and:
            return zip(first, second).map { $0 == .one && $1 == .one ? .one : .zero }
        case .or:
            return zip(first, second).map { $0 == .one || $1 == .one ? .one : .zero }
        case .xor:
            return zip(first, second).map { $0 != $1 ? .one : .zero }
        case .not:
            return first.map { $0 == .one ? .zero : .one }
        }
    }
}

enum Game_BinaryTile: Int, CaseIterable, Identifiable {
    case zero = 0
    case one = 1

    var id: Int { rawValue }
    var title: String { self == .one ? "ZHONG" : "FA" }
    var assetName: String { self == .one ? "binlogin_red" : "binlogin_green" }
    var bit: String { String(rawValue) }
}

struct Game_Question: Identifiable, Equatable {
    let id: UUID
    let operation: Game_LogicOperation
    let first: [Game_BinaryTile]
    let second: [Game_BinaryTile]
    let answer: [Game_BinaryTile]
    let level: Game_Level

    var firstBits: String { first.map(\.bit).joined() }
    var secondBits: String { second.map(\.bit).joined() }
    var answerBits: String { answer.map(\.bit).joined() }
}

struct Game_Level: Equatable {
    let bitCount: Int
    let difficulty: Int
    let timeLimit: Int
    let operations: [Game_LogicOperation]
    let scoreBase: Int
}

final class Game_LevelBuilder {
    private var bitCount = Core_ConfigReader().int(for: "game.level.initialBits")
    private var difficulty = Core_ConfigReader().int(for: "game.level.initialDifficulty")
    private var timeLimit = Core_ConfigReader().int(for: "game.mode.timeAttack.seconds")
    private var operations: [Game_LogicOperation] = [.and]
    private var scoreBase = Core_ConfigReader().int(for: "game.score.base")

    func withSize(_ bitCount: Int) -> Game_LevelBuilder {
        self.bitCount = bitCount
        return self
    }

    func withDifficulty(_ difficulty: Int) -> Game_LevelBuilder {
        self.difficulty = difficulty
        return self
    }

    func withTimeLimit(_ seconds: Int) -> Game_LevelBuilder {
        timeLimit = seconds
        return self
    }

    func withOperations(_ operations: [Game_LogicOperation]) -> Game_LevelBuilder {
        self.operations = operations
        return self
    }

    func withScoreBase(_ scoreBase: Int) -> Game_LevelBuilder {
        self.scoreBase = scoreBase
        return self
    }

    func build() -> Game_Level {
        Game_Level(bitCount: bitCount, difficulty: difficulty, timeLimit: timeLimit, operations: operations, scoreBase: scoreBase)
    }
}
