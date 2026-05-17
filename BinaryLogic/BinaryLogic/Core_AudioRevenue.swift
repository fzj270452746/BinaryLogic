import AVFoundation
import Foundation

struct Core_SoundPool {
    var players: [AVAudioPlayer]
    var cursor: Int

    mutating func playerReady() -> AVAudioPlayer? {
        guard players.isEmpty == false else { return nil }
        let total = players.count
        for offset in 0..<total {
            let index = (cursor + offset) % total
            let player = players[index]
            if player.isPlaying == false {
                cursor = (index + 1) % total
                player.currentTime = TimeInterval()
                player.prepareToPlay()
                return player
            }
        }
        return nil
    }
}

final class Core_AudioService {
    private let config: Core_ConfigReader
    private var pools: [String: Core_SoundPool] = [:]
    private var tokens: [NSObjectProtocol] = []

    var isEnabled: Bool {
        get { UserDefaults.standard.bool(forKey: "game.audio.enabled") }
        set {
            UserDefaults.standard.set(newValue, forKey: "game.audio.enabled")
            NotificationCenter.default.post(name: Notification.Name("core.audio.enabled.changed"), object: self)
        }
    }

    init(config: Core_ConfigReader) {
        self.config = config
        if UserDefaults.standard.object(forKey: "game.audio.enabled") == nil {
            UserDefaults.standard.set(true, forKey: "game.audio.enabled")
        }
        tokens.append(NotificationCenter.default.addObserver(forName: .audioCueRequested, object: nil, queue: .main) { [weak self] note in
            let cue = note.userInfo?["cue"] as? String ?? String()
            self?.soundPlayed(cue: cue)
        })
    }

    deinit {
        tokens.forEach(NotificationCenter.default.removeObserver)
    }

    func soundsPreloaded() {
        let cues = config.stringList(for: "game.audio.cues")
        cues.forEach { cue in
            let sizeKey = "game.audio.pool.\(cue)"
            let fileKey = "game.audio.file.\(cue)"
            let extKey = "game.audio.ext.\(cue)"
            let size = max(config.int(for: sizeKey), config.int(for: "game.audio.pool.default"))
            let name = config.string(for: fileKey)
            let ext = config.string(for: extKey)
            guard name.isEmpty == false,
                  let url = Bundle.main.url(forResource: name, withExtension: ext) else { return }
            var players: [AVAudioPlayer] = []
            for _ in 0..<size {
                if let player = try? AVAudioPlayer(contentsOf: url) {
                    player.prepareToPlay()
                    players.append(player)
                }
            }
            pools[cue] = Core_SoundPool(players: players, cursor: Int())
        }
    }

    func soundPlayed(cue: String) {
        guard isEnabled else { return }
        guard var pool = pools[cue], let player = pool.playerReady() else { return }
        pools[cue] = pool
        player.play()
    }
}

final class Core_RevenueService {
    private let config: Core_ConfigReader
    private(set) var configured: Bool = false

    init(config: Core_ConfigReader) {
        self.config = config
    }

    func purchasesConfigured() {
        configured = config.bool(for: "game.revenue.enabled")
    }
}
