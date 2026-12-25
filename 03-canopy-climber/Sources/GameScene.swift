import SpriteKit
import SwiftUI

final class GameScene: SKScene {
    weak var hud: GameHUDState?
    weak var input: ArcadeInput?

    private struct Ledge {
        let rect: CGRect
    }

    private struct Vine {
        let x: CGFloat
        let yMin: CGFloat
        let yMax: CGFloat
    }

    private final class Beetle {
        let node: SKShapeNode
        var vx: CGFloat
        let xMin: CGFloat
        let xMax: CGFloat
        init(node: SKShapeNode, vx: CGFloat, xMin: CGFloat, xMax: CGFloat) {
            self.node = node; self.vx = vx; self.xMin = xMin; self.xMax = xMax
        }
    }

    private var worldLayer = SKNode()
    private var ledges: [Ledge] = []
    private var vines: [Vine] = []
    private var beetles: [Beetle] = []
    private var coconuts: [SKNode] = []
    private var fallingHazards: [SKNode] = []
    private var shrineNode = SKNode()
    private var playerNode = SKNode()

    private var px: CGFloat = 110
    private var py: CGFloat = 100
    private var vx: CGFloat = 0
    private var vy: CGFloat = 0
    private var facing: CGFloat = 1
    private var onGround = false
    private var onVine = false
    private var dashCD: TimeInterval = 0
    private var hazardCD: TimeInterval = 1.6
    private var invulnTimer: TimeInterval = 0
    private var stageClearTimer: TimeInterval = 0
    private var lastUpdate: TimeInterval = 0

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.05, green: 0.16, blue: 0.13, alpha: 1)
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
            self.hud?.statusBanner = "TEMPLE 1 — CLIMB THE VINES TO THE SUN SHRINE!"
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
        ledges.removeAll()
        vines.removeAll()
        beetles.removeAll()
        coconuts.removeAll()
        fallingHazards.removeAll()
        stageClearTimer = 0
        invulnTimer = 0.8

        // Jungle tree trunks backdrop
        for x in stride(from: CGFloat(70), to: size.width, by: 190) {
            let trunk = SKShapeNode(rectOf: CGSize(width: 34, height: size.height))
            trunk.fillColor = SKColor(red: 0.12, green: 0.24, blue: 0.18, alpha: 0.6)
            trunk.strokeColor = .clear
            trunk.position = CGPoint(x: x, y: size.height / 2)
            worldLayer.addChild(trunk)
        }

        ledges = [
            Ledge(rect: CGRect(x: 40, y: 56, width: 880, height: 18)),
            Ledge(rect: CGRect(x: 60, y: 175, width: 320, height: 16)),
            Ledge(rect: CGRect(x: 520, y: 195, width: 360, height: 16)),
            Ledge(rect: CGRect(x: 240, y: 315, width: 460, height: 16)),
            Ledge(rect: CGRect(x: 80, y: 425, width: 260, height: 16)),
            Ledge(rect: CGRect(x: 560, y: 445, width: 320, height: 16)),
            Ledge(rect: CGRect(x: 360, y: 515, width: 240, height: 16)),
        ]

        for l in ledges {
            let node = SKShapeNode(rect: l.rect, cornerRadius: 5)
            node.fillColor = SKColor(red: 0.49, green: 0.31, blue: 0.14, alpha: 1)
            node.strokeColor = SKColor(red: 0.65, green: 0.91, blue: 0.19, alpha: 0.85)
            node.lineWidth = 2
            worldLayer.addChild(node)
        }

        vines = [
            Vine(x: 190, yMin: 74, yMax: 455),
            Vine(x: 440, yMin: 74, yMax: 525),
            Vine(x: 680, yMin: 74, yMax: 475),
            Vine(x: 820, yMin: 195, yMax: 470),
        ]

        for v in vines {
            let h = v.yMax - v.yMin
            let rope = SKShapeNode(rectOf: CGSize(width: 8, height: h), cornerRadius: 4)
            rope.fillColor = SKColor(red: 0.32, green: 0.72, blue: 0.53, alpha: 1)
            rope.strokeColor = SKColor(red: 0.58, green: 0.88, blue: 0.65, alpha: 1)
            rope.lineWidth = 1.5
            rope.position = CGPoint(x: v.x, y: v.yMin + h / 2)
            worldLayer.addChild(rope)
        }

        // Beetles patrolling ledges
        let bSpeed: CGFloat = 95 + CGFloat(stage - 1) * 35
        let patrolIndices = [1, 2, 3, 5]
        for idx in patrolIndices {
            let r = ledges[idx].rect
            let b = SKShapeNode(ellipseOf: CGSize(width: 26, height: 18))
            b.fillColor = SKColor(red: 0.90, green: 0.22, blue: 0.36, alpha: 1)
            b.strokeColor = .yellow
            b.lineWidth = 2
            b.position = CGPoint(x: r.midX, y: r.maxY + 10)
            worldLayer.addChild(b)
            beetles.append(Beetle(node: b, vx: idx % 2 == 0 ? bSpeed : -bSpeed, xMin: r.minX + 16, xMax: r.maxX - 16))
        }

        // Golden Coconuts
        let cocoSpots = [
            CGPoint(x: 190, y: 245), CGPoint(x: 440, y: 255), CGPoint(x: 680, y: 310),
            CGPoint(x: 160, y: 460), CGPoint(x: 740, y: 480), CGPoint(x: 480, y: 355),
        ]
        for pos in cocoSpots {
            let c = SKShapeNode(circleOfRadius: 10)
            c.fillColor = SKColor(red: 1.0, green: 0.84, blue: 0.04, alpha: 1)
            c.strokeColor = .white
            c.lineWidth = 2
            c.position = pos
            worldLayer.addChild(c)
            coconuts.append(c)
        }

        // Sun Idol Shrine at top
        shrineNode = SKNode()
        let idol = SKShapeNode(rectOf: CGSize(width: 38, height: 42), cornerRadius: 8)
        idol.fillColor = SKColor(red: 1.0, green: 0.78, blue: 0.12, alpha: 1)
        idol.strokeColor = .white
        idol.lineWidth = 2.5
        shrineNode.addChild(idol)
        shrineNode.position = CGPoint(x: 480, y: 554)
        worldLayer.addChild(shrineNode)

        // Climber Character
        playerNode = SKNode()
        let body = SKShapeNode(circleOfRadius: 14)
        body.fillColor = SKColor(red: 0.65, green: 0.91, blue: 0.19, alpha: 1)
        body.strokeColor = .white
        body.lineWidth = 2
        playerNode.addChild(body)
        let bandana = SKShapeNode(rectOf: CGSize(width: 24, height: 6), cornerRadius: 2)
        bandana.fillColor = SKColor(red: 1.0, green: 0.35, blue: 0.25, alpha: 1)
        bandana.strokeColor = .clear
        bandana.position = CGPoint(x: 0, y: 6)
        playerNode.addChild(bandana)

        px = 110; py = 92; vx = 0; vy = 0; onGround = true; onVine = false
        playerNode.position = CGPoint(x: px, y: py)
        worldLayer.addChild(playerNode)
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
                        hud.statusBanner = "TEMPLE \(next) — WATCH FOR FALLING SPIKES!"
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

        dashCD -= dt

        // Vine grab
        let nearVine = vines.first { abs($0.x - px) < 22 && py >= $0.yMin && py <= $0.yMax }
        if let v = nearVine, (input.up || input.down) {
            onVine = true
            px += (v.x - px) * 0.35
            vy = 0
        }

        if onVine {
            if let v = nearVine {
                if input.up { py += 205 * CGFloat(dt) }
                if input.down { py -= 205 * CGFloat(dt) }
                if input.jump {
                    onVine = false
                    vy = 470
                    vx = (input.left ? -280 : (input.right ? 280 : facing * 220))
                    SoundEngine.shared.play(.jump)
                } else if input.left || input.right {
                    px += (input.right ? 1 : -1) * 180 * CGFloat(dt)
                    if abs(px - v.x) > 22 { onVine = false }
                }
                py = max(v.yMin, min(v.yMax, py))
            } else {
                onVine = false
            }
        } else {
            let speed: CGFloat = 250
            if input.left { vx = -speed; facing = -1 }
            else if input.right { vx = speed; facing = 1 }
            else { vx *= 0.78 }

            if input.fire && dashCD <= 0 {
                vx = facing * 520
                vy = max(vy, 180)
                dashCD = 0.7
                SoundEngine.shared.play(.shoot)
            }
            if input.jump && onGround {
                vy = 490
                onGround = false
                SoundEngine.shared.play(.jump)
            }
            vy -= 1180 * CGFloat(dt)
            px += vx * CGFloat(dt)
            py += vy * CGFloat(dt)
            px = max(36, min(size.width - 36, px))

            onGround = false
            for l in ledges {
                if px >= l.rect.minX - 6 && px <= l.rect.maxX + 6 {
                    let top = l.rect.maxY + 14
                    if vy <= 0 && py <= top && py >= top - 22 {
                        py = top; vy = 0; onGround = true; break
                    }
                }
            }
            if py < 60 { py = 88; vy = 0; onGround = true }
        }
        playerNode.position = CGPoint(x: px, y: py)

        // Coconuts
        for i in stride(from: coconuts.count - 1, through: 0, by: -1) {
            let c = coconuts[i]
            if hypot(c.position.x - px, c.position.y - py) < 26 {
                SoundEngine.shared.play(.pickup)
                addScore(150, at: c.position)
                c.removeFromParent()
                coconuts.remove(at: i)
            }
        }

        // Beetles
        for b in beetles {
            b.node.position.x += b.vx * CGFloat(dt)
            if b.node.position.x < b.xMin || b.node.position.x > b.xMax { b.vx = -b.vx }
            if invulnTimer <= 0 && hypot(b.node.position.x - px, b.node.position.y - py) < 24 {
                damagePlayer()
            }
        }

        // Falling spiky pods
        hazardCD -= dt
        if hazardCD <= 0 {
            let pod = SKShapeNode(circleOfRadius: 10)
            pod.fillColor = SKColor(red: 0.95, green: 0.32, blue: 0.22, alpha: 1)
            pod.strokeColor = .yellow
            pod.lineWidth = 2
            pod.position = CGPoint(x: CGFloat.random(in: 90...(size.width - 90)), y: size.height + 16)
            worldLayer.addChild(pod)
            fallingHazards.append(pod)
            hazardCD = max(0.7, 1.8 - Double(hud.stage - 1) * 0.35)
        }
        for i in stride(from: fallingHazards.count - 1, through: 0, by: -1) {
            let h = fallingHazards[i]
            h.position.y -= (210 + CGFloat(hud.stage) * 35) * CGFloat(dt)
            if invulnTimer <= 0 && hypot(h.position.x - px, h.position.y - py) < 22 {
                damagePlayer()
                h.removeFromParent()
                fallingHazards.remove(at: i)
            } else if h.position.y < -20 {
                h.removeFromParent()
                fallingHazards.remove(at: i)
            }
        }

        // Reach Sun Shrine
        if hypot(shrineNode.position.x - px, shrineNode.position.y - py) < 38 {
            addScore(1200 * hud.stage, at: shrineNode.position)
            SoundEngine.shared.play(.victory)
            stageClearTimer = 1.5
            DispatchQueue.main.async { hud.statusBanner = "SUN SHRINE CLAIMED!" }
        }
    }

    private func damagePlayer() {
        guard let hud else { return }
        SoundEngine.shared.play(.hit)
        invulnTimer = 1.5
        DispatchQueue.main.async {
            hud.lives -= 1
            if hud.lives <= 0 {
                hud.updateHighScoreIfNeeded()
                hud.statusBanner = ""
                hud.mode = .gameOver
            } else {
                hud.statusBanner = "STUNG! \(hud.lives) LIVES LEFT"
            }
        }
        px = 110; py = 92; vx = 0; vy = 0; onVine = false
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
