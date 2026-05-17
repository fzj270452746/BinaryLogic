import SwiftUI

struct UI_RootView: View {
    @Environment(\.appServices) private var services
    @State private var game: UI_GameViewModel?
    @State private var refresh: Int = 0
    @State private var token: NSObjectProtocol?
    @State private var selectedMode: Game_Mode = .classic
    @State private var selectedOperation: Game_LogicOperation = .and
    @State private var inGame = false
    @State private var showSettings = false

    private var activeGame: UI_GameViewModel {
        game ?? UI_GameViewModel(services: services)
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                UI_BackdropView(config: services.config)
                UI_GameView(game: activeGame, refresh: refresh, config: services.config) {
                    activeGame.sessionStopped()
                    inGame = false
                }
                .opacity(inGame ? services.config.cgFloat(for: "game.ui.opacity.visible") : services.config.cgFloat(for: "game.ui.opacity.hidden"))
                .allowsHitTesting(inGame)
                UI_MenuView(selectedMode: $selectedMode, selectedOperation: $selectedOperation, showSettings: $showSettings, entries: activeGame.leaderboardEntries(mode: selectedMode), config: services.config) {
                    let newGame = UI_GameViewModel(services: services)
                    game = newGame
                    observerAttached(game: newGame)
                    newGame.sessionStarted(mode: selectedMode, operation: selectedOperation)
                    inGame = true
                }
                .opacity(inGame ? services.config.cgFloat(for: "game.ui.opacity.hidden") : services.config.cgFloat(for: "game.ui.opacity.visible"))
                .allowsHitTesting(inGame == false)
                
                UI_SettingsView(isPresented: $showSettings, isSoundEnabled: activeGame.isSoundEnabled, toggleSound: { activeGame.toggleSound() }, config: services.config)
                    .opacity(showSettings ? 1 : 0)
                    .allowsHitTesting(showSettings)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .onAppear {
                let newGame = game ?? UI_GameViewModel(services: services)
                game = newGame
                observerAttached(game: newGame)
            }
        }
        
        
    }

    private func observerAttached(game: UI_GameViewModel) {
        if let token = token { NotificationCenter.default.removeObserver(token) }
        token = NotificationCenter.default.addObserver(forName: Notification.Name("ui.viewmodel.changed"), object: game, queue: .main) { _ in
            refresh += services.config.int(for: "game.ui.refresh.increment")
        }
    }
}

struct UI_MenuView: View {
    @Binding var selectedMode: Game_Mode
    @Binding var selectedOperation: Game_LogicOperation
    @Binding var showSettings: Bool
    let entries: [Core_LeaderboardEntry]
    let config: Core_ConfigReader
    let start: () -> Void

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: config.cgFloat(for: "game.ui.gap.large")) {
                HStack {
                    Spacer()
                    Button { showSettings = true } label: {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.green)
                            .padding(config.cgFloat(for: "game.ui.padding.pillY"))
                            .background(Circle().fill(Color.black.opacity(config.cgFloat(for: "game.ui.opacity.pill"))))
                            .overlay(Circle().stroke(Color.green.opacity(config.cgFloat(for: "game.ui.opacity.stroke")), lineWidth: config.cgFloat(for: "game.ui.stroke.thin")))
                    }
                }
                VStack(spacing: config.cgFloat(for: "game.ui.gap.small")) {
                    Text("MAHJONG")
                        .font(.system(size: config.cgFloat(for: "game.ui.font.kicker"), weight: .heavy, design: .monospaced))
                        .foregroundColor(.green)
                    Text("Binary Logic")
                        .font(.system(size: config.cgFloat(for: "game.ui.font.title"), weight: .black, design: .rounded))
                        .foregroundColor(.white)
                    Text("ZHONG = 1 · FA = 0 · Think in bits")
                        .font(.system(size: config.cgFloat(for: "game.ui.font.body"), weight: .semibold, design: .monospaced))
                        .foregroundColor(.white.opacity(config.cgFloat(for: "game.ui.opacity.muted")))
                }
                UI_SelectorView(title: "MODE", items: Game_Mode.allCases.map(\.rawValue), selected: selectedMode.rawValue, config: config) { value in
                    selectedMode = Game_Mode(rawValue: value) ?? .classic
                }
                UI_SelectorView(title: "LOGIC", items: Game_LogicOperation.allCases.map(\.rawValue), selected: selectedOperation.rawValue, config: config) { value in
                    selectedOperation = Game_LogicOperation(rawValue: value) ?? .and
                }
                Button(action: start) {
                    Text("START RUN")
                        .font(.system(size: config.cgFloat(for: "game.ui.font.button"), weight: .black, design: .monospaced))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(config.cgFloat(for: "game.ui.padding.button"))
                        .background(Color.green)
                        .clipShape(RoundedRectangle(cornerRadius: config.cgFloat(for: "game.ui.radius.card")))
                        .shadow(color: .green.opacity(config.cgFloat(for: "game.ui.opacity.glow")), radius: config.cgFloat(for: "game.ui.shadow.glow"))
                }
                UI_LeaderboardView(entries: entries, mode: selectedMode, config: config)
            }
            .padding(config.cgFloat(for: "game.ui.padding.screen"))
            .frame(maxWidth: config.cgFloat(for: "game.ui.width.max"))
            .frame(maxWidth: .infinity)
        }
    }
}

struct UI_GameView: View {
    let game: UI_GameViewModel
    let refresh: Int
    let config: Core_ConfigReader
    let quit: () -> Void

    var body: some View {
        GeometryReader { geometry in
            let availableHeight = geometry.size.height
            let isCompact = availableHeight < 680
            let sceneHeight = adaptiveSceneHeight(availableHeight: availableHeight)
            
            ZStack {
                let content = VStack(spacing: isCompact ? config.cgFloat(for: "game.ui.gap.small") : config.cgFloat(for: "game.ui.gap.medium")) {
                    UI_HudView(game: game, config: config, isCompact: isCompact, quit: quit)
                    
                    UI_GameSceneView(question: game.question, input: game.inputTiles, config: config)
                        .frame(height: sceneHeight)
                        .background(UI_GlassView(config: config))
                        .clipShape(RoundedRectangle(cornerRadius: config.cgFloat(for: "game.ui.radius.panel")))
                    
                    Text(game.operationText)
                        .font(.system(size: isCompact ? 18 : config.cgFloat(for: "game.ui.font.operation"), weight: .black, design: .monospaced))
                        .foregroundColor(.green)
                    
                    UI_InputSlotsView(slots: game.answerSlots, input: game.inputTiles, config: config)
                    
                    UI_TilePadView(config: config, isUndoAvailable: game.isUndoAvailable, isCompact: isCompact, undo: { game.undoTile() }) { tile in
                        game.tileSubmitted(tile)
                    }
                }
                .padding(config.cgFloat(for: "game.ui.padding.screen"))
                .frame(maxWidth: config.cgFloat(for: "game.ui.width.max"))
                .frame(maxWidth: .infinity)
                .frame(minHeight: availableHeight)

                Group {
                    if isCompact {
                        ScrollView(showsIndicators: false) {
                            content
                        }
                    } else {
                        content
                    }
                }
                
                UI_ResultDialog(summary: game.summary ?? UI_GameSummary.empty, config: config) {
                    game.summaryClosed()
                    game.sessionRestarted()
                }
                .opacity(game.summary == nil ? config.cgFloat(for: "game.ui.opacity.hidden") : config.cgFloat(for: "game.ui.opacity.visible"))
                .allowsHitTesting(game.summary != nil)
            }
        }
        .id(refresh)
    }

    private func adaptiveSceneHeight(availableHeight: CGFloat) -> CGFloat {
        let maxScene = config.cgFloat(for: "game.ui.scene.height")
        if availableHeight < 600 {
            return 210
        } else if availableHeight < 720 {
            return 250
        } else if availableHeight < 850 {
            return 300
        }
        return maxScene
    }
}

struct UI_HudView: View {
    let game: UI_GameViewModel
    let config: Core_ConfigReader
    let isCompact: Bool
    let quit: () -> Void

    var body: some View {
        HStack(alignment: isCompact ? .center : .top) {
            Button(action: quit) {
                Image(systemName: "house.fill")
                    .font(.system(size: isCompact ? 16 : 18, weight: .bold))
                    .foregroundColor(.green)
                    .padding(config.cgFloat(for: "game.ui.padding.pillY"))
                    .background(Circle().fill(Color.black.opacity(config.cgFloat(for: "game.ui.opacity.pill"))))
                    .overlay(Circle().stroke(Color.green.opacity(config.cgFloat(for: "game.ui.opacity.stroke")), lineWidth: config.cgFloat(for: "game.ui.stroke.thin")))
            }
            Spacer()
            VStack(spacing: isCompact ? 2 : config.cgFloat(for: "game.ui.gap.small")) {
                Text(game.titleText)
                    .font(.system(size: isCompact ? 18 : config.cgFloat(for: "game.ui.font.header"), weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                HStack(spacing: config.cgFloat(for: "game.ui.gap.small")) {
                    UI_StatPill(text: game.scoreText, config: config)
                    UI_StatPill(text: game.comboText, config: config)
                    UI_StatPill(text: game.timerText, config: config)
                }
                .scaleEffect(isCompact ? 0.9 : 1.0)
            }
            Spacer()
            Color.clear.frame(width: isCompact ? 28 : 32, height: isCompact ? 28 : 32)
        }
    }
}

struct UI_TilePadView: View {
    let config: Core_ConfigReader
    let isUndoAvailable: Bool
    let isCompact: Bool
    let undo: () -> Void
    let submit: (Game_BinaryTile) -> Void

    var body: some View {
        let buttonSize = isCompact ? config.cgFloat(for: "game.ui.tile.button") * 0.82 : config.cgFloat(for: "game.ui.tile.button")
        
        HStack(spacing: isCompact ? config.cgFloat(for: "game.ui.gap.medium") : config.cgFloat(for: "game.ui.gap.large")) {
            UI_TileButton(tile: .one, size: buttonSize, config: config) { submit(.one) }
            
            Button(action: undo) {
                VStack(spacing: config.cgFloat(for: "game.ui.gap.tiny")) {
                    Image(systemName: "arrow.uturn.backward")
                        .font(.system(size: isCompact ? 20 : 24, weight: .black))
                        .foregroundColor(isUndoAvailable ? .green : .white.opacity(0.2))
                    Text("UNDO")
                        .font(.system(size: isCompact ? 9 : config.cgFloat(for: "game.ui.font.caption"), weight: .bold, design: .monospaced))
                        .foregroundColor(isUndoAvailable ? .white : .white.opacity(0.2))
                }
                .frame(width: buttonSize, height: buttonSize)
                .background(UI_GlassView(config: config))
                .clipShape(RoundedRectangle(cornerRadius: config.cgFloat(for: "game.ui.radius.card")))
            }
            .disabled(!isUndoAvailable)

            UI_TileButton(tile: .zero, size: buttonSize, config: config) { submit(.zero) }
        }
    }
}

struct UI_TileButton: View {
    let tile: Game_BinaryTile
    let size: CGFloat
    let config: Core_ConfigReader
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: config.cgFloat(for: "game.ui.gap.tiny")) {
                Image(tile.assetName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: size, height: size)
                Text(tile.title)
                    .font(.system(size: config.cgFloat(for: "game.ui.font.caption") * (size / 78.0), weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
            }
            .padding(config.cgFloat(for: "game.ui.padding.card") * (size / 78.0))
            .background(UI_GlassView(config: config))
            .clipShape(RoundedRectangle(cornerRadius: config.cgFloat(for: "game.ui.radius.card")))
        }
    }
}
