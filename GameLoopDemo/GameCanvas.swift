import SwiftUI

struct GameCanvas: View {
    @ObservedObject var state: GameState
    var body: some View {
        Canvas { context, size in
            // background
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color.black))
            
            // player
            let rect = CGRect(
                x: state.player.x - state.player.width/2,
                y: state.player.y - state.player.height/2,
                width: state.player.width,
                height: state.player.height
            )
            context.fill(Path(roundedRect: rect, cornerRadius: 6), with: .color(.blue))
            
            // bullets
            for b in state.bullets {
                context.fill(Path(ellipseIn: CGRect(x: b.x - b.radius, y: b.y - b.radius, width: b.radius * 2, height: b.radius * 2)),
                             with: .color(.yellow))
            }
            
            // enemies
            for e in state.enemies {
                let rect = CGRect(x: e.x - e.size/2, y: e.y - e.size/2, width: e.size, height: e.size)
                context.fill(Path(roundedRect: rect, cornerRadius: 4), with: .color(.red))
            }
            
            // particles
            for p in state.particles {
                let rect = CGRect(x: p.x, y: p.y, width: p.size, height: p.size)
                context.fill(Path(rect), with: .color(.orange))
            }
        }
    }
}
