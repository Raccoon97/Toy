import SwiftUI

// MARK: - Root Content View

struct ContentView: View {
    @State private var started = false

    var body: some View {
        if started {
            GameView()
                .transition(.opacity.combined(with: .scale(scale: 0.95)))
        } else {
            MenuView(onStart: {
                withAnimation(.spring(duration: 0.5)) { started = true }
            })
            .transition(.opacity.combined(with: .scale(scale: 1.05)))
        }
    }
}

// MARK: - Menu View

struct MenuView: View {
    let onStart: () -> Void
    @State private var appear = false

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [
                    Color(red: 0.05, green: 0.05, blue: 0.15),
                    Color(red: 0.08, green: 0.02, blue: 0.20)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            // Ambient blobs
            Circle()
                .fill(Color.purple.opacity(0.18))
                .frame(width: 300)
                .blur(radius: 60)
                .offset(x: -80, y: -160)

            Circle()
                .fill(Color.cyan.opacity(0.12))
                .frame(width: 250)
                .blur(radius: 50)
                .offset(x: 100, y: 200)

            VStack(spacing: 40) {
                Spacer()

                // Logo
                VStack(spacing: 12) {
                    Text("TETRIS")
                        .font(.system(size: 56, weight: .black, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.cyan, .purple, .pink],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .shadow(color: .cyan.opacity(0.4), radius: 20)

                    Text("iOS 26 Edition")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.5))
                        .tracking(3)
                }
                .scaleEffect(appear ? 1 : 0.8)
                .opacity(appear ? 1 : 0)

                // Mini tetromino decorations
                HStack(spacing: 8) {
                    ForEach(TetrominoType.allCases, id: \.rawValue) { t in
                        RoundedRectangle(cornerRadius: 4)
                            .fill(
                                LinearGradient(
                                    colors: [t.color, t.color.opacity(0.6)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 22, height: 22)
                            .shadow(color: t.color.opacity(0.5), radius: 6)
                    }
                }
                .opacity(appear ? 1 : 0)

                Spacer()

                // Controls info card
                VStack(alignment: .leading, spacing: 10) {
                    ControlHint(icon: "hand.tap.fill",          text: "탭 — 회전")
                    ControlHint(icon: "arrow.left.and.right",   text: "스와이프 좌우 — 이동")
                    ControlHint(icon: "arrow.down",             text: "스와이프 다운 — 소프트 드롭")
                    ControlHint(icon: "arrow.down.to.line",     text: "하드드롭 버튼 — 즉시 낙하")
                }
                .padding(20)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18))
                .overlay(RoundedRectangle(cornerRadius: 18).strokeBorder(.white.opacity(0.12), lineWidth: 1))
                .padding(.horizontal, 32)
                .opacity(appear ? 1 : 0)

                Spacer()

                // Start button
                Button(action: onStart) {
                    HStack(spacing: 10) {
                        Image(systemName: "play.fill")
                        Text("게임 시작")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(
                        LinearGradient(
                            colors: [.cyan.opacity(0.8), .purple.opacity(0.8)],
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        in: RoundedRectangle(cornerRadius: 18)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .strokeBorder(.white.opacity(0.3), lineWidth: 1)
                    )
                    .shadow(color: .cyan.opacity(0.3), radius: 16)
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 40)
                .scaleEffect(appear ? 1 : 0.9)
                .opacity(appear ? 1 : 0)

                Spacer().frame(height: 40)
            }
        }
        .onAppear {
            withAnimation(.spring(duration: 0.8).delay(0.1)) { appear = true }
        }
    }
}

// MARK: - Control Hint Row

struct ControlHint: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.cyan)
                .frame(width: 24)
            Text(text)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.8))
        }
    }
}
