import SwiftUI

struct Player {
    var x: CGFloat
    var y: CGFloat
    var width: CGFloat = 48
    var height: CGFloat = 24
    var cooldown: TimeInterval = 0
}

struct Bullet: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var radius: CGFloat = 6
}

struct Enemy: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var size: CGFloat
    var hp: Int
    var speed: CGFloat
}

struct Particle: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var vx: CGFloat
    var vy: CGFloat
    var life: TimeInterval
    var size: CGFloat
}
