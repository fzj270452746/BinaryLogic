import Foundation

class Game_SessionTemplate {
    let mode: Game_Mode
    private let config: Core_ConfigReader
    private let logicQueue: DispatchQueue
    private var timer: DispatchSourceTimer?

    private(set) var selectedOperation: Game_LogicOperation
    private(set) var question: Game_Question? {
        didSet { NotificationCenter.default.post(name: .gameQuestionChanged, object: self, userInfo: ["question": question as Any]) }
    }
    private(set) var input: [Game_BinaryTile] = [] {
        didSet { NotificationCenter.default.post(name: .gameInputChanged, object: self, userInfo: ["input": input]) }
    }
    private(set) var score: Int = 0 {
        didSet { NotificationCenter.default.post(name: .gameScoreChanged, object: self, userInfo: ["score": score]) }
    }
    private(set) var combo: Int = 0 {
        didSet { NotificationCenter.default.post(name: .gameComboChanged, object: self, userInfo: ["combo": combo]) }
    }
    private(set) var bestCombo: Int = 0
    private(set) var secondsRemaining: Int = 0 {
        didSet { NotificationCenter.default.post(name: .gameTimerChanged, object: self, userInfo: ["seconds": secondsRemaining]) }
    }
    private(set) var ended: Bool = false

    init(mode: Game_Mode, operation: Game_LogicOperation, config: Core_ConfigReader) {
        self.mode = mode
        selectedOperation = operation
        self.config = config
        logicQueue = DispatchQueue(label: config.string(for: "game.queue.logic"), qos: .userInteractive)
    }

    final func sessionStarted() {
        setUp()
        run()
    }

    final func tileSubmitted(_ tile: Game_BinaryTile) {
        logicQueue.async { [weak self] in
            guard let self = self, self.ended == false, let question = self.question else { return }
            self.input.append(tile)
            if self.input.count == question.answer.count {
                self.answerValidated(input: self.input, expected: question.answer)
            }
        }
    }

    final func undoLastTile() {
        logicQueue.async { [weak self] in
            guard let self = self, self.ended == false, self.input.isEmpty == false else { return }
            self.input.removeLast()
        }
    }

    final func sessionStopped() {
        logicQueue.async { [weak self] in
            guard let self = self else { return }
            self.timer?.cancel()
            self.timer = nil
            self.ended = true
        }
    }

    func levelMade() -> Game_Level {
        let levelIndex = max(score / max(config.int(for: "game.level.stepScore"), config.int(for: "game.score.base")), config.int(for: "game.level.initialDifficulty"))
        let bitCount = min(config.int(for: "game.level.initialBits") + levelIndex, config.int(for: "game.level.maxBits"))
        return Game_LevelBuilder()
            .withSize(bitCount)
            .withDifficulty(levelIndex)
            .withTimeLimit(config.int(for: "game.mode.timeAttack.seconds"))
            .withOperations(operationsAvailable())
            .withScoreBase(config.int(for: "game.score.base"))
            .build()
    }

    func operationsAvailable() -> [Game_LogicOperation] {
        [selectedOperation]
    }

    func setUp() {
        score = Int()
        combo = Int()
        bestCombo = Int()
        ended = false
        secondsRemaining = config.int(for: "game.mode.timeAttack.seconds")
    }

    func run() {
        questionAdvanced()
    }

    func tearDown() {
        timer?.cancel()
        timer = nil
        ended = true
        DispatchQueue.main.async {
            NotificationCenter.default.post(name: .gameSessionEnded, object: self, userInfo: [
                "mode": self.mode.rawValue,
                "operation": self.selectedOperation.rawValue,
                "score": self.score,
                "combo": self.bestCombo
            ])
        }
    }

    func pointsMade(level: Game_Level) -> Int {
        let comboMultiplier: Int
        if combo >= config.int(for: "game.combo.twenty") {
            comboMultiplier = config.int(for: "game.combo.twentyMultiplier")
        } else if combo >= config.int(for: "game.combo.ten") {
            comboMultiplier = config.int(for: "game.combo.tenMultiplier")
        } else if combo >= config.int(for: "game.combo.five") {
            comboMultiplier = config.int(for: "game.combo.fiveMultiplier")
        } else {
            comboMultiplier = config.int(for: "game.combo.baseMultiplier")
        }
        return level.scoreBase * max(level.bitCount / config.int(for: "game.level.initialBits"), config.int(for: "game.combo.baseMultiplier")) * comboMultiplier
    }

    func questionAdvanced() {
        input.removeAll()
        let level = levelMade()
        let operations = level.operations.isEmpty ? [selectedOperation] : level.operations
        let operation = operations.randomElement() ?? selectedOperation
        selectedOperation = operation
        let first = bitsMade(count: level.bitCount)
        let secondCandidate = bitsMade(count: level.bitCount)
        let visibleSecond = operation == .not ? [] : secondCandidate
        let answer = operation.result(first: first, second: secondCandidate)
        question = Game_Question(id: UUID(), operation: operation, first: first, second: visibleSecond, answer: answer, level: level)
    }

    func answerValidated(input: [Game_BinaryTile], expected: [Game_BinaryTile]) {
        if input == expected {
            combo += config.int(for: "game.combo.increment")
            bestCombo = max(bestCombo, combo)
            score += pointsMade(level: question?.level ?? levelMade())
            DispatchQueue.main.async {
                NotificationCenter.default.post(name: .audioCueRequested, object: nil, userInfo: ["cue": "correct"])
                NotificationCenter.default.post(name: .gameAnswerAccepted, object: self, userInfo: ["score": self.score])
            }
            questionAdvanced()
        } else {
            combo = Int()
            DispatchQueue.main.async {
                NotificationCenter.default.post(name: .audioCueRequested, object: nil, userInfo: ["cue": "wrong"])
            }
            tearDown()
        }
    }

    func timerStarted() {
        timer?.cancel()
        let newTimer = DispatchSource.makeTimerSource(queue: logicQueue)
        newTimer.schedule(deadline: .now() + config.double(for: "game.timer.tick"), repeating: config.double(for: "game.timer.tick"))
        newTimer.setEventHandler { [weak self] in
            guard let self = self, self.ended == false else { return }
            self.secondsRemaining -= self.config.int(for: "game.timer.decrement")
            if self.secondsRemaining <= Int() {
                self.tearDown()
            }
        }
        timer = newTimer
        newTimer.resume()
    }

    private func bitsMade(count: Int) -> [Game_BinaryTile] {
        (0..<count).map { _ in Bool.random() ? .one : .zero }
    }
}

final class Game_ClassicSession: Game_SessionTemplate {
    override func operationsAvailable() -> [Game_LogicOperation] {
        [selectedOperation]
    }
}

final class Game_ChallengeSession: Game_SessionTemplate {
    override func operationsAvailable() -> [Game_LogicOperation] {
        Game_LogicOperation.allCases
    }
}

final class Game_TimeAttackSession: Game_SessionTemplate {
    override func run() {
        timerStarted()
        questionAdvanced()
    }

    override func answerValidated(input: [Game_BinaryTile], expected: [Game_BinaryTile]) {
        if input == expected {
            super.answerValidated(input: input, expected: expected)
        } else {
            NotificationCenter.default.post(name: .audioCueRequested, object: nil, userInfo: ["cue": "wrong"])
            questionAdvanced()
        }
    }

    override func operationsAvailable() -> [Game_LogicOperation] {
        Game_LogicOperation.allCases
    }
}
