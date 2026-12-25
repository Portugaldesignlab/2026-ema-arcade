import SpriteKit
import SwiftUI

final class GameScene: SKScene {
    weak var hud: GameHUDState?
    weak var input: ArcadeInput?

    private struct Platform {
        let yLeft: CGFloat
        let yRight: CGFloat
        let xMin: CGFloat
        let xMax: CGFloat
        func yAt(x: CGFloat) -> CGFloat {
            let t = max(0, min(1, (x - xMin) / max(1, xMax - xMin)))
            return yLeft + (yRight - yLeft) * t
        }
    }

    private struct Ladder {
        let x: CGFloat
        let yBottom: CGFloat
        let yTop: CGFloat
    }

    private final class Barrel {
        let node: SKNode
        var vx: CGFloat
        var vy: CGFloat = 0
        var tier: Int
        var scoredJump = false
        init(node: SKNode, vx: CGFloat, tier: Int) {
            self.node = node; self.vx = vx; self.tier = tier
        }
    }

    private var platforms: [Platform] = []
    private var ladders: [Ladder] = []
    private var barrels: [Barrel] = []
    private var pickups: [SKNode] = []

    private var playerNode = SKNode()
    private var hammerVisual = SKShapeNode()
    private var bossNode = SKNode()
    private var goalNode = SKNode()
    private var worldLayer = SKNode()

    private var px: CGFloat = 120
    private var py: CGFloat = 80
    private var vx: CGFloat = 0
    private var vy: CGFloat = 0
    private var facing: CGFloat = 1
    private var onGround = false
    private var onLadder = false
    private var hammerTimer: TimeInterval = 0
    private var invulnTimer: TimeInterval = 0
    private var barrelSpawnTimer: TimeInterval = 0
    private var lastUpdate: TimeInterval = 0
    private var climbSoundCD: TimeInterval = 0
    private var stageClearTimer: TimeInterval = 0

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.08, green: 0.05, blue: 0.12, alpha: 1)
        if worldLayer.parent == nil {
            addChild(worldLayer)
            buildLevel(stage: 1)
        }
    }

    func startGame() {
        isPaused = false
        DispatchQueue.main.async {
            self.hud?.score = 0
            self.hud?.lives = 3
            self.hud?.health = 100
            self.hud?.stage = 1
            self.hud?.specialCount = 1
            self.hud?.statusBanner = "STAGE 1 — CLIMB TO THE CANARY!"
            self.hud?.mode = .playing
        }
        buildLevel(stage: 1)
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

    private func buildLevel(stage: Int) {
        worldLayer.removeAllChildren()
        platforms.removeAll()
        ladders.removeAll()
        barrels.removeAll()
        pickups.removeAll()
        hammerTimer = 0
        invulnTimer = 0.8
        barrelSpawnTimer = 1.0
        stageClearTimer = 0

        // Ambient Foundry Backdrop
        for i in 0..<8 {
            let beam = SKShapeNode(rectOf: CGSize(width: 16, height: size.height))
            beam.fillColor = SKColor(red: 0.14, green: 0.09, blue: 0.18, alpha: 0.5)
            beam.strokeColor = .clear
            beam.position = CGPoint(x: CGFloat(i) * 135 + 40, y: size.height / 2)
            worldLayer.addChild(beam)
        }

        let slope: CGFloat = stage == 2 ? 26 : 18
        platforms = [
            Platform(yLeft: 64, yRight: 64 + slope * 0.4, xMin: 40, xMax: 920),
            Platform(yLeft: 170 + slope, yRight: 170, xMin: 40, xMax: 860),
            Platform(yLeft: 274, yRight: 274 + slope, xMin: 100, xMax: 920),
            Platform(yLeft: 380 + slope, yRight: 380, xMin: 40, xMax: 860),
            Platform(yLeft: 486, yRight: 486, xMin: 180, xMax: 780),
        ]

        for p in platforms {
            let path = CGMutablePath()
            path.move(to: CGPoint(x: p.xMin, y: p.yLeft))
            path.addLine(to: CGPoint(x: p.xMax, y: p.yRight))
            let girder = SKShapeNode(path: path)
            girder.strokeColor = SKColor(red: 0.90, green: 0.22, blue: 0.27, alpha: 1)
            girder.lineWidth = 14
            worldLayer.addChild(girder)

            // Rivets
            let count = Int((p.xMax - p.xMin) / 36)
            for i in 0...count {
                let x = p.xMin + CGFloat(i) * 36
                let dot = SKShapeNode(circleOfRadius: 2.5)
                dot.fillColor = SKColor(red: 1.0, green: 0.72, blue: 0.45, alpha: 0.9)
                dot.strokeColor = .clear
                dot.position = CGPoint(x: x, y: p.yAt(x: x))
                worldLayer.addChild(dot)
            }
        }

        ladders = [
            Ladder(x: 780, yBottom: platforms[0].yAt(x: 780), yTop: platforms[1].yAt(x: 780)),
            Ladder(x: 340, yBottom: platforms[0].yAt(x: 340), yTop: platforms[1].yAt(x: 340)),
            Ladder(x: 170, yBottom: platforms[1].yAt(x: 170), yTop: platforms[2].yAt(x: 170)),
            Ladder(x: 560, yBottom: platforms[1].yAt(x: 560), yTop: platforms[2].yAt(x: 560)),
            Ladder(x: 780, yBottom: platforms[2].yAt(x: 780), yTop: platforms[3].yAt(x: 780)),
            Ladder(x: 420, yBottom: platforms[2].yAt(x: 420), yTop: platforms[3].yAt(x: 420)),
            Ladder(x: 240, yBottom: platforms[3].yAt(x: 240), yTop: platforms[4].yAt(x: 240)),
            Ladder(x: 680, yBottom: platforms[3].yAt(x: 680), yTop: platforms[4].yAt(x: 680)),
        ]

        for l in ladders {
            let h = l.yTop - l.yBottom
            for dx in [-11.0, 11.0] {
                let rail = SKShapeNode(rectOf: CGSize(width: 4, height: h))
                rail.fillColor = SKColor(red: 0.30, green: 0.79, blue: 0.94, alpha: 1)
                rail.strokeColor = .clear
                rail.position = CGPoint(x: l.x + CGFloat(dx), y: l.yBottom + h / 2)
                worldLayer.addChild(rail)
            }
            var y = l.yBottom + 12
            while y < l.yTop - 6 {
                let rung = SKShapeNode(rectOf: CGSize(width: 22, height: 3))
                rung.fillColor = SKColor(red: 0.65, green: 0.92, blue: 1.0, alpha: 1)
                rung.strokeColor = .clear
                rung.position = CGPoint(x: l.x, y: y)
                worldLayer.addChild(rung)
                y += 16
            }
        }

        // Goliath Automaton (Barrel Thrower) at tier 3 left
        bossNode = SKNode()
        let body = SKShapeNode(rectOf: CGSize(width: 54, height: 50), cornerRadius: 8)
        body.fillColor = SKColor(red: 0.55, green: 0.25, blue: 0.16, alpha: 1)
        body.strokeColor = SKColor(red: 1.0, green: 0.62, blue: 0.11, alpha: 1)
        body.lineWidth = 3
        bossNode.addChild(body)
        let visor = SKShapeNode(rectOf: CGSize(width: 34, height: 10), cornerRadius: 3)
        visor.fillColor = SKColor(red: 1.0, green: 0.82, blue: 0.2, alpha: 1)
        visor.strokeColor = .clear
        visor.position = CGPoint(x: 0, y: 10)
        bossNode.addChild(visor)
        bossNode.position = CGPoint(x: 110, y: platforms[3].yAt(x: 110) + 32)
        worldLayer.addChild(bossNode)

        // Goal: Golden Mechanical Canary at top girder
        goalNode = SKNode()
        let cage = SKShapeNode(rectOf: CGSize(width: 44, height: 42), cornerRadius: 10)
        cage.fillColor = SKColor(red: 1.0, green: 0.82, blue: 0.25, alpha: 0.2)
        cage.strokeColor = SKColor(red: 1.0, green: 0.85, blue: 0.3, alpha: 1)
        cage.lineWidth = 3
        goalNode.addChild(cage)
        let bird = SKShapeNode(circleOfRadius: 11)
        bird.fillColor = SKColor(red: 1.0, green: 0.86, blue: 0.18, alpha: 1)
        bird.strokeColor = .white
        bird.lineWidth = 1.5
        goalNode.addChild(bird)
        goalNode.position = CGPoint(x: 480, y: platforms[4].yAt(x: 480) + 30)
        worldLayer.addChild(goalNode)

        // Pickups: 2 Golden Hammers
        let hammerPositions = [
            CGPoint(x: 500, y: platforms[1].yAt(x: 500) + 32),
            CGPoint(x: 320, y: platforms[2].yAt(x: 320) + 32),
        ]
        for pos in hammerPositions {
            let p = SKShapeNode(rectOf: CGSize(width: 20, height: 20), cornerRadius: 4)
            p.fillColor = SKColor(red: 1.0, green: 0.78, blue: 0.15, alpha: 1)
            p.strokeColor = .white
            p.lineWidth = 2
            p.position = pos
            p.name = "hammer"
            worldLayer.addChild(p)
            pickups.append(p)
        }

        // Player
        playerNode = SKNode()
        let torso = SKShapeNode(rectOf: CGSize(width: 24, height: 32), cornerRadius: 5)
        torso.fillColor = SKColor(red: 0.22, green: 0.65, blue: 1.0, alpha: 1)
        torso.strokeColor = .white
        torso.lineWidth = 2
        playerNode.addChild(torso)
        let cap = SKShapeNode(rectOf: CGSize(width: 26, height: 10), cornerRadius: 3)
        cap.fillColor = SKColor(red: 1.0, green: 0.35, blue: 0.21, alpha: 1)
        cap.strokeColor = .clear
        cap.position = CGPoint(x: 0, y: 15)
        playerNode.addChild(cap)

        hammerVisual = SKShapeNode(rectOf: CGSize(width: 28, height: 14), cornerRadius: 3)
        hammerVisual.fillColor = SKColor(red: 1.0, green: 0.85, blue: 0.2, alpha: 1)
        hammerVisual.strokeColor = .white
        hammerVisual.position = CGPoint(x: 20, y: 6)
        hammerVisual.isHidden = true
        playerNode.addChild(hammerVisual)

        px = 110
        py = platforms[0].yAt(x: 110) + 24
        vx = 0; vy = 0; onGround = true; onLadder = false
        playerNode.position = CGPoint(x: px, y: py)
        worldLayer.addChild(playerNode)
    }

    private func spawnBarrel() {
        let stage = hud?.stage ?? 1
        let node = SKNode()
        let wheel = SKShapeNode(circleOfRadius: 15)
        wheel.fillColor = SKColor(red: 0.72, green: 0.38, blue: 0.16, alpha: 1)
        wheel.strokeColor = SKColor(red: 1.0, green: 0.68, blue: 0.22, alpha: 1)
        wheel.lineWidth = 3
        node.addChild(wheel)
        let stripe = SKShapeNode(rectOf: CGSize(width: 22, height: 4))
        stripe.fillColor = SKColor(red: 1.0, green: 0.85, blue: 0.4, alpha: 1)
        stripe.strokeColor = .clear
        node.addChild(stripe)
        node.position = CGPoint(x: bossNode.position.x + 36, y: platforms[3].yAt(x: bossNode.position.x + 36) + 20)
        worldLayer.addChild(node)

        let speed: CGFloat = 175 + CGFloat(stage - 1) * 35
        barrels.append(Barrel(node: node, vx: speed, tier: 3))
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
                let nextStage = hud.stage + 1
                if nextStage > 3 {
                    DispatchQueue.main.async {
                        hud.updateHighScoreIfNeeded()
                        hud.statusBanner = ""
                        hud.mode = .victory
                    }
                    SoundEngine.shared.play(.victory)
                } else {
                    DispatchQueue.main.async {
                        hud.stage = nextStage
                        hud.statusBanner = "STAGE \(nextStage) — FASTER DRUMS!"
                    }
                    buildLevel(stage: nextStage)
                }
            }
            return
        }

        if invulnTimer > 0 {
            invulnTimer -= dt
            playerNode.alpha = Int(invulnTimer * 16) % 2 == 0 ? 0.45 : 1.0
        } else {
            playerNode.alpha = 1.0
        }

        if hammerTimer > 0 {
            hammerTimer -= dt
            hammerVisual.isHidden = false
            hammerVisual.position = CGPoint(x: facing * 22, y: sin(currentTime * 24) * 10 + 4)
        } else {
            hammerVisual.isHidden = true
        }

        // Ladder detection
        let nearLadder = ladders.first { abs($0.x - px) < 22 && py >= $0.yBottom - 10 && py <= $0.yTop + 26 }
        if let lad = nearLadder, (input.up || input.down) {
            onLadder = true
            px += (lad.x - px) * 0.35
            vy = 0
        }
        if onLadder {
            if let lad = nearLadder {
                if input.up { py += 165 * CGFloat(dt); climbSoundCD -= dt }
                if input.down { py -= 165 * CGFloat(dt); climbSoundCD -= dt }
                if climbSoundCD <= 0 && (input.up || input.down) {
                    SoundEngine.shared.play(.climb)
                    climbSoundCD = 0.16
                }
                if py > lad.yTop + 18 || py < lad.yBottom + 10 {
                    onLadder = false
                }
                if input.left || input.right {
                    onLadder = false
                }
            } else {
                onLadder = false
            }
        }

        if !onLadder {
            let moveSpeed: CGFloat = 235
            if input.left { vx = -moveSpeed; facing = -1 }
            else if input.right { vx = moveSpeed; facing = 1 }
            else { vx *= 0.72 }

            if input.jump && onGround {
                vy = 435
                onGround = false
                SoundEngine.shared.play(.jump)
            }

            vy -= 1150 * CGFloat(dt)
            px += vx * CGFloat(dt)
            py += vy * CGFloat(dt)
            px = max(54, min(size.width - 54, px))

            onGround = false
            for p in platforms {
                if px >= p.xMin - 8 && px <= p.xMax + 8 {
                    let surf = p.yAt(x: px) + 22
                    if vy <= 0 && py <= surf && py >= surf - 22 {
                        py = surf
                        vy = 0
                        onGround = true
                        break
                    }
                }
            }
            if py < 40 {
                py = platforms[0].yAt(x: px) + 22
                vy = 0; onGround = true
            }
        }
        playerNode.position = CGPoint(x: px, y: py)

        // Pickups
        for i in stride(from: pickups.count - 1, through: 0, by: -1) {
            let item = pickups[i]
            if hypot(item.position.x - px, item.position.y - py) < 28 {
                hammerTimer = 7.5
                SoundEngine.shared.play(.powerup)
                addScore(250, at: item.position)
                DispatchQueue.main.async { hud.statusBanner = "POWER HAMMER ACTIVE!" }
                item.removeFromParent()
                pickups.remove(at: i)
            }
        }

        // Spawn barrels
        barrelSpawnTimer -= dt
        if barrelSpawnTimer <= 0 {
            spawnBarrel()
            let stage = hud.stage
            barrelSpawnTimer = max(1.15, 2.35 - Double(stage - 1) * 0.4)
        }

        // Update barrels
        for i in stride(from: barrels.count - 1, through: 0, by: -1) {
            let b = barrels[i]
            b.node.zRotation -= b.vx * CGFloat(dt) * 0.05
            b.vy -= 980 * CGFloat(dt)
            var bx = b.node.position.x + b.vx * CGFloat(dt)
            var by = b.node.position.y + b.vy * CGFloat(dt)

            // Platform riding
            for (idx, p) in platforms.enumerated() where idx < 4 {
                if bx >= p.xMin && bx <= p.xMax {
                    let surf = p.yAt(x: bx) + 20
                    if b.vy <= 0 && by <= surf && by >= surf - 20 {
                        by = surf
                        b.vy = 0
                        if b.tier != idx {
                            b.tier = idx
                            b.vx = (idx % 2 == 1 ? 1 : -1) * abs(b.vx)
                        }
                        break
                    }
                }
            }
            b.node.position = CGPoint(x: bx, y: by)

            // Jump-over bonus
            if !b.scoredJump && !onGround && abs(bx - px) < 16 && py > by + 18 && py < by + 76 {
                b.scoredJump = true
                addScore(100, at: CGPoint(x: px, y: py + 24))
                SoundEngine.shared.play(.pickup)
            }

            // Collision with player
            let dist = hypot(bx - px, by - py)
            if dist < (hammerTimer > 0 ? 40 : 24) {
                if hammerTimer > 0 {
                    spawnExplosion(at: b.node.position, color: .orange)
                    addScore(300, at: b.node.position)
                    SoundEngine.shared.play(.explosion)
                    b.node.removeFromParent()
                    barrels.remove(at: i)
                    continue
                } else if invulnTimer <= 0 {
                    damagePlayer()
                    b.node.removeFromParent()
                    barrels.remove(at: i)
                    continue
                }
            }

            if by < -30 || bx < -40 || bx > size.width + 40 {
                b.node.removeFromParent()
                barrels.remove(at: i)
            }
        }

        // Check goal reached
        if hypot(goalNode.position.x - px, goalNode.position.y - py) < 38 {
            addScore(1000 * hud.stage, at: goalNode.position)
            SoundEngine.shared.play(.victory)
            spawnExplosion(at: goalNode.position, color: .yellow)
            stageClearTimer = 1.6
            DispatchQueue.main.async { hud.statusBanner = "STAGE \(hud.stage) CLEARED! +BONUS!" }
        }
    }

    private func damagePlayer() {
        guard let hud else { return }
        SoundEngine.shared.play(.hit)
        spawnExplosion(at: playerNode.position, color: .red)
        invulnTimer = 1.8
        DispatchQueue.main.async {
            hud.lives -= 1
            if hud.lives <= 0 {
                hud.updateHighScoreIfNeeded()
                hud.statusBanner = ""
                hud.mode = .gameOver
            } else {
                hud.statusBanner = "WATCH OUT! \(hud.lives) LIVES LEFT"
            }
        }
        px = 110
        py = platforms[0].yAt(x: 110) + 24
        vx = 0; vy = 0; onLadder = false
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
        lbl.run(.sequence([.group([.moveBy(x: 0, y: 28, duration: 0.55), .fadeOut(withDuration: 0.55)]), .removeFromParent()]))
    }

    private func spawnExplosion(at pos: CGPoint, color: SKColor) {
        for _ in 0..<10 {
            let p = SKShapeNode(rectOf: CGSize(width: 6, height: 6))
            p.fillColor = color
            p.strokeColor = .clear
            p.position = pos
            worldLayer.addChild(p)
            let dx = CGFloat.random(in: -55...55)
            let dy = CGFloat.random(in: -40...65)
            p.run(.sequence([.group([.moveBy(x: dx, y: dy, duration: 0.35), .fadeOut(withDuration: 0.35)]), .removeFromParent()]))
        }
    }
}
