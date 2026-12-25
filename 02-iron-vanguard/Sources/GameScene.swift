import SpriteKit
import SwiftUI

final class GameScene: SKScene {
    weak var hud: GameHUDState?
    weak var input: ArcadeInput?

    private final class Bullet {
        let node: SKShapeNode
        var vx: CGFloat
        var vy: CGFloat
        let fromPlayer: Bool
        let isGrenade: Bool
        let damage: Int
        init(node: SKShapeNode, vx: CGFloat, vy: CGFloat, fromPlayer: Bool, isGrenade: Bool = false, damage: Int = 20) {
            self.node = node; self.vx = vx; self.vy = vy
            self.fromPlayer = fromPlayer; self.isGrenade = isGrenade; self.damage = damage
        }
    }

    private final class Enemy {
        let node: SKNode
        var hp: Int
        var fireCD: TimeInterval
        let isBoss: Bool
        var vx: CGFloat
        init(node: SKNode, hp: Int, isBoss: Bool = false, vx: CGFloat = -70) {
            self.node = node; self.hp = hp; self.fireCD = Double.random(in: 0.8...1.8)
            self.isBoss = isBoss; self.vx = vx
        }
    }

    private var worldLayer = SKNode()
    private var bgLayer = SKNode()
    private var playerNode = SKNode()
    private var bullets: [Bullet] = []
    private var enemies: [Enemy] = []
    private var crates: [SKNode] = []

    private var px: CGFloat = 140
    private var py: CGFloat = 116
    private var vy: CGFloat = 0
    private var facing: CGFloat = 1
    private var onGround = true
    private var groundY: CGFloat = 96

    private var fireCD: TimeInterval = 0
    private var grenadeCD: TimeInterval = 0
    private var spawnCD: TimeInterval = 0
    private var invulnTimer: TimeInterval = 0
    private var heavyWeaponTimer: TimeInterval = 0
    private var sectorProgress: CGFloat = 0
    private var bossSpawned = false
    private var stageClearTimer: TimeInterval = 0
    private var lastUpdate: TimeInterval = 0

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.12, green: 0.15, blue: 0.11, alpha: 1)
        if worldLayer.parent == nil {
            addChild(bgLayer)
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
            self.hud?.specialCount = 5
            self.hud?.statusBanner = "SECTOR 1 — PUSH TO THE IRON WALKER!"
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
        bgLayer.removeAllChildren()
        bullets.removeAll()
        enemies.removeAll()
        crates.removeAll()
        sectorProgress = 0
        bossSpawned = false
        stageClearTimer = 0
        heavyWeaponTimer = 0
        invulnTimer = 0.8
        spawnCD = 1.0

        // Sunset warzone sky bands & distant factory towers
        let sky = SKShapeNode(rectOf: CGSize(width: size.width, height: size.height - groundY))
        sky.fillColor = stage == 2
            ? SKColor(red: 0.16, green: 0.12, blue: 0.18, alpha: 1)
            : SKColor(red: 0.22, green: 0.16, blue: 0.12, alpha: 1)
        sky.strokeColor = .clear
        sky.position = CGPoint(x: size.width / 2, y: groundY + (size.height - groundY) / 2)
        bgLayer.addChild(sky)

        for i in 0..<10 {
            let h = CGFloat.random(in: 60...160)
            let bldg = SKShapeNode(rectOf: CGSize(width: 72, height: h))
            bldg.fillColor = SKColor(red: 0.10, green: 0.12, blue: 0.10, alpha: 0.8)
            bldg.strokeColor = .clear
            bldg.position = CGPoint(x: CGFloat(i) * 110 + 40, y: groundY + h / 2)
            bgLayer.addChild(bldg)
        }

        // Trench road ground
        let ground = SKShapeNode(rectOf: CGSize(width: size.width, height: groundY))
        ground.fillColor = SKColor(red: 0.25, green: 0.21, blue: 0.16, alpha: 1)
        ground.strokeColor = SKColor(red: 0.96, green: 0.64, blue: 0.38, alpha: 0.7)
        ground.lineWidth = 3
        ground.position = CGPoint(x: size.width / 2, y: groundY / 2)
        worldLayer.addChild(ground)

        // Player Trooper
        playerNode = SKNode()
        let body = SKShapeNode(rectOf: CGSize(width: 24, height: 34), cornerRadius: 4)
        body.fillColor = SKColor(red: 0.35, green: 0.51, blue: 0.34, alpha: 1)
        body.strokeColor = .white
        body.lineWidth = 2
        playerNode.addChild(body)
        let helmet = SKShapeNode(rectOf: CGSize(width: 26, height: 12), cornerRadius: 4)
        helmet.fillColor = SKColor(red: 0.64, green: 0.69, blue: 0.54, alpha: 1)
        helmet.strokeColor = .clear
        helmet.position = CGPoint(x: 0, y: 15)
        playerNode.addChild(helmet)
        let rifle = SKShapeNode(rectOf: CGSize(width: 24, height: 6), cornerRadius: 2)
        rifle.fillColor = SKColor(red: 0.42, green: 0.46, blue: 0.50, alpha: 1)
        rifle.strokeColor = .clear
        rifle.position = CGPoint(x: 16, y: 2)
        rifle.name = "rifle"
        playerNode.addChild(rifle)

        px = 140; py = groundY + 20; vy = 0; onGround = true
        playerNode.position = CGPoint(x: px, y: py)
        worldLayer.addChild(playerNode)
    }

    private func spawnTrooper() {
        let stage = hud?.stage ?? 1
        let node = SKNode()
        let body = SKShapeNode(rectOf: CGSize(width: 24, height: 32), cornerRadius: 4)
        body.fillColor = SKColor(red: 0.75, green: 0.25, blue: 0.22, alpha: 1)
        body.strokeColor = SKColor(red: 1.0, green: 0.75, blue: 0.4, alpha: 1)
        body.lineWidth = 1.5
        node.addChild(body)
        node.position = CGPoint(x: size.width + 24, y: groundY + 19)
        worldLayer.addChild(node)
        enemies.append(Enemy(node: node, hp: 30 + stage * 15, vx: -CGFloat.random(in: 75...135)))
    }

    private func spawnSupplyCrate() {
        let c = SKShapeNode(rectOf: CGSize(width: 26, height: 26), cornerRadius: 4)
        c.fillColor = SKColor(red: 0.96, green: 0.64, blue: 0.22, alpha: 1)
        c.strokeColor = .white
        c.lineWidth = 2
        let lbl = SKLabelNode(fontNamed: "Menlo-Bold")
        lbl.text = "H"
        lbl.fontSize = 14
        lbl.fontColor = .black
        lbl.verticalAlignmentMode = .center
        c.addChild(lbl)
        c.position = CGPoint(x: size.width - 60, y: groundY + 18)
        worldLayer.addChild(c)
        crates.append(c)
    }

    private func spawnBoss() {
        bossSpawned = true
        let stage = hud?.stage ?? 1
        let node = SKNode()
        let hull = SKShapeNode(rectOf: CGSize(width: 110, height: 96), cornerRadius: 10)
        hull.fillColor = SKColor(red: 0.34, green: 0.38, blue: 0.42, alpha: 1)
        hull.strokeColor = SKColor(red: 1.0, green: 0.38, blue: 0.25, alpha: 1)
        hull.lineWidth = 4
        node.addChild(hull)
        let core = SKShapeNode(circleOfRadius: 18)
        core.fillColor = SKColor(red: 1.0, green: 0.22, blue: 0.25, alpha: 1)
        core.strokeColor = .yellow
        core.lineWidth = 2
        node.addChild(core)
        node.position = CGPoint(x: size.width - 110, y: groundY + 60)
        worldLayer.addChild(node)
        enemies.append(Enemy(node: node, hp: 320 + stage * 140, isBoss: true, vx: 0))
        DispatchQueue.main.async { self.hud?.statusBanner = "WARNING: IRON WALKER APPROACHING!" }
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
                        hud.specialCount += 3
                        hud.statusBanner = "SECTOR \(next) — HEAVY RESISTANCE!"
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
        if heavyWeaponTimer > 0 { heavyWeaponTimer -= dt }

        // Movement
        let speed: CGFloat = 260
        if input.left { px -= speed * CGFloat(dt); facing = -1 }
        if input.right {
            px += speed * CGFloat(dt)
            facing = 1
            if !bossSpawned { sectorProgress += speed * CGFloat(dt) }
        }
        px = max(40, min(size.width - 180, px))
        playerNode.xScale = facing

        if input.jump && onGround {
            vy = 480
            onGround = false
            SoundEngine.shared.play(.jump)
        }
        vy -= 1250 * CGFloat(dt)
        py += vy * CGFloat(dt)
        if py <= groundY + 20 {
            py = groundY + 20; vy = 0; onGround = true
        }
        playerNode.position = CGPoint(x: px, y: py)

        // Shooting
        fireCD -= dt
        if input.fire && fireCD <= 0 {
            let aimUp = input.up
            let bvx: CGFloat = aimUp ? facing * 120 : facing * 640
            let bvy: CGFloat = aimUp ? 620 : (heavyWeaponTimer > 0 ? CGFloat.random(in: -45...45) : 0)
            let bNode = SKShapeNode(rectOf: CGSize(width: heavyWeaponTimer > 0 ? 14 : 10, height: 5), cornerRadius: 2)
            bNode.fillColor = heavyWeaponTimer > 0 ? .cyan : .yellow
            bNode.strokeColor = .clear
            bNode.position = CGPoint(x: px + facing * 22, y: py + (aimUp ? 16 : 2))
            worldLayer.addChild(bNode)
            bullets.append(Bullet(node: bNode, vx: bvx, vy: bvy, fromPlayer: true, damage: heavyWeaponTimer > 0 ? 28 : 20))
            SoundEngine.shared.play(.shoot)
            fireCD = heavyWeaponTimer > 0 ? 0.08 : 0.17
        }

        // Grenade arc
        grenadeCD -= dt
        if input.special && grenadeCD <= 0 && hud.specialCount > 0 {
            DispatchQueue.main.async { hud.specialCount -= 1 }
            let gNode = SKShapeNode(circleOfRadius: 7)
            gNode.fillColor = .orange
            gNode.strokeColor = .white
            gNode.position = CGPoint(x: px + facing * 16, y: py + 12)
            worldLayer.addChild(gNode)
            bullets.append(Bullet(node: gNode, vx: facing * 340, vy: 360, fromPlayer: true, isGrenade: true, damage: 95))
            SoundEngine.shared.play(.cannon)
            grenadeCD = 0.45
        }

        // Spawn waves & boss
        if !bossSpawned {
            spawnCD -= dt
            if spawnCD <= 0 {
                spawnTrooper()
                if Int.random(in: 0...4) == 0 { spawnSupplyCrate() }
                spawnCD = max(0.75, 1.65 - Double(hud.stage - 1) * 0.25)
            }
            if sectorProgress > 1400 {
                spawnBoss()
            }
        }

        // Pickups
        for i in stride(from: crates.count - 1, through: 0, by: -1) {
            let c = crates[i]
            c.position.x -= 50 * CGFloat(dt)
            if hypot(c.position.x - px, c.position.y - py) < 32 {
                heavyWeaponTimer = 10.0
                SoundEngine.shared.play(.powerup)
                addScore(200, at: c.position)
                DispatchQueue.main.async {
                    hud.statusBanner = "HEAVY MACHINE GUN!"
                    hud.health = min(100, hud.health + 20)
                }
                c.removeFromParent()
                crates.remove(at: i)
            } else if c.position.x < -30 {
                c.removeFromParent()
                crates.remove(at: i)
            }
        }

        // Update enemies
        for e in enemies {
            if e.isBoss {
                e.node.position.y = groundY + 66 + sin(CGFloat(currentTime) * 2.2) * 18
                e.fireCD -= dt
                if e.fireCD <= 0 {
                    for dy in [-60.0, 0.0, 75.0] {
                        let orb = SKShapeNode(circleOfRadius: 7)
                        orb.fillColor = .red
                        orb.strokeColor = .yellow
                        orb.position = CGPoint(x: e.node.position.x - 50, y: e.node.position.y)
                        worldLayer.addChild(orb)
                        bullets.append(Bullet(node: orb, vx: -320, vy: CGFloat(dy), fromPlayer: false, damage: 20))
                    }
                    SoundEngine.shared.play(.cannon)
                    e.fireCD = max(0.85, 1.45 - Double(hud.stage - 1) * 0.2)
                }
            } else {
                e.node.position.x += e.vx * CGFloat(dt)
                e.fireCD -= dt
                if e.fireCD <= 0 && e.node.position.x < size.width - 20 {
                    let orb = SKShapeNode(circleOfRadius: 5)
                    orb.fillColor = .orange
                    orb.strokeColor = .clear
                    orb.position = CGPoint(x: e.node.position.x - 14, y: e.node.position.y + 4)
                    worldLayer.addChild(orb)
                    bullets.append(Bullet(node: orb, vx: -290, vy: 0, fromPlayer: false, damage: 15))
                    e.fireCD = Double.random(in: 1.2...2.2)
                }
            }
        }

        // Update bullets
        for i in stride(from: bullets.count - 1, through: 0, by: -1) {
            let b = bullets[i]
            if b.isGrenade { b.vy -= 920 * CGFloat(dt) }
            b.node.position.x += b.vx * CGFloat(dt)
            b.node.position.y += b.vy * CGFloat(dt)

            var remove = false
            if b.fromPlayer {
                for j in stride(from: enemies.count - 1, through: 0, by: -1) {
                    let e = enemies[j]
                    let hitR: CGFloat = e.isBoss ? 58 : 22
                    if hypot(b.node.position.x - e.node.position.x, b.node.position.y - e.node.position.y) < hitR {
                        e.hp -= b.damage
                        spawnExplosion(at: b.node.position, color: b.isGrenade ? .orange : .yellow)
                        remove = true
                        if e.hp <= 0 {
                            SoundEngine.shared.play(.explosion)
                            spawnExplosion(at: e.node.position, color: .orange)
                            addScore(e.isBoss ? 2500 : 150, at: e.node.position)
                            let wasBoss = e.isBoss
                            e.node.removeFromParent()
                            enemies.remove(at: j)
                            if wasBoss {
                                stageClearTimer = 1.6
                                SoundEngine.shared.play(.victory)
                                DispatchQueue.main.async { hud.statusBanner = "IRON WALKER DESTROYED!" }
                            }
                        }
                        break
                    }
                }
            } else if invulnTimer <= 0 && hypot(b.node.position.x - px, b.node.position.y - py) < 22 {
                remove = true
                damagePlayer(amount: b.damage)
            }

            if b.isGrenade && b.node.position.y <= groundY + 6 {
                spawnExplosion(at: b.node.position, color: .orange)
                SoundEngine.shared.play(.explosion)
                remove = true
            }
            if remove || b.node.position.x < -40 || b.node.position.x > size.width + 40 || b.node.position.y > size.height + 40 {
                b.node.removeFromParent()
                bullets.remove(at: i)
            }
        }

        // Prune offscreen troopers
        for j in stride(from: enemies.count - 1, through: 0, by: -1) {
            if !enemies[j].isBoss && enemies[j].node.position.x < -40 {
                enemies[j].node.removeFromParent()
                enemies.remove(at: j)
            }
        }
    }

    private func damagePlayer(amount: Int) {
        guard let hud else { return }
        SoundEngine.shared.play(.hit)
        invulnTimer = 0.9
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
                    hud.statusBanner = "REDEPLOYED! \(hud.lives) LIVES LEFT"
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

    private func spawnExplosion(at pos: CGPoint, color: SKColor) {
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
