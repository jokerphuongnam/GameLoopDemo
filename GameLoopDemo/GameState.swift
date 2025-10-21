import Foundation

final class GameState: ObservableObject {
    @Published var player = Player(x: 450, y: 540)
    @Published var bullets: [Bullet] = []
    @Published var enemies: [Enemy] = []
    @Published var particles: [Particle] = []
    @Published var score = 0
    @Published var level = 1
    @Published var running = false
    
    let width: CGFloat = 900
    let height: CGFloat = 600
    private var lastTime = Date()
    private var spawnTimer: TimeInterval = 0
    
    func start() {
        player = Player(x: width/2, y: height - 60)
        bullets.removeAll()
        enemies.removeAll()
        particles.removeAll()
        score = 0
        level = 1
        running = true
        lastTime = Date()
    }
    
    func update() {
        guard running else { return }
        let now = Date()
        let dt = now.timeIntervalSince(lastTime)
        lastTime = now
        
        // player cooldown
        player.cooldown -= dt
        
        // bullets
        bullets = bullets.compactMap { b in
            var b = b
            b.y -= 520 * dt
            return b.y < -20 ? nil : b
        }
        
        // enemies
        enemies = enemies.compactMap { e in
            var e = e
            e.y += e.speed * dt
            return e.y > height + 40 ? nil : e
        }
        
        // collisions
        for (ei, enemy) in enemies.enumerated().reversed() {
            for (bi, bullet) in bullets.enumerated().reversed() {
                if circleRectColl(circle: bullet, rect: enemy) {
                    bullets.remove(at: bi)
                    var e = enemy
                    e.hp -= 1
                    if e.hp <= 0 {
                        spawnExplosion(x: e.x, y: e.y)
                        score += Int(e.size / 6) + level * 2
                        enemies.remove(at: ei)
                    } else {
                        enemies[ei] = e
                    }
                    break
                }
            }
        }
        
        // spawn enemies
        spawnTimer += dt * 1000
        let spawnInterval = max(300, 1000 - Double(level) * 60)
        if spawnTimer > spawnInterval {
            spawnTimer = 0
            spawnEnemy()
        }
        
        // level up
        if score > level * 150 { level += 1 }
        
        // particles
        particles = particles.compactMap { p in
            var p = p
            p.vy += 600 * dt
            p.x += p.vx * dt
            p.y += p.vy * dt
            p.life -= dt * 1000
            return p.life <= 0 ? nil : p
        }
    }
    
    func shoot() {
        guard player.cooldown <= 0 else { return }
        bullets.append(Bullet(x: player.x, y: player.y - 18))
        player.cooldown = 0.22
    }
    
    private func spawnEnemy() {
        let size = CGFloat.random(in: 28...52)
        let x = CGFloat.random(in: 40...(width - 80))
        let speed = CGFloat.random(in: 40...60) + CGFloat(level * 10)
        let hp = Int((size - 20) / 10) + level - 1
        enemies.append(Enemy(x: x, y: -size, size: size, hp: hp, speed: speed))
    }
    
    private func spawnExplosion(x: CGFloat, y: CGFloat) {
        for _ in 0..<12 {
            particles.append(
                Particle(
                    x: x,
                    y: y,
                    vx: CGFloat.random(in: -130...130),
                    vy: CGFloat.random(in: -200 ... -60),
                    life: 0.5 + Double.random(in: 0...0.6),
                    size: CGFloat.random(in: 2...4)
                )
            )
        }
    }
    
    private func circleRectColl(circle: Bullet, rect: Enemy) -> Bool {
        let rx = rect.x - rect.size/2
        let ry = rect.y - rect.size/2
        let cx = max(rx, min(circle.x, rx + rect.size))
        let cy = max(ry, min(circle.y, ry + rect.size))
        let dx = circle.x - cx
        let dy = circle.y - cy
        return dx*dx + dy*dy <= circle.radius*circle.radius
    }
}
