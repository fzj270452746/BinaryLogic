import SwiftUI

struct UI_BackdropView: View {
    let config: Core_ConfigReader

    var body: some View {
        ZStack {
            LinearGradient(colors: [
                Color.black,
                Color(red: config.double(for: "game.ui.color.midRed"), green: config.double(for: "game.ui.color.midGreen"), blue: config.double(for: "game.ui.color.midBlue")),
                Color.black
            ], startPoint: .topLeading, endPoint: .bottomTrailing)
            VStack(spacing: config.cgFloat(for: "game.ui.grid.spacing")) {
                ForEach(0..<config.int(for: "game.ui.grid.lines"), id: \.self) { _ in
                    Rectangle().fill(Color.green.opacity(config.cgFloat(for: "game.ui.opacity.grid"))).frame(height: config.cgFloat(for: "game.ui.grid.line"))
                }
            }
        }
        .ignoresSafeArea()
    }
}

struct UI_GlassView: View {
    let config: Core_ConfigReader

    var body: some View {
        RoundedRectangle(cornerRadius: config.cgFloat(for: "game.ui.radius.card"))
            .fill(Color.white.opacity(config.cgFloat(for: "game.ui.opacity.glass")))
            .overlay(RoundedRectangle(cornerRadius: config.cgFloat(for: "game.ui.radius.card")).stroke(Color.green.opacity(config.cgFloat(for: "game.ui.opacity.stroke")), lineWidth: config.cgFloat(for: "game.ui.stroke.thin")))
    }
}

struct UI_StatPill: View {
    let text: String
    let config: Core_ConfigReader

    var body: some View {
        Text(text)
            .font(.system(size: config.cgFloat(for: "game.ui.font.pill"), weight: .bold, design: .monospaced))
            .foregroundColor(.green)
            .padding(.horizontal, config.cgFloat(for: "game.ui.padding.pillX"))
            .padding(.vertical, config.cgFloat(for: "game.ui.padding.pillY"))
            .background(Capsule().fill(Color.black.opacity(config.cgFloat(for: "game.ui.opacity.pill"))))
            .overlay(Capsule().stroke(Color.green.opacity(config.cgFloat(for: "game.ui.opacity.stroke")), lineWidth: config.cgFloat(for: "game.ui.stroke.thin")))
    }
}

struct UI_SelectorView: View {
    let title: String
    let items: [String]
    let selected: String
    let config: Core_ConfigReader
    let select: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: config.cgFloat(for: "game.ui.gap.small")) {
            Text(title)
                .font(.system(size: config.cgFloat(for: "game.ui.font.caption"), weight: .bold, design: .monospaced))
                .foregroundColor(.green)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: config.cgFloat(for: "game.ui.selector.min")))], spacing: config.cgFloat(for: "game.ui.gap.small")) {
                ForEach(items, id: \.self) { item in
                    Button { select(item) } label: {
                        Text(item)
                            .font(.system(size: config.cgFloat(for: "game.ui.font.body"), weight: .heavy, design: .monospaced))
                            .foregroundColor(item == selected ? .black : .white)
                            .frame(maxWidth: .infinity)
                            .padding(config.cgFloat(for: "game.ui.padding.selector"))
                            .background(item == selected ? Color.green : Color.white.opacity(config.cgFloat(for: "game.ui.opacity.glass")))
                            .clipShape(RoundedRectangle(cornerRadius: config.cgFloat(for: "game.ui.radius.small")))
                    }
                }
            }
        }
        .padding(config.cgFloat(for: "game.ui.padding.card"))
        .background(UI_GlassView(config: config))
    }
}

struct UI_BitReadoutView: View {
    let title: String
    let tiles: [Game_BinaryTile]
    let config: Core_ConfigReader

    var body: some View {
        HStack(spacing: config.cgFloat(for: "game.ui.gap.tiny")) {
            Text(title)
                .font(.system(size: config.cgFloat(for: "game.ui.font.caption"), weight: .black, design: .monospaced))
                .foregroundColor(.green)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: config.cgFloat(for: "game.ui.gap.tiny")) {
                    ForEach(Array(tiles.enumerated()), id: \.offset) { _, tile in
                        Image(tile.assetName)
                            .resizable()
                            .scaledToFit()
                            .frame(width: config.cgFloat(for: "game.ui.tile.readout"), height: config.cgFloat(for: "game.ui.tile.readout"))
                    }
                }
            }
        }
        .padding(config.cgFloat(for: "game.ui.padding.card"))
        .background(UI_GlassView(config: config))
    }
}

struct UI_InputSlotsView: View {
    let slots: [Int]
    let input: [Game_BinaryTile]
    let config: Core_ConfigReader

    var body: some View {
        HStack(spacing: config.cgFloat(for: "game.ui.gap.tiny")) {
            ForEach(slots, id: \.self) { index in
                ZStack {
                    RoundedRectangle(cornerRadius: config.cgFloat(for: "game.ui.radius.small"))
                        .stroke(Color.green.opacity(config.cgFloat(for: "game.ui.opacity.stroke")), lineWidth: config.cgFloat(for: "game.ui.stroke.thin"))
                        .frame(width: config.cgFloat(for: "game.ui.tile.slot"), height: config.cgFloat(for: "game.ui.tile.slot"))
                    Image(tileAssetName(index: index))
                        .resizable()
                        .scaledToFit()
                        .frame(width: config.cgFloat(for: "game.ui.tile.slotImage"), height: config.cgFloat(for: "game.ui.tile.slotImage"))
                        .opacity(index < input.count ? config.cgFloat(for: "game.ui.opacity.visible") : config.cgFloat(for: "game.ui.opacity.hidden"))
                }
            }
        }
        .padding(config.cgFloat(for: "game.ui.padding.card"))
        .background(UI_GlassView(config: config))
    }

    private func tileAssetName(index: Int) -> String {
        index < input.count ? input[index].assetName : Game_BinaryTile.zero.assetName
    }
}

struct UI_LeaderboardView: View {
    let entries: [Core_LeaderboardEntry]
    let mode: Game_Mode
    let config: Core_ConfigReader

    var body: some View {
        VStack(alignment: .leading, spacing: config.cgFloat(for: "game.ui.gap.small")) {
            Text("\(mode.rawValue.uppercased()) RANKING")
                .font(.system(size: config.cgFloat(for: "game.ui.font.caption"), weight: .black, design: .monospaced))
                .foregroundColor(.green)
            ForEach(Array(entries.enumerated()), id: \.element.id) { index, entry in
                HStack {
                    Text("#\(index + config.int(for: "game.leaderboard.rankOffset"))")
                    Text(entry.playerName)
                    Spacer()
                    Text("\(entry.score)")
                    Text("C\(entry.combo)")
                }
                .font(.system(size: config.cgFloat(for: "game.ui.font.body"), weight: .semibold, design: .monospaced))
                .foregroundColor(.white)
            }
            Text("No runs yet. Set the first binary record.")
                .font(.system(size: config.cgFloat(for: "game.ui.font.body"), weight: .semibold, design: .monospaced))
                .foregroundColor(.white.opacity(config.cgFloat(for: "game.ui.opacity.muted")))
                .opacity(entries.isEmpty ? config.cgFloat(for: "game.ui.opacity.visible") : config.cgFloat(for: "game.ui.opacity.hidden"))
        }
        .padding(config.cgFloat(for: "game.ui.padding.card"))
        .background(UI_GlassView(config: config))
    }
}

struct UI_ResultDialog: View {
    let summary: UI_GameSummary
    let config: Core_ConfigReader
    let restart: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(config.cgFloat(for: "game.ui.opacity.overlay")).ignoresSafeArea()
            VStack(spacing: config.cgFloat(for: "game.ui.gap.medium")) {
                Text("RUN COMPLETE")
                    .font(.system(size: config.cgFloat(for: "game.ui.font.header"), weight: .black, design: .monospaced))
                    .foregroundColor(.green)
                Text("\(summary.mode.rawValue) · \(summary.operation.rawValue)")
                    .foregroundColor(.white.opacity(config.cgFloat(for: "game.ui.opacity.muted")))
                Text("\(summary.score)")
                    .font(.system(size: config.cgFloat(for: "game.ui.font.score"), weight: .black, design: .rounded))
                    .foregroundColor(.white)
                Text("BEST COMBO \(summary.combo)")
                    .font(.system(size: config.cgFloat(for: "game.ui.font.button"), weight: .heavy, design: .monospaced))
                    .foregroundColor(.green)
                Button(action: restart) {
                    Text("RUN AGAIN")
                        .font(.system(size: config.cgFloat(for: "game.ui.font.button"), weight: .black, design: .monospaced))
                        .foregroundColor(.black)
                        .padding(config.cgFloat(for: "game.ui.padding.button"))
                        .frame(maxWidth: .infinity)
                        .background(Color.green)
                        .clipShape(RoundedRectangle(cornerRadius: config.cgFloat(for: "game.ui.radius.card")))
                }
            }
            .padding(config.cgFloat(for: "game.ui.padding.dialog"))
            .frame(maxWidth: config.cgFloat(for: "game.ui.width.dialog"))
            .background(UI_GlassView(config: config))
            .padding(config.cgFloat(for: "game.ui.padding.screen"))
        }
    }
}

struct UI_SettingsView: View {
    @Binding var isPresented: Bool
    let isSoundEnabled: Bool
    let toggleSound: () -> Void
    let config: Core_ConfigReader

    var body: some View {
        ZStack {
            Color.black.opacity(0.92).ignoresSafeArea()
            VStack(spacing: config.cgFloat(for: "game.ui.gap.medium")) {
                HStack {
                    Text("SYSTEM SETTINGS")
                        .font(.system(size: config.cgFloat(for: "game.ui.font.header"), weight: .black, design: .monospaced))
                        .foregroundColor(.green)
                    Spacer()
                    Button { isPresented = false } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
                
                VStack(alignment: .leading, spacing: config.cgFloat(for: "game.ui.gap.small")) {
                    Text("AUDIO")
                        .font(.system(size: config.cgFloat(for: "game.ui.font.caption"), weight: .bold, design: .monospaced))
                        .foregroundColor(.green)
                    Button(action: toggleSound) {
                        HStack {
                            Text("SOUND EFFECTS")
                            Spacer()
                            Text(isSoundEnabled ? "ENABLED" : "DISABLED")
                                .foregroundColor(isSoundEnabled ? .green : .red)
                        }
                        .font(.system(size: config.cgFloat(for: "game.ui.font.body"), weight: .heavy, design: .monospaced))
                        .foregroundColor(.white)
                        .padding(config.cgFloat(for: "game.ui.padding.selector"))
                        .background(
                            RoundedRectangle(cornerRadius: config.cgFloat(for: "game.ui.radius.small"))
                                .fill(Color.black.opacity(0.6))
                                .overlay(RoundedRectangle(cornerRadius: config.cgFloat(for: "game.ui.radius.small")).stroke(Color.green.opacity(0.4), lineWidth: 1))
                        )
                    }
                }
                
                UI_HelpView(config: config)
            }
            .padding(config.cgFloat(for: "game.ui.padding.dialog"))
            .frame(maxWidth: config.cgFloat(for: "game.ui.width.dialog"))
            .background(
                RoundedRectangle(cornerRadius: config.cgFloat(for: "game.ui.radius.card"))
                    .fill(Color.black.opacity(0.96))
                    .overlay(
                        RoundedRectangle(cornerRadius: config.cgFloat(for: "game.ui.radius.card"))
                            .stroke(Color.green, lineWidth: config.cgFloat(for: "game.ui.stroke.thin"))
                            .shadow(color: .green.opacity(0.3), radius: 8)
                    )
            )
            .padding(config.cgFloat(for: "game.ui.padding.screen"))
        }
    }
}

struct UI_HelpView: View {
    let config: Core_ConfigReader
    
    var body: some View {
        VStack(alignment: .leading, spacing: config.cgFloat(for: "game.ui.gap.small")) {
            Text("DATA PROTOCOL")
                .font(.system(size: config.cgFloat(for: "game.ui.font.caption"), weight: .bold, design: .monospaced))
                .foregroundColor(.green)
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: config.cgFloat(for: "game.ui.gap.tiny")) {
                    helpRow("Zhong (中) = 1 (True)")
                    helpRow("Fa (發) = 0 (False)")
                    helpRow("Choose operator to process bits.")
                    helpRow("Fill all answer slots to advance.")
                    helpRow("Classic: Single fixed operation.")
                    helpRow("Challenge: Random operations.")
                    helpRow("Time Attack: 60s run, max combo.")
                    helpRow("Undo: Revoke last bit if error.")
                }
            }
            .frame(height: config.cgFloat(for: "game.ui.scene.height") * 0.4)
        }
    }
    
    private func helpRow(_ text: String) -> some View {
        HStack(alignment: .top) {
            Text("•")
            Text(text)
        }
        .font(.system(size: config.cgFloat(for: "game.ui.font.body"), weight: .semibold, design: .monospaced))
        .foregroundColor(.white.opacity(config.cgFloat(for: "game.ui.opacity.muted")))
    }
}
