import SwiftUI

// MARK: - HUD Panel

struct HUDView: View {
    @ObservedObject var game: TetrisGame
    let onPause: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            // Pause button
            Button(action: onPause) {
                Image(systemName: game.state == .paused ? "play.fill" : "pause.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(.ultraThinMaterial, in: Circle())
                    .overlay(Circle().strokeBorder(.white.opacity(0.2), lineWidth: 1))
            }

            GlassCard {
                VStack(spacing: 4) {
                    Label("SCORE", systemImage: "star.fill")
                        .font(.system(size: 10, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.6))
                    Text("\(game.score)")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .contentTransition(.numericText())
                        .animation(.spring(duration: 0.3), value: game.score)
                }
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity)
            }

            GlassCard {
                VStack(spacing: 4) {
                    Text("LEVEL")
                        .font(.system(size: 10, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.6))
                    Text("\(game.level)")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.cyan, .purple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .contentTransition(.numericText())
                        .animation(.spring(duration: 0.3), value: game.level)
                }
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity)
            }

            GlassCard {
                VStack(spacing: 4) {
                    Text("LINES")
                        .font(.system(size: 10, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.6))
                    Text("\(game.linesCleared)")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .contentTransition(.numericText())
                        .animation(.spring(duration: 0.3), value: game.linesCleared)
                }
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity)
            }

            GlassCard {
                VStack(spacing: 8) {
                    Text("NEXT")
                        .font(.system(size: 10, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.6))
                    MiniPieceView(piece: game.next, cellSize: 14)
                        .frame(height: 56)
                }
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity)
            }

            Spacer()
        }
        .padding(.horizontal, 8)
    }
}

// MARK: - Glass Card

struct GlassCard<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        content
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .strokeBorder(.white.opacity(0.15), lineWidth: 1)
            )
    }
}
