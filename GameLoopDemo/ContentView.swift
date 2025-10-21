import SwiftUI

struct ContentView: View {
    @StateObject private var state = GameState()
    @State private var gameTimer: Timer?
    @State private var shootTimer: Timer?

    var body: some View {
        VStack {
            Text("Score: \(state.score)  Level: \(state.level)")
                .font(.headline)
                .padding(.top)

            GameCanvas(state: state)
                .frame(width: state.width, height: state.height)
                .background(Color.black)
                .gesture(DragGesture()
                    .onChanged { g in state.player.x = g.location.x }
                )

            HStack {
                holdableButton(title: "◀️ Left", interval: 0.1) {
                    withAnimation(.linear(duration: 0.1)) {
                        state.player.x -= 10
                    }
                }
                holdableButton(title: "🔫 Shoot", interval: 0.12) {
                    state.shoot()
                }
                holdableButton(title: "▶️ Right", interval: 0.1) {
                    withAnimation(.linear(duration: 0.1)) {
                        state.player.x += 10
                    }
                }
            }
            .padding()
        }
        .onAppear {
            state.start()
            gameTimer = Timer.scheduledTimer(withTimeInterval: 1/60, repeats: true) { _ in
                state.update()
            }
        }
        .onDisappear {
            gameTimer?.invalidate()
            shootTimer?.invalidate()
        }
    }

    // MARK: - Holdable + Tap Button
    private func holdableButton(title: String, interval: TimeInterval, action: @escaping () -> Void) -> some View {
        Button(title) {
            action() // tap once
        }
        .simultaneousGesture(
            LongPressGesture(minimumDuration: 0.1)
                .onEnded { _ in
                    startHoldAction(interval: interval, action: action)
                }
        )
        .highPriorityGesture(
            DragGesture(minimumDistance: 0)
                .onEnded { _ in stopHoldAction() }
        )
        .onDisappear {
            stopHoldAction()
        }
        .padding(.horizontal, 8)
        .font(.title2)
        .buttonStyle(.borderedProminent)
    }

    private func startHoldAction(interval: TimeInterval, action: @escaping () -> Void) {
        stopHoldAction() // avoid duplicate timers
        shootTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { _ in
            action()
        }
    }

    private func stopHoldAction() {
        shootTimer?.invalidate()
        shootTimer = nil
    }
}
