import Foundation

final class UI_GameViewModel {
    private let services: App_ServiceRegistry
    private var tokens: [NSObjectProtocol] = []
    private var session: Game_SessionTemplate?

    private(set) var mode: Game_Mode = .classic
    private(set) var operation: Game_LogicOperation = .and
    private(set) var question: Game_Question?
    private(set) var input: [Game_BinaryTile] = []
    private(set) var score: Int = 0
    private(set) var combo: Int = 0
    private(set) var secondsRemaining: Int = 0
    private(set) var summary: UI_GameSummary?

    var titleText: String { "Mahjong Binary Logic" }
    var operationText: String { question?.operation.rawValue ?? operation.rawValue }
    var scoreText: String { "SCORE \(score)" }
    var comboText: String { "COMBO \(combo)" }
    var timerText: String { mode == .timeAttack ? "TIME \(secondsRemaining)" : "STREAK RUN" }
    var isSoundEnabled: Bool { services.audio.isEnabled }
    var isUndoAvailable: Bool { input.isEmpty == false }
    var firstTiles: [Game_BinaryTile] { question?.first ?? [] }
    var secondTiles: [Game_BinaryTile] { question?.second ?? [] }
    var inputTiles: [Game_BinaryTile] { input }
    var answerSlots: [Int] { Array(0..<(question?.answer.count ?? services.config.int(for: "game.level.initialBits"))) }
    var leaderboard: [Core_LeaderboardEntry] { services.persistence.leaderboardFetched(mode: mode, limit: services.config.int(for: "game.leaderboard.limit")) }

    func leaderboardEntries(mode: Game_Mode?) -> [Core_LeaderboardEntry] {
        services.persistence.leaderboardFetched(mode: mode, limit: services.config.int(for: "game.leaderboard.limit"))
    }

    init(services: App_ServiceRegistry) {
        self.services = services
        observersRegistered()
    }

    deinit {
        tokens.forEach(NotificationCenter.default.removeObserver)
    }

    func sessionStarted(mode: Game_Mode, operation: Game_LogicOperation) {
        self.mode = mode
        self.operation = operation
        summary = nil
        let newSession: Game_SessionTemplate
        switch mode {
        case .classic:
            newSession = Game_ClassicSession(mode: mode, operation: operation, config: services.config)
        case .challenge:
            newSession = Game_ChallengeSession(mode: mode, operation: operation, config: services.config)
        case .timeAttack:
            newSession = Game_TimeAttackSession(mode: mode, operation: operation, config: services.config)
        }
        session = newSession
        newSession.sessionStarted()
    }

    func tileSubmitted(_ tile: Game_BinaryTile) {
        session?.tileSubmitted(tile)
        NotificationCenter.default.post(name: .audioCueRequested, object: nil, userInfo: ["cue": "tap"])
    }

    func undoTile() {
        session?.undoLastTile()
        NotificationCenter.default.post(name: .audioCueRequested, object: nil, userInfo: ["cue": "tap"])
    }

    func toggleSound() {
        services.audio.isEnabled.toggle()
    }

    func sessionStopped() {
        session?.sessionStopped()
    }

    func sessionRestarted() {
        sessionStarted(mode: mode, operation: operation)
    }

    func summaryClosed() {
        summary = nil
        changedPosted()
    }

    private func observersRegistered() {
        let center = NotificationCenter.default
        tokens.append(center.addObserver(forName: Notification.Name("core.audio.enabled.changed"), object: nil, queue: .main) { [weak self] _ in
            self?.changedPosted()
        })
        tokens.append(center.addObserver(forName: .gameQuestionChanged, object: nil, queue: .main) { [weak self] note in
            guard self?.sessionMatches(note) == true else { return }
            self?.question = note.userInfo?["question"] as? Game_Question
            self?.changedPosted()
        })
        tokens.append(center.addObserver(forName: .gameInputChanged, object: nil, queue: .main) { [weak self] note in
            guard self?.sessionMatches(note) == true else { return }
            self?.input = note.userInfo?["input"] as? [Game_BinaryTile] ?? []
            self?.changedPosted()
        })
        tokens.append(center.addObserver(forName: .gameScoreChanged, object: nil, queue: .main) { [weak self] note in
            guard self?.sessionMatches(note) == true else { return }
            self?.score = note.userInfo?["score"] as? Int ?? Int()
            self?.changedPosted()
        })
        tokens.append(center.addObserver(forName: .gameComboChanged, object: nil, queue: .main) { [weak self] note in
            guard self?.sessionMatches(note) == true else { return }
            self?.combo = note.userInfo?["combo"] as? Int ?? Int()
            self?.changedPosted()
        })
        tokens.append(center.addObserver(forName: .gameTimerChanged, object: nil, queue: .main) { [weak self] note in
            guard self?.sessionMatches(note) == true else { return }
            self?.secondsRemaining = note.userInfo?["seconds"] as? Int ?? Int()
            self?.changedPosted()
        })
        tokens.append(center.addObserver(forName: .gameSessionEnded, object: nil, queue: .main) { [weak self] note in
            guard let self = self else { return }
            guard self.sessionMatches(note) else { return }
            let finalScore = note.userInfo?["score"] as? Int ?? self.score
            let finalCombo = note.userInfo?["combo"] as? Int ?? self.combo
            self.summary = UI_GameSummary(score: finalScore, combo: finalCombo, mode: self.mode, operation: self.operation)
            self.services.persistence.scoreRecorded(playerName: self.services.config.string(for: "game.player.defaultName"), mode: self.mode, operation: self.operation, score: finalScore, combo: finalCombo)
            NotificationCenter.default.post(name: .audioCueRequested, object: nil, userInfo: ["cue": "end"])
            self.changedPosted()
        })
        tokens.append(center.addObserver(forName: .gameStorageFailed, object: nil, queue: .main) { _ in
            NotificationCenter.default.post(name: .audioCueRequested, object: nil, userInfo: ["cue": "wrong"])
        })
    }

    private func sessionMatches(_ note: Notification) -> Bool {
        guard let noteSession = note.object as? Game_SessionTemplate else { return false }
        guard let session = session else { return false }
        return noteSession === session
    }

    private func changedPosted() {
        NotificationCenter.default.post(name: Notification.Name("ui.viewmodel.changed"), object: self)
    }
}

struct UI_GameSummary: Equatable {
    let score: Int
    let combo: Int
    let mode: Game_Mode
    let operation: Game_LogicOperation

    static let empty = UI_GameSummary(score: Int(), combo: Int(), mode: .classic, operation: .and)
}
