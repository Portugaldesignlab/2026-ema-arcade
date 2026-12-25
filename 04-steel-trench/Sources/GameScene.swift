import SpriteKit
import SwiftUI

final class GameScene: SKScene {
    weak var hud: GameHUDState?
    weak var input: ArcadeInput?

    private final class Shell {
        let node: SKShapeNode
        var vx: CGFloat
        var vy: CGFloat
        let fromPlayer: Bool
        let heavy: Bool
        let damage: Int
        init(node: SKShapeNode, vx: CGFloat, vy: CGFloat, fromPlayer: Bool, heavy: Bool = false, damage: Int = 22) {
            self.node = node; self.vx = vx; self.vy = vy
            self.fromPlayer = fromPlayer; self.heavy = heavy; self.damage = damage
        }
    }

    private final class Target {
        let node: SKNode
        var hp: Int
        var fireCD: TimeInterval
        let isBoss: Bool
        var vx: CGFloat
        init(node: SKNode, hp: Int, isBoss: Bool = false, vx: CGFloat = -65) {
            self.node = node; self.hp = hp; self.fireCD = Double.random(in: 0.9...1.8)
            self.isBoss = isBoss; self.vx = vx
        }
    }

    private var worldLayer = SKNode()
    private var tankNode = SKNode()
    private var pilotNode = SKNode()
    private var shells: [Shell] = []
    private var targets: [Target] = []
    private var captives: [SKNode] = []

    private var inTank = true
    private var px: CGFloat = 150
    private var py: CGFloat = 112
    private var vy: CGFloat = 0
    private var tankX: CGFloat = 150
    private var facing: CGFloat = 1
    private var onGround = true
    private let groundY: CGFloat = 88

    private var fireCD: TimeInterval = 0
    private var cannonCD: TimeInterval = 0
    private var ejectCD: TimeInterval = 0
    private var spawnCD: TimeInterval = 1.0
    private var invulnTimer: TimeInterval = 0
    private var trenchProgress: CGFloat = 0
    private var bossSpawned = false
    private var stageClearTimer: TimeInterval = 0
    private var lastUpdate: TimeInterval = 0

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.08, green: 0.12, blue: 0.17, alpha: 1)
        if worldLayer.parent == nil {
            addChild(worldLayer)
            buildStage(1)
        }
    }

    func startGame() {
        isPaused = false
        DispatchQueue.main.async {
            self.hud?.score = 0
            self.hud?.lives = 3
            self.hud?.health = 100
            self.hud?.stage = 1
            self.hud?.specialCount = 6
            self.hud?.statusBanner = "TRENCH 1 — IRON BEETLE ONLINE! (E TO EJECT)"
            self.hud?.mode = .playing
        }
        buildStage(1)
    }

    func togglePause() {
        guard let hud else { return }
        if hud.mode == .playing {
            isPaused = true
            DispatchQueue.main.async { hud.mode = .paused }
        } else if hud.mode == .paused {
            isPaused = false
            lastUpdate = 0
            DispatchQueue.main.async { hud.mode = .playing }
        }
    }

    private func buildStage(_ stage: Int) {
        worldLayer.removeAllChildren()
        shells.removeAll()
        targets.removeAll()
        captives.removeAll()
        inTank = true
        trenchProgress = 0
        bossSpawned = false
        stageClearTimer = 0
        invulnTimer = 0.8

        // Subterranean bunker steel ribs
        for i in 0..<10 {
            let rib = SKShapeNode(rectOf: CGSize(width: 24, height: size.height))
            rib.fillColor = SKColor(red: 0.12, green: 0.18, blue: 0.24, alpha: 0.65)
            rib.strokeColor = .clear
            rib.position = CGPoint(x: CGFloat(i) * 110 + 30, y: size.height / 2)
            worldLayer.addChild(rib)
        }

        // Armored rail floor
        let floor = SKShapeNode(rectOf: CGSize(width: size.width, height: groundY))
        floor.fillColor = SKColor(red: 0.18, green: 0.22, blue: 0.27, alpha: 1)
        floor.strokeColor = SKColor(red: 0.22, green: 0.74, blue: 0.97, alpha: 0.8)
        floor.lineWidth = 3
        floor.position = CGPoint(x: size.width / 2, y: groundY / 2)
        worldLayer.addChild(floor)

        // Iron Beetle Mini-Tank
        tankNode = SKNode()
        let hull = SKShapeNode(rectOf: CGSize(width: 58, height: 32), cornerRadius: 8)
        hull.fillColor = SKColor(red: 0.58, green: 0.64, blue: 0.72, alpha: 1)
        hull.strokeColor = .white
        hull.lineWidth = 2
        tankNode.addChild(hull)
        let visor = SKShapeNode(rectOf: CGSize(width: 18, height: 10), cornerRadius: 3)
        visor.fillColor = SKColor(red: 0.22, green: 0.74, blue: 0.97, alpha: 1)
        visor.strokeColor = .clear
        visor.position = CGPoint(x: 12, y: 8)
        tankNode.addChild(visor)
        let treads = SKShapeNode(rectOf: CGSize(width: 64, height: 12), cornerRadius: 5)
        treads.fillColor = SKColor(red: 0.08, green: 0.10, blue: 0.15, alpha: 1)
        treads.strokeColor = SKColor(red: 0.4, green: 0.5, blue: 0.6, alpha: 1)
        treads.position = CGPoint(x: 0, y: -16)
        tankNode.addChild(treads)
        let barrel = SKShapeNode(rectOf: CGSize(width: 28, height: 7), cornerRadius: 2)
        barrel.fillColor = .orange
        barrel.strokeColor = .clear
        barrel.position = CGPoint(x: 34, y: 4)
        tankNode.addChild(barrel)

        // On-foot pilot
        pilotNode = SKNode()
        let pBody = SKShapeNode(rectOf: CGSize(width: 18, height: 28), cornerRadius: 4)
        pBody.fillColor = SKColor(red: 0.22, green: 0.74, blue: 0.97, alpha: 1)
        pBody.strokeColor = .white
        pBody.lineWidth = 2
        pilotNode.addChild(pBody)
        pilotNode.isHidden = true

        px = 150; py = groundY + 24; tankX = 150; vy = 0; onGround = true
        tankNode.position = CGPoint(x: px, y: py)
        pilotNode.position = CGPoint(x: px, y: py)
        worldLayer.addChild(tankNode)
        worldLayer.addChild(pilotNode)
    }

    private func spawnDroneOrBunker() {
        let stage = hud?.stage ?? 1
        let isDrone = Bool.random()
        let node = SKNode()
        let body = SKShapeNode(rectOf: isDrone ? CGSize(width: 30, height: 22) : CGSize(width: 44, height: 34), cornerRadius: 6)
        body.fillColor = isDrone
            ? SKColor(red: 0.95, green: 0.45, blue: 0.15, alpha: 1)
            : SKColor(red: 0.42, green: 0.48, blue: 0.55, alpha: 1)
        body.strokeColor = .yellow
        body.lineWidth = 2
        node.addChild(body)
        let y = isDrone ? CGFloat.random(in: (groundY + 95)...(groundY + 230)) : groundY + 20
        node.position = CGPoint(x: size.width + 30, y: y)
        worldLayer.addChild(node)
        targets.append(Target(node: node, hp: (isDrone ? 35 : 65) + stage * 20, vx: isDrone ? -120 : -65))
    }

    private func spawnCaptive() {
        let c = SKShapeNode(rectOf: CGSize(width: 20, height: 28), cornerRadius: 4)
        c.fillColor = .yellow
        c.strokeColor = .white
        c.lineWidth = 2
        c.position = CGPoint(x: size.width - 30, y: groundY + 18)
        worldLayer.addChild(c)
        captives.append(c)
    }

    private func spawnRailBoss() {
        bossSpawned = true
        let stage = hud?.stage ?? 1
        let node = SKNode()
        let train = SKShapeNode(rectOf: CGSize(width: 140, height: 84), cornerRadius: 8)
        train.fillColor = SKColor(red: 0.25, green: 0.28, blue: 0.34, alpha: 1)
        train.strokeColor = .cyan
        train.lineWidth = 3
        node.addChild(train)
        let cannon = SKShapeNode(rectOf: CGSize(width: 60, height: 18), cornerRadius: 4)
        cannon.fillColor = .orange
        cannon.strokeColor = .yellow
        cannon.position = CGPoint(x: -75, y: 18)
        node.addChild(cannon)
        node.position = CGPoint(x: size.width - 105, y: groundY + 46)
        worldLayer.addChild(node)
        targets.append(Target(node: node, hp: 420 + stage * 160, isBoss: true, vx: 0))
        DispatchQueue.main.async { self.hud?.statusBanner = "BOSS: RAIL-CANNON TRAIN INBOUND!" }
        SoundEngine.shared.play(.cannon)
    }

    override func update(_ currentTime: TimeInterval) {
        guard let hud, let input, hud.mode == .playing else {
            lastUpdate = currentTime
            return
        }
        let dt = lastUpdate == 0 ? 1.0 / 60.0 : min(0.05, currentTime - lastUpdate)
        lastUpdate = currentTime

        if stageClearTimer > 0 {
            stageClearTimer -= dt
            if stageClearTimer <= 0 {
                let next = hud.stage + 1
                if next > 3 {
                    DispatchQueue.main.async {
                        hud.updateHighScoreIfNeeded()
                        hud.statusBanner = ""
                        hud.mode = .victory
                    }
                    SoundEngine.shared.play(.victory)
                } else {
                    DispatchQueue.main.async {
                        hud.stage = next
                        hud.health = 100
                        hud.specialCount += 4
                        hud.statusBanner = "TRENCH \(next) — ARMOR RECHARGED!"
                    }
                    buildStage(next)
                }
            }
            return
        }

        if invulnTimer > 0 { invulnTimer -= dt }
        ejectCD -= dt

        // Eject / Board Mini-Tank
        if input.interact && ejectCD <= 0 {
            if inTank {
                inTank = false
                tankX = px
                pilotNode.isHidden = false
                vy = 320
                onGround = false
                DispatchQueue.main.async { hud.statusBanner = "ON FOOT! PRESS E NEAR TANK TO BOARD" }
            } else if abs(px - tankX) < 55 {
                inTank = true
                pilotNode.isHidden = true
                DispatchQueue.main.async { hud.statusBanner = "IRON BEETLE BOARDED!" }
            }
            SoundEngine.shared.play(.pickup)
            ejectCD = 0.45
        }

        let speed: CGFloat = inTank ? 235 : 295
        if input.left { px -= speed * CGFloat(dt); facing = -1 }
        if input.right {
            px += speed * CGFloat(dt); facing = 1
            if !bossSpawned { trenchProgress += speed * CGFloat(dt) }
        }
        px = max(48, min(size.width - 190, px))

        if input.jump && onGround {
            vy = inTank ? 420 : 510
            onGround = false
            SoundEngine.shared.play(.jump)
        }
        vy -= 1220 * CGFloat(dt)
        py += vy * CGFloat(dt)
        let floorOffset: CGFloat = inTank ? 24 : 16
        if py <= groundY + floorOffset {
            py = groundY + floorOffset; vy = 0; onGround = true
        }

        if inTank {
            tankX = px
            tankNode.position = CGPoint(x: px, y: py)
            tankNode.xScale = facing
            tankNode.alpha = invulnTimer > 0 ? 0.55 : 1.0
        } else {
            tankNode.position = CGPoint(x: tankX, y: groundY + 24)
            pilotNode.position = CGPoint(x: px, y: py)
            pilotNode.xScale = facing
            pilotNode.alpha = invulnTimer > 0 ? 0.55 : 1.0
        }

        // Vulcan Rapid Fire
        fireCD -= dt
        if input.fire && fireCD <= 0 {
            let aimUp = input.up
            let svx: CGFloat = aimUp ? facing * 140 : facing * 660
            let svy: CGFloat = aimUp ? 600 : 0
            let s = SKShapeNode(rectOf: CGSize(width: 12, height: 5), cornerRadius: 2)
            s.fillColor = inTank ? .cyan : .yellow
            s.strokeColor = .clear
            s.position = CGPoint(x: px + facing * (inTank ? 36 : 16), y: py + 4)
            worldLayer.addChild(s)
            shells.append(Shell(node: s, vx: svx, vy: svy, fromPlayer: true, damage: inTank ? 26 : 18))
            SoundEngine.shared.play(.shoot)
            fireCD = inTank ? 0.10 : 0.16
        }

        // Heavy Tank Cannon
        cannonCD -= dt
        if input.special && cannonCD <= 0 && hud.specialCount > 0 {
            DispatchQueue.main.async { hud.specialCount -= 1 }
            let c = SKShapeNode(circleOfRadius: 9)
            c.fillColor = .orange
            c.strokeColor = .white
            c.position = CGPoint(x: px + facing * 36, y: py + 8)
            worldLayer.addChild(c)
            shells.append(Shell(node: c, vx: facing * 430, vy: 280, fromPlayer: true, heavy: true, damage: 120))
            SoundEngine.shared.play(.cannon)
            cannonCD = 0.5
        }

        // Spawning
        if !bossSpawned {
            spawnCD -= dt
            if spawnCD <= 0 {
                spawnDroneOrBunker()
                if Int.random(in: 0...4) == 0 { spawnCaptive() }
                spawnCD = max(0.8, 1.7 - Double(hud.stage - 1) * 0.25)
            }
            if trenchProgress > 1450 {
                spawnRailBoss()
            }
        }

        // Captives rescue
        for i in stride(from: captives.count - 1, through: 0, by: -1) {
            let c = captives[i]
            c.position.x -= 45 * CGFloat(dt)
            if hypot(c.position.x - px, c.position.y - py) < 38 {
                SoundEngine.shared.play(.powerup)
                addScore(500, at: c.position)
                DispatchQueue.main.async {
                    hud.specialCount += 2
                    hud.health = min(100, hud.health + 25)
                    hud.statusBanner = "ENGINEER RESCUED! +2 CANNON SHELLS"
                }
                c.removeFromParent()
                captives.remove(at: i)
            } else if c.position.x < -30 {
                c.removeFromParent()
                captives.remove(at: i)
            }
        }

        // Targets update
        for t in targets {
            if t.isBoss {
                t.fireCD -= dt
                if t.fireCD <= 0 {
                    for vyVal in [-30.0, 20.0, 120.0] {
                        let s = SKShapeNode(circleOfRadius: 8)
                        s.fillColor = .red
                        s.strokeColor = .yellow
                        s.position = CGPoint(x: t.node.position.x - 80, y: t.node.position.y + 16)
                        worldLayer.addChild(s)
                        shells.append(Shell(node: s, vx: -340, vy: CGFloat(vyVal), fromPlayer: false, damage: 18))
                    }
                    SoundEngine.shared.play(.cannon)
                    t.fireCD = max(0.95, 1.5 - Double(hud.stage - 1) * 0.2)
                }
            } else {
                t.node.position.x += t.vx * CGFloat(dt)
                t.fireCD -= dt
                if t.fireCD <= 0 && t.node.position.x < size.width - 20 {
                    let s = SKShapeNode(circleOfRadius: 5)
                    s.fillColor = .orange
                    s.strokeColor = .clear
                    s.position = CGPoint(x: t.node.position.x - 16, y: t.node.position.y)
                    worldLayer.addChild(s)
                    shells.append(Shell(node: s, vx: -280, vy: 0, fromPlayer: false, damage: 14))
                    t.fireCD = Double.random(in: 1.3...2.1)
                }
            }
        }

        // Shells update
        for i in stride(from: shells.count - 1, through: 0, by: -1) {
            let s = shells[i]
            if s.heavy { s.vy -= 720 * CGFloat(dt) }
            s.node.position.x += s.vx * CGFloat(dt)
            s.node.position.y += s.vy * CGFloat(dt)

            var remove = false
            if s.fromPlayer {
                for j in stride(from: targets.count - 1, through: 0, by: -1) {
                    let t = targets[j]
                    let r: CGFloat = t.isBoss ? 72 : 26
                    if hypot(s.node.position.x - t.node.position.x, s.node.position.y - t.node.position.y) < r {
                        t.hp -= s.damage
                        spawnBlast(at: s.node.position, color: s.heavy ? .orange : .cyan)
                        remove = true
                        if t.hp <= 0 {
                            SoundEngine.shared.play(.explosion)
                            spawnBlast(at: t.node.position, color: .orange)
                            addScore(t.isBoss ? 3000 : 200, at: t.node.position)
                            let wasBoss = t.isBoss
                            t.node.removeFromParent()
                            targets.remove(at: j)
                            if wasBoss {
                                stageClearTimer = 1.6
                                SoundEngine.shared.play(.victory)
                                DispatchQueue.main.async { hud.statusBanner = "RAIL-CANNON TRAIN DEMOLISHED!" }
                            }
                        }
                        break
                    }
                }
            } else if invulnTimer <= 0 && hypot(s.node.position.x - px, s.node.position.y - py) < (inTank ? 30 : 18) {
                remove = true
                let dmg = inTank ? max(8, s.damage / 2) : s.damage
                damagePlayer(amount: dmg)
            }

            if remove || s.node.position.x < -40 || s.node.position.x > size.width + 40 || s.node.position.y < groundY {
                s.node.removeFromParent()
                shells.remove(at: i)
            }
        }

        for j in stride(from: targets.count - 1, through: 0, by: -1) {
            if !targets[j].isBoss && targets[j].node.position.x < -50 {
                targets[j].node.removeFromParent()
                targets.remove(at: j)
            }
        }
    }

    private func damagePlayer(amount: Int) {
        guard let hud else { return }
        SoundEngine.shared.play(.hit)
        invulnTimer = 0.75
        DispatchQueue.main.async {
            hud.health -= amount
            if hud.health <= 0 {
                hud.lives -= 1
                if hud.lives <= 0 {
                    hud.health = 0
                    hud.updateHighScoreIfNeeded()
                    hud.statusBanner = ""
                    hud.mode = .gameOver
                } else {
                    hud.health = 100
                    hud.statusBanner = "NEW CHASSIS DROPPED! \(hud.lives) LIVES LEFT"
                }
            }
        }
    }

    private func addScore(_ pts: Int, at pos: CGPoint) {
        guard let hud else { return }
        DispatchQueue.main.async {
            hud.score += pts
            hud.updateHighScoreIfNeeded()
        }
        let lbl = SKLabelNode(fontNamed: "Menlo-Bold")
        lbl.text = "+\(pts)"
        lbl.fontSize = 14
        lbl.fontColor = .yellow
        lbl.position = pos
        worldLayer.addChild(lbl)
        lbl.run(.sequence([.group([.moveBy(x: 0, y: 26, duration: 0.5), .fadeOut(withDuration: 0.5)]), .removeFromParent()]))
    }

    private func spawnBlast(at pos: CGPoint, color: SKColor) {
        for _ in 0..<8 {
            let p = SKShapeNode(rectOf: CGSize(width: 6, height: 6))
            p.fillColor = color
            p.strokeColor = .clear
            p.position = pos
            worldLayer.addChild(p)
            p.run(.sequence([.group([.moveBy(x: CGFloat.random(in: -50...50), y: CGFloat.random(in: -35...55), duration: 0.3), .fadeOut(withDuration: 0.3)]), .removeFromParent()]))
        }
    }
}
