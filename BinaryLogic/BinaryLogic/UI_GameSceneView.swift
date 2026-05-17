import SceneKit
import SwiftUI

struct UI_GameSceneView: UIViewRepresentable {
    let question: Game_Question?
    let input: [Game_BinaryTile]
    let config: Core_ConfigReader

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        view.backgroundColor = UIColor.clear
        view.allowsCameraControl = false
        view.scene = context.coordinator.scene
        context.coordinator.sceneBuilt()
        return view
    }

    func updateUIView(_ uiView: SCNView, context: Context) {
        context.coordinator.questionRendered(question: question, input: input)
    }

    func makeCoordinator() -> UI_GameSceneCoordinator {
        UI_GameSceneCoordinator(config: config)
    }
}

final class UI_GameSceneCoordinator: NSObject {
    let scene = SCNScene()
    private let config: Core_ConfigReader
    private let contentNode = SCNNode()

    init(config: Core_ConfigReader) {
        self.config = config
    }

    func sceneBuilt() {
        scene.rootNode.childNodes.forEach { $0.removeFromParentNode() }
        scene.background.contents = UIColor.clear
        let camera = SCNNode()
        camera.camera = SCNCamera()
        camera.camera?.usesOrthographicProjection = true
        camera.camera?.orthographicScale = config.double(for: "game.scene.orthographicScale")
        camera.position = SCNVector3(config.double(for: "game.scene.cameraX"), config.double(for: "game.scene.cameraY"), config.double(for: "game.scene.cameraZ"))
        scene.rootNode.addChildNode(camera)
        let ambient = SCNNode()
        ambient.light = SCNLight()
        ambient.light?.type = .ambient
        ambient.light?.intensity = config.cgFloat(for: "game.scene.ambientIntensity")
        scene.rootNode.addChildNode(ambient)
        let directional = SCNNode()
        directional.light = SCNLight()
        directional.light?.type = .directional
        directional.light?.intensity = config.cgFloat(for: "game.scene.directionalIntensity")
        directional.eulerAngles = SCNVector3(-config.double(for: "game.scene.lightTilt"), config.double(for: "game.scene.lightTurn"), Double())
        scene.rootNode.addChildNode(directional)
        scene.rootNode.addChildNode(contentNode)
    }

    func questionRendered(question: Game_Question?, input: [Game_BinaryTile]) {
        contentNode.childNodes.forEach { $0.removeFromParentNode() }
        guard let question = question else { return }
        rowAdded(tiles: question.first, y: config.double(for: "game.scene.rowTop"), scale: config.double(for: "game.scene.tileScale"))
        rowAdded(tiles: question.second, y: config.double(for: "game.scene.rowBottom"), scale: config.double(for: "game.scene.tileScale"))
        rowAdded(tiles: input, y: config.double(for: "game.scene.rowInput"), scale: config.double(for: "game.scene.inputScale"))
    }

    private func rowAdded(tiles: [Game_BinaryTile], y: Double, scale: Double) {
        let spacing = config.double(for: "game.scene.tileSpacing")
        let start = -Double(max(tiles.count - 1, Int())) * spacing / config.double(for: "game.scene.centerDivisor")
        for index in tiles.indices {
            let node = tileNodeMade(tile: tiles[index], scale: scale)
            node.position = SCNVector3(start + Double(index) * spacing, y, Double())
            contentNode.addChildNode(node)
            let pulse = SCNAction.sequence([
                SCNAction.scale(to: scale * config.double(for: "game.scene.pulseScale"), duration: config.double(for: "game.scene.pulseDuration")),
                SCNAction.scale(to: scale, duration: config.double(for: "game.scene.pulseDuration"))
            ])
            node.runAction(pulse)
        }
    }

    private func tileNodeMade(tile: Game_BinaryTile, scale: Double) -> SCNNode {
        let box = SCNBox(width: config.cgFloat(for: "game.scene.tileWidth"), height: config.cgFloat(for: "game.scene.tileHeight"), length: config.cgFloat(for: "game.scene.tileDepth"), chamferRadius: config.cgFloat(for: "game.scene.tileRadius"))
        let material = SCNMaterial()
        material.diffuse.contents = UIImage(named: tile.assetName)
        material.emission.contents = tile == .one ? UIColor.red.withAlphaComponent(config.cgFloat(for: "game.scene.emissionAlpha")) : UIColor.green.withAlphaComponent(config.cgFloat(for: "game.scene.emissionAlpha"))
        box.materials = [material]
        let node = SCNNode(geometry: box)
        node.scale = SCNVector3(scale, scale, scale)
        return node
    }
}
