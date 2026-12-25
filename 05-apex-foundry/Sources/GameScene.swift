import SpriteKit
import SwiftUI

final class GameScene: SKScene {
    weak var hud: GameHUDState?
    weak var input: ArcadeInput?

    private struct Deck {
        let y: CGFloat
        let xMin: CGFloat
        let xMax: CGFloat
        let conveyorSpeed: CGFloat
    }

    private struct Ladder {
        let x: CGFloat
        let yMin: CGFloat
        let yMax: CGFloat
    }

    private final class Shot {
        let node: SKShapeNode
        var vx: CGFloat
        var vy: CGFloat
        let fromPlayer: Bool
        init(node: SKShapeNode, vx: CGFloat, vy: CGFloat, fromPlayer: Bool) {
            self.node = node; self.vx = vx; self.vy = vy; self.fromPlayer = fromPlayer
        }
    }

    private final class Drone {
        let node: SKNode
        var hp: Int
        var vx: CGFloat
        var fireCD: TimeInterval
        let isSentinel: Bool
        init(node: SKNode, hp: Int, vx: CGFloat, isSentinel: Bool = false) {
            self.node = node; self.hp = hp; self.vx = vx
            self.fireCD = Double.random(in: 1.0...2.0); self.isSentinel = isSentinel
        }
    }

    private var worldLayer = SKNode()
    private var decks: [Deck] = []
    private var ladders: [Ladder] = []
    private var springPads: [CGPoint] = []
    private var shots: [Shot] = []
    private var drones: [Drone] = []
    private var playerNode = SKNode()

    private var px: CGFloat = 110
    private var py: CGFloat = 86
    private var vx: CGFloat = 0
    private var vy: CGFloat = 0
    private var facing: CGFloat = 1
    private var onGround = false
    private var onLadder = false

    private var fireCD: TimeInterval = 0
    private var overdriveCD: TimeInterval = 0
    private var droneSpawnCD: TimeInterval = 1.6
    private var invulnTimer: TimeInterval = 0
    private var stageClearTimer: TimeInterval = 0
    private var lastUpdate: TimeInterval = 0

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.08, green: 0.06, blue: 0.14, alpha: 1)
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
            self.hud?.specialCount = 3
            self.hud?.statusBanner = "SPIRE 1 — DESTROY THE CORE SENTINEL AT THE TOP!"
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
        decks.removeAll()
        ladders.removeAll()
        springPads.removeAll()
        shots.removeAll()
        drones.removeAll()
        stageClearTimer = 0
        invulnTimer = 0.8

        let conv: CGFloat = 42 + CGFloat(stage - 1) * 18
        decks = [
            Deck(y: 62, xMin: 40, xMax: 920, conveyorSpeed: 0),
            Deck(y: 175, xMin: 60, xMax: 840, conveyorSpeed: conv),
            Deck(y: 288, xMin: 120, xMax: 900, conveyorSpeed: -conv),
            Deck(y: 400, xMin: 60, xMax: 860, conveyorSpeed: conv),
            Deck(y: 500, xMin: 220, xMax: 740, conveyorSpeed: 0),
        ]

        for d in decks {
            let rect = CGRect(x: d.xMin, y: d.y - 7, width: d.xMax - d.xMin, height: 14)
            let node = SKShapeNode(rect: rect, cornerRadius: 4)
            node.fillColor = SKColor(red: 0.24, green: 0.28, blue: 0.38, alpha: 1)
            node.strokeColor = d.conveyorSpeed == 0
                ? SKColor(red: 0.93, green: 0.28, blue: 0.60, alpha: 1)
                : SKColor(red: 0.13, green: 0.83, blue: 0.93, alpha: 1)
            node.lineWidth = 2.5
            worldLayer.addChild(node)
        }

        ladders = [
            Ladder(x: 780, yMin: 62, yMax: 175),
            Ladder(x: 180, yMin: 175, yMax: 288),
            Ladder(x: 790, yMin: 288, yMax: 400),
            Ladder(x: 280, yMin: 400, yMax: 500),
            Ladder(x: 680, yMin: 400, yMax: 500),
        ]
        for l in ladders {
            let h = l.yMax - l.yMin
            let rail = SKShapeNode(rectOf: CGSize(width: 22, height: h))
            rail.fillColor = SKColor(red: 0.93, green: 0.28, blue: 0.60, alpha: 0.22)
            rail.strokeColor = SKColor(red: 0.93, green: 0.28, blue: 0.60, alpha: 0.9)
            rail.lineWidth = 2
            rail.position = CGPoint(x: l.x, y: l.yMin + h / 2)
            worldLayer.addChild(rail)
        }

        // Spring jump-pads
        springPads = [
            CGPoint(x: 130, y: 74),
            CGPoint(x: 820, y: 187),
            CGPoint(x: 160, y: 300),
        ]
        for sp in springPads {
            let pad = SKShapeNode(rectOf: CGSize(width: 34, height: 10), cornerRadius: 3)
            pad.fillColor = .yellow
            pad.strokeColor = .white
            pad.position = sp
            worldLayer.addChild(pad)
        }

        // Core Sentinel Boss at top deck
        let boss = SKNode()
        let ring = SKShapeNode(circleOfRadius: 32)
        ring.fillColor = SKColor(red: 0.93, green: 0.28, blue: 0.60, alpha: 0.35)
        ring.strokeColor = .cyan
        ring.lineWidth = 4
        boss.addChild(ring)
        let core = SKShapeNode(circleOfRadius: 14)
        core.fillColor = .white
        core.strokeColor = SKColor(red: 0.93, green: 0.28, blue: 0.60, alpha: 1)
        core.lineWidth = 3
        boss.addChild(core)
        boss.position = CGPoint(x: 480, y: 538)
        worldLayer.addChild(boss)
        drones.append(Drone(node: boss, hp: 260 + stage * 110, vx: 90, isSentinel: true))

        // Player
        playerNode = SKNode()
        let body = SKShapeNode(rectOf: CGSize(width: 24, height: 32), cornerRadius: 5)
        body.fillColor = SKColor(red: 0.13, green: 0.83, blue: 0.93, alpha: 1)
        body.strokeColor = .white
        body.lineWidth = 2
        playerNode.addChild(body)
        let visor = SKShapeNode(rectOf: CGSize(width: 16, height: 6), cornerRadius: 2)
        visor.fillColor = SKColor(red: 0.93, green: 0.28, blue: 0.60, alpha: 1)
        visor.strokeColor = .clear
        visor.position = CGPoint(x: 4, y: 8)
        playerNode.addChild(visor)

        px = 110; py = 86; vx = 0; vy = 0; onGround = true; onLadder = false
        playerNode.position = CGPoint(x: px, y: py)
        worldLayer.addChild(playerNode)
    }

    private func spawnSecurityDrone() {
        let d = SKShapeNode(circleOfRadius: 13)
        d.fillColor = SKColor(red: 0.98, green: 0.75, blue: 0.14, alpha: 1)
        d.strokeColor = .white
        d.lineWidth = 2
        let yLevels: [CGFloat] = [215, 325, 435]
        let fromLeft = Bool.random()
        d.position = CGPoint(x: fromLeft ? 40 : size.width - 40, y: yLevels.randomElement() ?? 215)
        worldLayer.addChild(d)
        drones.append(Drone(node: d, hp: 35, vx: fromLeft ? 120 : -120, isSentinel: false))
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
                        hud.specialCount += 2
                        hud.statusBanner = "SPIRE \(next) — CONVEYORS ACCELERATED!"
                    }
                    buildStage(next)
                }
            }
            return
        }

        if invulnTimer > 0 {
            invulnTimer -= dt
            playerNode.alpha = Int(invulnTimer * 18) % 2 == 0 ? 0.4 : 1.0
        } else {
            playerNode.alpha = 1.0
        }

        // Ladder logic
        let nearLadder = ladders.first { abs($0.x - px) < 22 && py >= $0.yMin - 10 && py <= $0.yMax + 24 }
        if let l = nearLadder, (input.up || input.down) {
            onLadder = true
            px += (l.x - px) * 0.35
            vy = 0
        }
        if onLadder {
            if let l = nearLadder {
                if input.up { py += 185 * CGFloat(dt) }
                if input.down { py -= 185 * CGFloat(dt) }
                if py > l.yMax + 18 || py < l.yMin + 8 || input.left || input.right { onLadder = false }
            } else {
                onLadder = false
            }
        } else {
            let speed: CGFloat = 255
            if input.left { vx = -speed; facing = -1 }
            else if input.right { vx = speed; facing = 1 }
            else { vx *= 0.76 }

            if input.jump && onGround {
                vy = 470; onGround = false
                SoundEngine.shared.play(.jump)
            }
            vy -= 1180 * CGFloat(dt)
            px += vx * CGFloat(dt)
            py += vy * CGFloat(dt)
            px = max(44, min(size.width - 44, px))

            onGround = false
            for d in decks {
                if px >= d.xMin - 8 && px <= d.xMax + 8 {
                    let top = d.y + 23
                    if vy <= 0 && py <= top && py >= top - 22 {
                        py = top; vy = 0; onGround = true
                        px += d.conveyorSpeed * CGFloat(dt)
                        break
                    }
                }
            }
            if py < 62 { py = 85; vy = 0; onGround = true }

            // Spring pads
            for sp in springPads {
                if hypot(sp.x - px, sp.y - py) < 26 && vy <= 0 {
                    vy = 610; onGround = false
                    SoundEngine.shared.play(.powerup)
                }
            }
        }
        playerNode.position = CGPoint(x: px, y: py)
        playerNode.xScale = facing

        // Plasma Rifle
        fireCD -= dt
        if input.fire && fireCD <= 0 {
            let aimUp = input.up
            let s = SKShapeNode(rectOf: CGSize(width: 12, height: 5), cornerRadius: 2)
            s.fillColor = .cyan
            s.strokeColor = .white
            s.position = CGPoint(x: px + facing * 18, y: py + (aimUp ? 16 : 2))
            worldLayer.addChild(s)
            shots.append(Shot(node: s, vx: aimUp ? 0 : facing * 640, vy: aimUp ? 640 : 0, fromPlayer: true))
            SoundEngine.shared.play(.shoot)
            fireCD = 0.14
        }

        // Overdrive EMP Shockwave (clears drones & damages boss)
        overdriveCD -= dt
        if input.special && overdriveCD <= 0 && hud.specialCount > 0 {
            DispatchQueue.main.async { hud.specialCount -= 1 }
            SoundEngine.shared.play(.explosion)
            let ring = SKShapeNode(circleOfRadius: 20)
            ring.strokeColor = SKColor(red: 0.93, green: 0.28, blue: 0.60, alpha: 1)
            ring.lineWidth = 6
            ring.fillColor = .clear
            ring.position = playerNode.position
            worldLayer.addChild(ring)
            ring.run(.sequence([.group([.scale(to: 24, duration: 0.35), .fadeOut(withDuration: 0.35)]), .removeFromParent()]))

            for j in stride(from: drones.count - 1, through: 0, by: -1) {
                let d = drones[j]
                d.hp -= 90
                if d.hp <= 0 {
                    let wasBoss = d.isSentinel
                    addScore(wasBoss ? 3000 : 150, at: d.node.position)
                    d.node.removeFromParent()
                    drones.remove(at: j)
                    if wasBoss { triggerStageClear() }
                }
            }
            overdriveCD = 0.8
        }

        // Spawn security drones
        droneSpawnCD -= dt
        if droneSpawnCD <= 0 && drones.count < 6 {
            spawnSecurityDrone()
            droneSpawnCD = max(1.0, 2.2 - Double(hud.stage - 1) * 0.35)
        }

        // Update drones & sentinel boss
        for d in drones {
            d.node.position.x += d.vx * CGFloat(dt)
            if d.isSentinel {
                if d.node.position.x < 260 || d.node.position.x > 700 { d.vx = -d.vx }
            } else {
                if d.node.position.x < 60 || d.node.position.x > size.width - 60 { d.vx = -d.vx }
            }
            d.fireCD -= dt
            if d.fireCD <= 0 {
                let orb = SKShapeNode(circleOfRadius: d.isSentinel ? 7 : 5)
                orb.fillColor = SKColor(red: 0.93, green: 0.28, blue: 0.60, alpha: 1)
                orb.strokeColor = .yellow
                orb.position = d.node.position
                worldLayer.addChild(orb)
                let dx = px - d.node.position.x
                let dy = py - d.node.position.y
                let len = max(1, hypot(dx, dy))
                let spd: CGFloat = d.isSentinel ? 290 : 230
                shots.append(Shot(node: orb, vx: dx / len * spd, vy: dy / len * spd, fromPlayer: false))
                d.fireCD = d.isSentinel ? max(0.85, 1.4 - Double(hud.stage - 1) * 0.2) : 2.1
            }
        }

        // Update shots
        for i in stride(from: shots.count - 1, through: 0, by: -1) {
            let s = shots[i]
            s.node.position.x += s.vx * CGFloat(dt)
            s.node.position.y += s.vy * CGFloat(dt)
            var remove = false

            if s.fromPlayer {
                for j in stride(from: drones.count - 1, through: 0, by: -1) {
                    let d = drones[j]
                    let r: CGFloat = d.isSentinel ? 34 : 18
                    if hypot(s.node.position.x - d.node.position.x, s.node.position.y - d.node.position.y) < r {
                        d.hp -= 24
                        remove = true
                        if d.hp <= 0 {
                            SoundEngine.shared.play(.explosion)
                            let wasBoss = d.isSentinel
                            addScore(wasBoss ? 3000 : 180, at: d.node.position)
                            d.node.removeFromParent()
                            drones.remove(at: j)
                            if wasBoss { triggerStageClear() }
                        }
                        break
                    }
                }
            } else if invulnTimer <= 0 && hypot(s.node.position.x - px, s.node.position.y - py) < 20 {
                remove = true
                damagePlayer(amount: 20)
            }

            if remove || s.node.position.x < -30 || s.node.position.x > size.width + 30 || s.node.position.y < -30 || s.node.position.y > size.height + 30 {
                s.node.removeFromParent()
                shots.remove(at: i)
            }
        }
    }

    private func triggerStageClear() {
        stageClearTimer = 1.6
        SoundEngine.shared.play(.victory)
        DispatchQueue.main.async { self.hud?.statusBanner = "CORE SENTINEL SHATTERED!" }
    }

    private func damagePlayer(amount: Int) {
        guard let hud else { return }
        SoundEngine.shared.play(.hit)
        invulnTimer = 0.85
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
                    hud.statusBanner = "SYSTEM RESTORED! \(hud.lives) LIVES LEFT"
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
}
