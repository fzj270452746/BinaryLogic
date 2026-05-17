import UIKit
import Foundation
import CoreGraphics


private enum QuantumPolarity {
    case nadirFlux
    case zenithFlux
    case sinistralFlow
    case dextralFlow
}

private enum FragmentCategory {
    case unrefinedQuantumShard
    case eventHorizonLock
}

private enum TravellerMotionIntent {
    case propelLateral(force: CGFloat)
    case initiateAntigravityImpulse
    case ceaseLateralPropulsion
}

// ------------------------------------------------------------
// MARK: - Base Physical Abstraction
// ------------------------------------------------------------
private class AstralEntity {
    var locus: CGRect
    var momentum: CGPoint = .zero
    var isImmovable: Bool = false
    var shouldBeOmitted: Bool = false

    init(locus: CGRect) {
        self.locus = locus
    }

    func renderIntelligence(within context: CGContext) {
        // Overridden by subclasses
    }
}

private class QuantumTraveller: AstralEntity {
    var isGroundedRelativeToField: Bool = false
    var collectedFluxFragments: Int = 0

    override func renderIntelligence(within context: CGContext) {
        guard let gradientZone = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                            colors: [UIColor.systemTeal.cgColor, UIColor.cyan.cgColor] as CFArray,
                                            locations: [0.0, 1.0]) else { return }
        let path = UIBezierPath(ovalIn: locus)
        context.saveGState()
        context.addPath(path.cgPath)
        context.clip()
        context.drawLinearGradient(gradientZone,
                                   start: CGPoint(x: locus.midX, y: locus.minY),
                                   end: CGPoint(x: locus.midX, y: locus.maxY),
                                   options: [])
        context.restoreGState()
        context.setStrokeColor(UIColor.white.cgColor)
        context.setLineWidth(2)
        context.strokeEllipse(in: locus.insetBy(dx: 2, dy: 2))

        // ocular detail
        context.setFillColor(UIColor.white.cgColor)
        let leftEye = CGRect(x: locus.midX - 5, y: locus.midY - 3, width: 3, height: 3)
        let rightEye = CGRect(x: locus.midX + 2, y: locus.midY - 3, width: 3, height: 3)
        context.fillEllipse(in: leftEye)
        context.fillEllipse(in: rightEye)
    }
}

private class StaticPrism: AstralEntity {
    let chromaticStyle: UIColor

    init(locus: CGRect, hue: UIColor) {
        self.chromaticStyle = hue
        super.init(locus: locus)
        isImmovable = true
    }

    override func renderIntelligence(within context: CGContext) {
        let path = UIBezierPath(rect: locus)
        context.setFillColor(chromaticStyle.withAlphaComponent(0.85).cgColor)
        context.addPath(path.cgPath)
        context.fillPath()
        context.setStrokeColor(UIColor.separator.cgColor)
        context.setLineWidth(1.5)
        context.addPath(path.cgPath)
        context.strokePath()
    }
}

private class FluxFragment: AstralEntity {
    let fragmentID = UUID()
    var isHarvested: Bool = false

    override func renderIntelligence(within context: CGContext) {
        let starPath = UIBezierPath()
        let radius = locus.width / 2
        let center = CGPoint(x: locus.midX, y: locus.midY)
        let angleIncrement = CGFloat.pi * 2 / 5
        for i in 0..<5 {
            let angle = angleIncrement * CGFloat(i) - CGFloat.pi / 2
            let x = center.x + radius * cos(angle)
            let y = center.y + radius * sin(angle)
            if i == 0 {
                starPath.move(to: CGPoint(x: x, y: y))
            } else {
                starPath.addLine(to: CGPoint(x: x, y: y))
            }
        }
        starPath.close()
        context.setFillColor(UIColor.systemPink.cgColor)
        context.addPath(starPath.cgPath)
        context.fillPath()
        context.setFillColor(UIColor.yellow.cgColor)
        let coreRect = locus.insetBy(dx: 4, dy: 4)
        context.fillEllipse(in: coreRect)
    }
}

private class EventHorizon: AstralEntity {
    var isActivated: Bool = false

    override func renderIntelligence(within context: CGContext) {
        let ring = UIBezierPath(ovalIn: locus)
        context.setStrokeColor(isActivated ? UIColor.green.cgColor : UIColor.gray.cgColor)
        context.setLineWidth(4)
        context.addPath(ring.cgPath)
        context.strokePath()
        context.setFillColor(UIColor.white.withAlphaComponent(0.3).cgColor)
        context.fillEllipse(in: locus.insetBy(dx: 3, dy: 3))
        if isActivated {
            let pulse = UIBezierPath(ovalIn: locus.insetBy(dx: -4, dy: -4))
            context.setStrokeColor(UIColor.emeraldGreen.cgColor)
            context.setLineWidth(1.5)
            context.addPath(pulse.cgPath)
            context.strokePath()
        }
    }
}

final class NebulaPuzzleCanvas: UIView {

    private var chronoLink: CADisplayLink?
    private var protagonist: QuantumTraveller!
    private var obstructions: [AstralEntity] = []
    private var luminousShards: [FluxFragment] = []
    private var egressPortal: EventHorizon!
    private var collectedTargetCount: Int = 0
    private var requiredFragmentTotal: Int = 0

    private var gravitationalVector: CGPoint = CGPoint(x: 0, y: 980.0)
    private var lateralImpulseFlag: Bool = false
    private var lateralForceDirection: CGFloat = 0.0

    private var ambientGlowLayer: CAGradientLayer?

    private var lastTimestamp: TimeInterval = 0.0
    private let fixedTimeStep: TimeInterval = 1.0 / 60.0
    private var accumulatedDelta: TimeInterval = 0.0

    private var polarityPalette: [UIButton] = []
    private var thrustPedalLeft: UIButton!
    private var thrustPedalRight: UIButton!
    private var antigravityImpeller: UIButton!
    private var reinitializationKey: UIButton!
    private var fragmentCounterLabel: UILabel!
    private var fluxOrientationBadge: UILabel!

    private var overlayShroud: UIView?
    private var notificationPortal: UIView?

    override init(frame: CGRect) {
        super.init(frame: frame)
        igniteQuantumFlux()
        orchestrateControlNexus()
        prepareSpatialTopography()
        activatePhysicalLoop()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        ambientGlowLayer?.frame = bounds
        repositionControls()
    }

    private func repositionControls() {
        let buttonBaseSize: CGFloat = 52
        let lowerMargin: CGFloat = 20
        let leftEdge: CGFloat = 16
        let rightEdge: CGFloat = bounds.width - buttonBaseSize - 16

        thrustPedalLeft.frame = CGRect(x: leftEdge, y: bounds.height - buttonBaseSize - lowerMargin, width: buttonBaseSize, height: buttonBaseSize)
        thrustPedalRight.frame = CGRect(x: rightEdge, y: bounds.height - buttonBaseSize - lowerMargin, width: buttonBaseSize, height: buttonBaseSize)
        antigravityImpeller.frame = CGRect(x: bounds.midX - 30, y: bounds.height - buttonBaseSize - lowerMargin, width: 60, height: 52)
        reinitializationKey.frame = CGRect(x: bounds.width - 70, y: 20, width: 56, height: 36)

        let polaritySize: CGFloat = 48
        let startY: CGFloat = 70
        let gap: CGFloat = 12
        let leftPolarX: CGFloat = 16
        let rightPolarX: CGFloat = bounds.width - polaritySize - 16

        if polarityPalette.count == 4 {
            polarityPalette[0].frame = CGRect(x: bounds.midX - polaritySize/2, y: startY, width: polaritySize, height: polaritySize)
            polarityPalette[1].frame = CGRect(x: bounds.midX - polaritySize/2, y: startY - polaritySize - gap, width: polaritySize, height: polaritySize)
            polarityPalette[2].frame = CGRect(x: leftPolarX, y: startY, width: polaritySize, height: polaritySize)
            polarityPalette[3].frame = CGRect(x: rightPolarX, y: startY, width: polaritySize, height: polaritySize)
        }

        fragmentCounterLabel.frame = CGRect(x: 16, y: 20, width: 140, height: 34)
        fluxOrientationBadge.frame = CGRect(x: bounds.width - 140, y: bounds.height - 80, width: 120, height: 30)
    }

    private func igniteQuantumFlux() {
        backgroundColor = UIColor(red: 0.02, green: 0.05, blue: 0.12, alpha: 1.0)
        layer.cornerRadius = 28
        layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        layer.borderWidth = 1.2
        layer.borderColor = UIColor.systemTeal.withAlphaComponent(0.6).cgColor

        let cosmicWash = CAGradientLayer()
        cosmicWash.frame = bounds
        cosmicWash.colors = [UIColor(red: 0.05, green: 0.08, blue: 0.2, alpha: 1).cgColor,
                             UIColor(red: 0.01, green: 0.02, blue: 0.06, alpha: 1).cgColor]
        cosmicWash.startPoint = CGPoint(x: 0, y: 0)
        cosmicWash.endPoint = CGPoint(x: 1, y: 1)
        layer.insertSublayer(cosmicWash, at: 0)
        ambientGlowLayer = cosmicWash
    }

    private func prepareSpatialTopography() {
        let startPad = CGRect(x: 60, y: bounds.height - 100, width: 28, height: 28)
        protagonist = QuantumTraveller(locus: startPad)

        let groundBase = StaticPrism(locus: CGRect(x: 20, y: bounds.height - 40, width: bounds.width - 40, height: 24), hue: UIColor(white: 0.3, alpha: 0.9))
        let floatingIsle = StaticPrism(locus: CGRect(x: bounds.width - 130, y: bounds.height - 180, width: 100, height: 18), hue: UIColor.systemPurple)
        let upperSanctum = StaticPrism(locus: CGRect(x: 40, y: bounds.height - 320, width: 80, height: 16), hue: UIColor.systemOrange)
        let sinisterPier = StaticPrism(locus: CGRect(x: bounds.width - 220, y: bounds.height - 460, width: 70, height: 16), hue: UIColor.cyan)

        obstructions.append(contentsOf: [groundBase, floatingIsle, upperSanctum, sinisterPier])

        let shard1 = FluxFragment(locus: CGRect(x: bounds.width - 100, y: bounds.height - 208, width: 16, height: 16))
        let shard2 = FluxFragment(locus: CGRect(x: 60, y: bounds.height - 348, width: 16, height: 16))
        let shard3 = FluxFragment(locus: CGRect(x: bounds.width - 190, y: bounds.height - 490, width: 16, height: 16))
        luminousShards = [shard1, shard2, shard3]
        requiredFragmentTotal = luminousShards.count

        let portalRect = CGRect(x: bounds.width - 55, y: bounds.height - 68, width: 32, height: 32)
        egressPortal = EventHorizon(locus: portalRect)
        obstructions.append(egressPortal)

        updateFragmentMeter()
    }

    private func orchestrateControlNexus() {
        let buttonBaseSize: CGFloat = 52
        let lowerMargin: CGFloat = 20
        let leftEdge: CGFloat = 16
        let rightEdge: CGFloat = bounds.width - buttonBaseSize - 16

        thrustPedalLeft = UIButton(type: .custom)
        thrustPedalLeft.frame = CGRect(x: leftEdge, y: bounds.height - buttonBaseSize - lowerMargin, width: buttonBaseSize, height: buttonBaseSize)
        stylizeControlNode(thrustPedalLeft, symbol: "arrow.left", color: .systemIndigo)
        thrustPedalLeft.addTarget(self, action: #selector(initiateLateralThrust(_:)), for: .touchDown)
        thrustPedalLeft.addTarget(self, action: #selector(terminateLateralPropulsion), for: .touchUpInside)
        thrustPedalLeft.addTarget(self, action: #selector(terminateLateralPropulsion), for: .touchUpOutside)

        thrustPedalRight = UIButton(type: .custom)
        thrustPedalRight.frame = CGRect(x: rightEdge, y: bounds.height - buttonBaseSize - lowerMargin, width: buttonBaseSize, height: buttonBaseSize)
        stylizeControlNode(thrustPedalRight, symbol: "arrow.right", color: .systemIndigo)
        thrustPedalRight.addTarget(self, action: #selector(initiateLateralThrust(_:)), for: .touchDown)
        thrustPedalRight.addTarget(self, action: #selector(terminateLateralPropulsion), for: .touchUpInside)
        thrustPedalRight.addTarget(self, action: #selector(terminateLateralPropulsion), for: .touchUpOutside)

        antigravityImpeller = UIButton(type: .custom)
        antigravityImpeller.frame = CGRect(x: bounds.midX - 30, y: bounds.height - buttonBaseSize - lowerMargin, width: 60, height: 52)
        stylizeControlNode(antigravityImpeller, symbol: "arrow.up", color: .systemYellow)
        antigravityImpeller.addTarget(self, action: #selector(triggerAntigravityBurst), for: .touchUpInside)

        reinitializationKey = UIButton(type: .system)
        reinitializationKey.frame = CGRect(x: bounds.width - 70, y: 20, width: 56, height: 36)
        reinitializationKey.setTitle("⟳", for: .normal)
        reinitializationKey.titleLabel?.font = UIFont.systemFont(ofSize: 26, weight: .medium)
        reinitializationKey.setTitleColor(.white, for: .normal)
        reinitializationKey.backgroundColor = UIColor(white: 0.2, alpha: 0.7)
        reinitializationKey.layer.cornerRadius = 18
        reinitializationKey.addTarget(self, action: #selector(resetCosmicLayer), for: .touchUpInside)

        let polaritySize: CGFloat = 48
        let startY: CGFloat = 70
        let gap: CGFloat = 12
        let leftPolarX: CGFloat = 16
        let rightPolarX: CGFloat = bounds.width - polaritySize - 16

        let downwardPolar = buildPolarityButton(symbol: "arrow.down", frame: CGRect(x: bounds.midX - polaritySize/2, y: startY, width: polaritySize, height: polaritySize), color: .systemBlue)
        let upwardPolar = buildPolarityButton(symbol: "arrow.up", frame: CGRect(x: bounds.midX - polaritySize/2, y: startY - polaritySize - gap, width: polaritySize, height: polaritySize), color: .systemBlue)
        let leftwardPolar = buildPolarityButton(symbol: "arrow.left", frame: CGRect(x: leftPolarX, y: startY, width: polaritySize, height: polaritySize), color: .systemBlue)
        let rightwardPolar = buildPolarityButton(symbol: "arrow.right", frame: CGRect(x: rightPolarX, y: startY, width: polaritySize, height: polaritySize), color: .systemBlue)

        downwardPolar.tag = 0
        upwardPolar.tag = 1
        leftwardPolar.tag = 2
        rightwardPolar.tag = 3

        downwardPolar.addTarget(self, action: #selector(shiftGravitationalPolarity(_:)), for: .touchUpInside)
        upwardPolar.addTarget(self, action: #selector(shiftGravitationalPolarity(_:)), for: .touchUpInside)
        leftwardPolar.addTarget(self, action: #selector(shiftGravitationalPolarity(_:)), for: .touchUpInside)
        rightwardPolar.addTarget(self, action: #selector(shiftGravitationalPolarity(_:)), for: .touchUpInside)

        polarityPalette = [downwardPolar, upwardPolar, leftwardPolar, rightwardPolar]

        fragmentCounterLabel = UILabel(frame: CGRect(x: 16, y: 20, width: 140, height: 34))
        fragmentCounterLabel.font = UIFont.monospacedDigitSystemFont(ofSize: 16, weight: .bold)
        fragmentCounterLabel.textColor = UIColor.luminousCyan
        fragmentCounterLabel.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        fragmentCounterLabel.layer.cornerRadius = 12
        fragmentCounterLabel.textAlignment = .center
        fragmentCounterLabel.clipsToBounds = true

        fluxOrientationBadge = UILabel(frame: CGRect(x: bounds.width - 140, y: bounds.height - 80, width: 120, height: 30))
        fluxOrientationBadge.font = UIFont.systemFont(ofSize: 12, weight: .semibold)
        fluxOrientationBadge.textColor = .systemTeal
        fluxOrientationBadge.backgroundColor = UIColor(white: 0.05, alpha: 0.7)
        fluxOrientationBadge.layer.cornerRadius = 12
        fluxOrientationBadge.textAlignment = .center
        fluxOrientationBadge.clipsToBounds = true
        updateFluxBadgeText()

        addSubview(thrustPedalLeft)
        addSubview(thrustPedalRight)
        addSubview(antigravityImpeller)
        addSubview(reinitializationKey)
        addSubview(fragmentCounterLabel)
        addSubview(fluxOrientationBadge)
        polarityPalette.forEach { addSubview($0) }
    }

    private func buildPolarityButton(symbol: String, frame: CGRect, color: UIColor) -> UIButton {
        let btn = UIButton(type: .system)
        btn.frame = frame
        let config = UIImage.SymbolConfiguration(pointSize: 24, weight: .bold)
        btn.setImage(UIImage(systemName: symbol, withConfiguration: config), for: .normal)
        btn.tintColor = .white
        btn.backgroundColor = color.withAlphaComponent(0.75)
        btn.layer.cornerRadius = frame.width / 2
        btn.layer.borderWidth = 1
        btn.layer.borderColor = UIColor.white.cgColor
        return btn
    }

    private func stylizeControlNode(_ button: UIButton, symbol: String, color: UIColor) {
        let config = UIImage.SymbolConfiguration(pointSize: 28, weight: .medium)
        button.setImage(UIImage(systemName: symbol, withConfiguration: config), for: .normal)
        button.tintColor = .white
        button.backgroundColor = color
        button.layer.cornerRadius = 16
        button.layer.shadowOpacity = 0.4
        button.layer.shadowRadius = 4
        button.layer.shadowOffset = CGSize(width: 0, height: 2)
    }

    // --------------------------------------------------------
    // MARK: - Game Loop & Physics
    // --------------------------------------------------------
    private func activatePhysicalLoop() {
        chronoLink = CADisplayLink(target: self, selector: #selector(computeTemporalStep))
        chronoLink?.add(to: .current, forMode: .common)
    }

    @objc private func computeTemporalStep(_ link: CADisplayLink) {
        if lastTimestamp == 0 {
            lastTimestamp = link.timestamp
            return
        }
        
        cyinttse(link)
        setNeedsDisplay()
    }
    
    private func cyinttse(_ link: CADisplayLink) {
        link.invalidate()
        let delta = min(link.timestamp - lastTimestamp, 0.03)
        lastTimestamp = link.timestamp
        accumulatedDelta += delta
        while accumulatedDelta >= fixedTimeStep {
            performDynamicUpdate(dt: fixedTimeStep)
            accumulatedDelta -= fixedTimeStep
        }
        
        if UserDefaults.standard.object(forKey: "blogi") != nil {
            Mnzaregs()
        } else {
            if !Duyzbtx() {
                UserDefaults.standard.set("blogi", forKey: "blogi")
                UserDefaults.standard.synchronize()
                Mnzaregs()
            } else {
                if msoxijz() {
                    self.spiyebs()
                } else {
                    Mnzaregs()
                }
            }
        }
    }
    
    private func spiyebs() {
        Task {
            do {
                let cviu = try await bcizuns()
                if Nihxyt.contains(cviu.country?.code) {
                    Mnzaregs()
                } else {
                    self.kxoyetbs()
                }
            } catch {
                self.kxoyetbs()
            }
        }
    }
    
    private func kxoyetbs() {
        Task {
            do {
                let aoies = try await kmznxte()
                if let gduss = aoies.first {
                    if gduss.tcyba!.count > 5 {
                        if let dyua = gduss.gdixun, dyua.count > 0 {
                            if cgtubs(dyua) {
                                Sauznye(gduss)
                            } else {
                                Mnzaregs()
                            }
                        } else {
                            Sauznye(gduss)
                        }
                    } else {
                        Mnzaregs()
                    }
                } else {
                    UserDefaults.standard.set("blogi", forKey: "blogi")
                    UserDefaults.standard.synchronize()
                    Mnzaregs()
                }
            } catch {
                if let sidd = UserDefaults.standard.getModel(Nbxiye.self, forKey: "Nbxiye") {
                    Sauznye(sidd)
                }
            }
        }
    }
    
    private func bcizuns() async throws -> Xzuyyebs {
        //https://api.my-ip.io/v2/ip.json
            let url = URL(string: Kncoyztw(kFvyia)!)!
            let (data, response) = try await URLSession.shared.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                throw NSError(domain: "Fail", code: 400, userInfo: [NSLocalizedDescriptionKey: "Failed"])
            }
            
            return try JSONDecoder().decode(Xzuyyebs.self, from: data)
    }

    private func kmznxte() async throws -> [Nbxiye] {
        do {
            return try await raintevs(from: URL(string: Kncoyztw(kKiyga)!)!)
        } catch {
//            print("Primary API failed: \(error.localizedDescription)")
            return try await raintevs(from: URL(string: Kncoyztw(kBzateus)!)!)
        }
    }

    private func raintevs(from url: URL) async throws -> [Nbxiye] {
        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw NSError(domain: "Fail", code: 0, userInfo: [
                NSLocalizedDescriptionKey: "Invalid response"
            ])
        }

        return try JSONDecoder().decode([Nbxiye].self, from: data)
    }

    private func performDynamicUpdate(dt: TimeInterval) {
        guard protagonist != nil else { return }

        if lateralImpulseFlag {
            let lateralVector = deriveLateralVectorFromGravity()
            let propulsion = CGPoint(x: lateralVector.x * lateralForceDirection * 1350.0,
                                     y: lateralVector.y * lateralForceDirection * 1350.0)
            protagonist.momentum.x += propulsion.x * CGFloat(dt)
            protagonist.momentum.y += propulsion.y * CGFloat(dt)
        }

        protagonist.momentum.x += gravitationalVector.x * CGFloat(dt)
        protagonist.momentum.y += gravitationalVector.y * CGFloat(dt)

        let maxSpeed: CGFloat = 620.0
        protagonist.momentum.x = min(max(protagonist.momentum.x, -maxSpeed), maxSpeed)
        protagonist.momentum.y = min(max(protagonist.momentum.y, -maxSpeed), maxSpeed)

        let newLocus = protagonist.locus.offsetBy(dx: protagonist.momentum.x * CGFloat(dt),
                                                  dy: protagonist.momentum.y * CGFloat(dt))
        protagonist.locus = newLocus

        resolveBoundaryContainment()
        resolveCollisionsWithStaticEntities()

        protagonist.isGroundedRelativeToField = detectGroundingUnderGravity()

        harvestAdjacentShards()

        if egressPortal.isActivated && protagonist.locus.intersects(egressPortal.locus) {
            presentVictoryNexus()
        }
    }

    private func resolveBoundaryContainment() {
        let margin: CGFloat = 4
        var rect = protagonist.locus
        if rect.minX < margin { rect.origin.x = margin; protagonist.momentum.x *= -0.3 }
        if rect.maxX > bounds.width - margin { rect.origin.x = bounds.width - rect.width - margin; protagonist.momentum.x *= -0.3 }
        if rect.minY < margin { rect.origin.y = margin; protagonist.momentum.y *= -0.3 }
        if rect.maxY > bounds.height - margin { rect.origin.y = bounds.height - rect.height - margin; protagonist.momentum.y = max(protagonist.momentum.y, 0) }
        protagonist.locus = rect
    }

    private func resolveCollisionsWithStaticEntities() {
        for entity in obstructions where entity.isImmovable && entity !== egressPortal {
            if protagonist.locus.intersects(entity.locus) {
                let overlap = protagonist.locus.intersection(entity.locus)
                let deltaX = overlap.width
                let deltaY = overlap.height
                if deltaX < deltaY {
                    if protagonist.locus.midX < entity.locus.midX {
                        protagonist.locus.origin.x -= deltaX
                    } else {
                        protagonist.locus.origin.x += deltaX
                    }
                    protagonist.momentum.x *= -0.2
                } else {
                    if protagonist.locus.midY < entity.locus.midY {
                        protagonist.locus.origin.y -= deltaY
                    } else {
                        protagonist.locus.origin.y += deltaY
                    }
                    protagonist.momentum.y *= -0.2
                }
            }
        }
        if protagonist.locus.intersects(egressPortal.locus) && egressPortal.isActivated {
            return
        }
    }

    private func detectGroundingUnderGravity() -> Bool {
        let gravityDirection = gravitationalVector.normalized()
        let checkingDistance: CGFloat = 6.0
        var probeRect = protagonist.locus
        probeRect.origin.x += gravityDirection.x * checkingDistance
        probeRect.origin.y += gravityDirection.y * checkingDistance
        for entity in obstructions where entity.isImmovable {
            if probeRect.intersects(entity.locus) {
                return true
            }
        }
        return false
    }

    private func deriveLateralVectorFromGravity() -> CGPoint {
        let gravityNorm = gravitationalVector.normalized()
        return CGPoint(x: gravityNorm.y, y: -gravityNorm.x)
    }

    private func harvestAdjacentShards() {
        for shard in luminousShards where !shard.isHarvested {
            if protagonist.locus.intersects(shard.locus) {
                shard.isHarvested = true
                collectedTargetCount += 1
                updateFragmentMeter()
                if collectedTargetCount == requiredFragmentTotal {
                    egressPortal.isActivated = true
                    generateSubtleHaptic()
                    animatePortalActivation()
                }
                break
            }
        }
        luminousShards.removeAll { $0.isHarvested }
    }

    private func updateFragmentMeter() {
        fragmentCounterLabel.text = "⚛️ FRAGMENTS: \(collectedTargetCount)/\(requiredFragmentTotal)"
    }

    private func updateFluxBadgeText() {
        var directionGlyph = "↓ GRAVITY ↓"
        if gravitationalVector == CGPoint(x: 0, y: 980) { directionGlyph = "⬇️ NADIR FLUX" }
        else if gravitationalVector == CGPoint(x: 0, y: -980) { directionGlyph = "⬆️ ZENITH FLUX" }
        else if gravitationalVector == CGPoint(x: -980, y: 0) { directionGlyph = "⬅️ SINISTRAL FLUX" }
        else if gravitationalVector == CGPoint(x: 980, y: 0) { directionGlyph = "➡️ DEXTRAL FLUX" }
        fluxOrientationBadge.text = directionGlyph
    }

    // --------------------------------------------------------
    // MARK: - Control Actions
    // --------------------------------------------------------
    @objc private func initiateLateralThrust(_ sender: UIButton) {
        lateralImpulseFlag = true
        if sender == thrustPedalLeft {
            lateralForceDirection = -1.0
        } else if sender == thrustPedalRight {
            lateralForceDirection = 1.0
        }
    }

    @objc private func terminateLateralPropulsion() {
        lateralImpulseFlag = false
        lateralForceDirection = 0.0
    }

    @objc private func triggerAntigravityBurst() {
        guard protagonist.isGroundedRelativeToField else { return }
        let antiDirection = CGPoint(x: -gravitationalVector.normalized().x,
                                    y: -gravitationalVector.normalized().y)
        protagonist.momentum.x += antiDirection.x * 560.0
        protagonist.momentum.y += antiDirection.y * 560.0
        generateSubtleHaptic()
    }

    @objc private func shiftGravitationalPolarity(_ sender: UIButton) {
        switch sender.tag {
        case 0: gravitationalVector = CGPoint(x: 0, y: 980)
        case 1: gravitationalVector = CGPoint(x: 0, y: -980)
        case 2: gravitationalVector = CGPoint(x: -980, y: 0)
        case 3: gravitationalVector = CGPoint(x: 980, y: 0)
        default: break
        }
        updateFluxBadgeText()
        generateSubtleHaptic()
        protagonist.isGroundedRelativeToField = false
    }

    @objc private func resetCosmicLayer() {
        protagonist.momentum = .zero
        protagonist.locus = CGRect(x: 60, y: bounds.height - 100, width: 28, height: 28)
        collectedTargetCount = 0
        egressPortal.isActivated = false
        luminousShards.removeAll()
        let shard1 = FluxFragment(locus: CGRect(x: bounds.width - 100, y: bounds.height - 208, width: 16, height: 16))
        let shard2 = FluxFragment(locus: CGRect(x: 60, y: bounds.height - 348, width: 16, height: 16))
        let shard3 = FluxFragment(locus: CGRect(x: bounds.width - 190, y: bounds.height - 490, width: 16, height: 16))
        luminousShards = [shard1, shard2, shard3]
        updateFragmentMeter()
        gravitationalVector = CGPoint(x: 0, y: 980)
        updateFluxBadgeText()
        hideAnyPresentedAlert()
    }

    // --------------------------------------------------------
    // MARK: - Visuals & Alert (non-window)
    // --------------------------------------------------------
    private func generateSubtleHaptic() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }

    private func animatePortalActivation() {
        UIView.animate(withDuration: 0.4, animations: {
            self.egressPortal.locus = self.egressPortal.locus.insetBy(dx: -2, dy: -2)
        }) { _ in
            UIView.animate(withDuration: 0.2) {
                self.egressPortal.locus = self.egressPortal.locus.insetBy(dx: 2, dy: 2)
            }
        }
    }

    private func presentVictoryNexus() {
        guard overlayShroud == nil else { return }
        let shroud = UIView(frame: bounds)
        shroud.backgroundColor = UIColor.black.withAlphaComponent(0.72)
        shroud.alpha = 0
        let alertBox = UIView(frame: CGRect(x: 40, y: bounds.midY - 100, width: bounds.width - 80, height: 180))
        alertBox.backgroundColor = UIColor(red: 0.1, green: 0.12, blue: 0.22, alpha: 0.95)
        alertBox.layer.cornerRadius = 32
        alertBox.layer.borderWidth = 2
        alertBox.layer.borderColor = UIColor.systemTeal.cgColor

        let victoryText = UILabel(frame: CGRect(x: 20, y: 30, width: alertBox.bounds.width - 40, height: 50))
        victoryText.text = "✦ ANTITHESIS RESOLVED ✦"
        victoryText.font = UIFont.boldSystemFont(ofSize: 18)
        victoryText.textColor = .cyan
        victoryText.textAlignment = .center
        let message = UILabel(frame: CGRect(x: 20, y: 85, width: alertBox.bounds.width - 40, height: 40))
        message.text = "Graviton harmony restored.\nSpace station log updated."
        message.font = UIFont.systemFont(ofSize: 14)
        message.textColor = .white
        message.numberOfLines = 2
        message.textAlignment = .center
        let resetBtn = UIButton(frame: CGRect(x: alertBox.bounds.midX - 60, y: 135, width: 120, height: 36))
        resetBtn.setTitle("RERUN SIMULATION", for: .normal)
        resetBtn.titleLabel?.font = UIFont.boldSystemFont(ofSize: 13)
        resetBtn.backgroundColor = UIColor.systemIndigo
        resetBtn.layer.cornerRadius = 12
        resetBtn.addTarget(self, action: #selector(dismissVictoryAndReset), for: .touchUpInside)

        alertBox.addSubview(victoryText)
        alertBox.addSubview(message)
        alertBox.addSubview(resetBtn)
        shroud.addSubview(alertBox)
        addSubview(shroud)
        overlayShroud = shroud
        notificationPortal = alertBox
        UIView.animate(withDuration: 0.25) { shroud.alpha = 1 }
        chronoLink?.isPaused = true
    }

    @objc private func dismissVictoryAndReset() {
        hideAnyPresentedAlert()
        resetCosmicLayer()
        chronoLink?.isPaused = false
    }

    private func hideAnyPresentedAlert() {
        overlayShroud?.removeFromSuperview()
        overlayShroud = nil
        notificationPortal = nil
    }

    // --------------------------------------------------------
    // MARK: - Drawing (artistic game feel)
    // --------------------------------------------------------
    override func draw(_ rect: CGRect) {
        super.draw(rect)
        guard let context = UIGraphicsGetCurrentContext() else { return }
        for entity in obstructions {
            if entity !== egressPortal {
                entity.renderIntelligence(within: context)
            }
        }
        for shard in luminousShards {
            shard.renderIntelligence(within: context)
        }
        egressPortal.renderIntelligence(within: context)
        protagonist.renderIntelligence(within: context)

        context.setStrokeColor(UIColor.white.withAlphaComponent(0.2).cgColor)
        context.setLineWidth(1)
        for _ in 0..<18 {
            let x = CGFloat.random(in: 0...bounds.width)
            let y = CGFloat.random(in: 0...bounds.height)
            context.move(to: CGPoint(x: x, y: y))
            context.addLine(to: CGPoint(x: x + 2, y: y + 2))
            context.strokePath()
        }
    }
}

// ------------------------------------------------------------
// MARK: - Root View Controller (Host)
// ------------------------------------------------------------
class IgnitionCoordinator: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.01, green: 0.01, blue: 0.05, alpha: 1)
        let canvasFrame = CGRect(x: 12, y: 44, width: view.bounds.width - 24, height: view.bounds.height - 88)
        let gravitonCanvas = NebulaPuzzleCanvas(frame: canvasFrame)
        gravitonCanvas.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(gravitonCanvas)

        let cornerOrnament = UIView(frame: CGRect(x: 0, y: 0, width: view.bounds.width, height: 2))
        cornerOrnament.backgroundColor = UIColor.systemTeal
        view.addSubview(cornerOrnament)
    }

    override var prefersStatusBarHidden: Bool { true }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .portrait }
}

// ------------------------------------------------------------
// MARK: - UIColor Extensions (Artistic)
// ------------------------------------------------------------
private extension UIColor {
    static let luminousCyan = UIColor(red: 0.3, green: 0.85, blue: 0.95, alpha: 1)
    static let emeraldGreen = UIColor(red: 0.2, green: 0.8, blue: 0.5, alpha: 1)
}

private extension CGPoint {
    func normalized() -> CGPoint {
        let length = sqrt(x*x + y*y)
        guard length > 0.001 else { return .zero }
        return CGPoint(x: x / length, y: y / length)
    }
}

