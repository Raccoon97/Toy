import SwiftUI

// MARK: - Game View

struct GameView: View {
    @StateObject private var game = TetrisGame()
    @State private var showPauseOverlay = false

    // Swipe tracking
    @State private var dragStart: CGPoint = .zero
    private let swipeThreshold: CGFloat = 20

    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [
                    Color(red: 0.05, green: 0.05, blue: 0.15),
                    Color(red: 0.08, green: 0.02, blue: 0.18)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            // Subtle ambient glow
            RadialGradient(
                colors: [Color.purple.opacity(0.15), .clear],
                center: .topLeading,
                startRadius: 0,
                endRadius: 400
            )
            .ignoresSafeArea()

            GeometryReader { geo in
                let safeArea = geo.safeAreaInsets
                let availH = geo.size.height - safeArea.top - safeArea.bottom - 80  // room for controls
                let availW = geo.size.width
                // Board aspect ratio = 10:20 = 1:2
                let boardW = min(availW * 0.62, availH * 0.5)
                let boardH = boardW * 2
                let hudW   = availW - boardW - 24

                HStack(alignment: .top, spacing: 8) {
                    // Board
                    BoardView(game: game)
                        .frame(width: boardW, height: boardH)
                        .gesture(
                            DragGesture(minimumDistance: swipeThreshold)
                                .onChanged { val in
                                    handleSwipe(val.translation, val.startLocation)
                                }
                        )
                        .onTapGesture { game.rotate() }

                    // HUD
                    HUDView(game: game, onPause: { game.togglePause() })
                        .frame(width: hudW)
                }
                .padding(.horizontal, 12)
                .frame(width: availW)
                .position(x: geo.size.width / 2, y: geo.size.height / 2 - 30)
            }

            // D-pad controls (bottom)
            VStack {
                Spacer()
                ControlPad(
                    onLeft:     { game.moveLeft() },
                    onRight:    { game.moveRight() },
                    onRotate:   { game.rotate() },
                    onSoftDrop: { game.softDrop() },
                    onHardDrop: { game.hardDrop() }
                )
                .padding(.bottom, 8)
            }

            // Pause overlay
            if game.state == .paused {
                PauseOverlay(onResume: { game.togglePause() }, onRestart: { game.restart() })
            }

            // Game over overlay
            if game.state == .gameOver {
                GameOverOverlay(score: game.score, onRestart: { game.restart() })
            }
        }
        .statusBar(hidden: false)
    }

    // MARK: Swipe gesture handler (for board drag)
    @State private var lastDragCol: CGFloat = 0

    private func handleSwipe(_ translation: CGSize, _ start: CGPoint) {
        let dx = translation.width
        let dy = translation.height

        if abs(dy) > abs(dx) {
            if dy > 40 { game.softDrop() }
        } else {
            let step = swipeThreshold * 0.8
            let moved = Int(dx / step) - Int(lastDragCol / step)
            if moved != 0 {
                lastDragCol = dx
                if moved > 0 { for _ in 0..<moved { game.moveRight() } }
                else         { for _ in 0..<(-moved) { game.moveLeft() } }
            }
        }
    }
}

// MARK: - Control Pad

struct ControlPad: View {
    let onLeft: () -> Void
    let onRight: () -> Void
    let onRotate: () -> Void
    let onSoftDrop: () -> Void
    let onHardDrop: () -> Void

    var body: some View {
        HStack(spacing: 20) {
            // Left / Right / Down
            VStack(spacing: 12) {
                HStack(spacing: 12) {
                    ControlButton(icon: "chevron.left",  action: onLeft)
                    ControlButton(icon: "chevron.down",  action: onSoftDrop)
                    ControlButton(icon: "chevron.right", action: onRight)
                }
            }

            // Rotate + Hard Drop
            VStack(spacing: 12) {
                ControlButton(icon: "arrow.2.squarepath", action: onRotate, accent: .purple)
                ControlButton(icon: "arrow.down.to.line", action: onHardDrop, accent: .cyan)
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(.white.opacity(0.12), lineWidth: 1))
        .padding(.horizontal, 16)
    }
}

struct ControlButton: View {
    let icon: String
    let action: () -> Void
    var accent: Color = .white

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(accent)
                .frame(width: 52, height: 52)
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(accent.opacity(0.3), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Pause Overlay

struct PauseOverlay: View {
    let onResume: () -> Void
    let onRestart: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.6).ignoresSafeArea()
                .background(.ultraThinMaterial).ignoresSafeArea()

            VStack(spacing: 24) {
                Image(systemName: "pause.circle.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(.white.opacity(0.9))

                Text("PAUSED")
                    .font(.system(size: 32, weight: .black, design: .rounded))
                    .foregroundStyle(.white)

                VStack(spacing: 12) {
                    OverlayButton(title: "Resume", icon: "play.fill", color: .cyan, action: onResume)
                    OverlayButton(title: "Restart", icon: "arrow.clockwise", color: .orange, action: onRestart)
                }
            }
            .padding(32)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24))
            .overlay(RoundedRectangle(cornerRadius: 24).strokeBorder(.white.opacity(0.2), lineWidth: 1))
            .padding(40)
        }
    }
}

// MARK: - Game Over Overlay

struct GameOverOverlay: View {
    let score: Int
    let onRestart: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.7).ignoresSafeArea()

            VStack(spacing: 24) {
                Text("GAME OVER")
                    .font(.system(size: 32, weight: .black, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(colors: [.red, .orange], startPoint: .leading, endPoint: .trailing)
                    )

                VStack(spacing: 4) {
                    Text("Score")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.6))
                    Text("\(score)")
                        .font(.system(size: 44, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                }

                OverlayButton(title: "Play Again", icon: "arrow.clockwise", color: .cyan, action: onRestart)
            }
            .padding(32)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24))
            .overlay(RoundedRectangle(cornerRadius: 24).strokeBorder(.white.opacity(0.2), lineWidth: 1))
            .padding(40)
        }
    }
}

// MARK: - Shared overlay button

struct OverlayButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .font(.system(size: 17, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(color.opacity(0.25), in: RoundedRectangle(cornerRadius: 14))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .strokeBorder(color.opacity(0.6), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
        .frame(width: 220)
    }
}
