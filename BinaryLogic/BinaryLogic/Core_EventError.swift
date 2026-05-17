import Foundation

extension Notification.Name {
    static let gameScoreChanged = Notification.Name("game.score.changed")
    static let gameComboChanged = Notification.Name("game.combo.changed")
    static let gameQuestionChanged = Notification.Name("game.question.changed")
    static let gameInputChanged = Notification.Name("game.input.changed")
    static let gameAnswerAccepted = Notification.Name("game.answer.accepted")
    static let gameSessionEnded = Notification.Name("game.session.ended")
    static let gameStorageFailed = Notification.Name("game.storage.failed")
    static let gameTimerChanged = Notification.Name("game.timer.changed")
    static let audioCueRequested = Notification.Name("audio.cue.requested")
}

protocol Core_GameErrorProtocol: Error {
    var code: Int { get }
    var recovery: String? { get }
    var context: [String: Any] { get }
}

enum Core_StorageError: Core_GameErrorProtocol {
    case modelMissing([String: Any])
    case storeLoadFailed([String: Any])
    case saveFailed([String: Any])

    var code: Int {
        switch self {
        case .modelMissing: return Core_ConfigReader().int(for: "game.error.storage.modelMissing")
        case .storeLoadFailed: return Core_ConfigReader().int(for: "game.error.storage.storeLoadFailed")
        case .saveFailed: return Core_ConfigReader().int(for: "game.error.storage.saveFailed")
        }
    }

    var recovery: String? { "Restart the app and keep playing; local ranking writes will retry on the next score." }

    var context: [String: Any] {
        switch self {
        case .modelMissing(let context), .storeLoadFailed(let context), .saveFailed(let context): return context
        }
    }
}

enum Core_AudioError: Core_GameErrorProtocol {
    case assetMissing([String: Any])
    case playerCreationFailed([String: Any])

    var code: Int {
        switch self {
        case .assetMissing: return Core_ConfigReader().int(for: "game.error.audio.assetMissing")
        case .playerCreationFailed: return Core_ConfigReader().int(for: "game.error.audio.playerCreationFailed")
        }
    }

    var recovery: String? { "The game continues silently for this cue." }
    var context: [String: Any] {
        switch self {
        case .assetMissing(let context), .playerCreationFailed(let context): return context
        }
    }
}

enum Game_LogicError: Core_GameErrorProtocol {
    case invalidOperation([String: Any])
    case invalidBit([String: Any])

    var code: Int {
        switch self {
        case .invalidOperation: return Core_ConfigReader().int(for: "game.error.logic.invalidOperation")
        case .invalidBit: return Core_ConfigReader().int(for: "game.error.logic.invalidBit")
        }
    }

    var recovery: String? { "The current question is skipped and a fresh binary problem is generated." }
    var context: [String: Any] {
        switch self {
        case .invalidOperation(let context), .invalidBit(let context): return context
        }
    }
}

enum Core_AppError: Core_GameErrorProtocol {
    case storage(Core_StorageError)
    case audio(Core_AudioError)
    case logic(Game_LogicError)

    var code: Int {
        switch self {
        case .storage(let error): return error.code
        case .audio(let error): return error.code
        case .logic(let error): return error.code
        }
    }

    var recovery: String? {
        switch self {
        case .storage(let error): return error.recovery
        case .audio(let error): return error.recovery
        case .logic(let error): return error.recovery
        }
    }

    var context: [String: Any] {
        switch self {
        case .storage(let error): return error.context
        case .audio(let error): return error.context
        case .logic(let error): return error.context
        }
    }
}
