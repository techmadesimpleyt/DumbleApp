import SwiftUI

struct BustOverlayView: View {
    let player: Player
    let onDone: () -> Void

    @State private var phase: AnimPhase = .hidden
    @State private var cardRotation: Double = 0
    @State private var suitScale: [CGFloat] = [0, 0, 0, 0]
    @State private var titleScale: CGFloat = 0.3
    @State private var titleOpacity: Double = 0

    private enum AnimPhase { case hidden, fadeIn, explode, hold, fadeOut }

    private let suits = ["♠", "♥", "♦", "♣"]
    private let suitColors: [Color] = [.white, .dangerRed, .dangerRed, .white]

    var body: some View {
        ZStack {
            // Dark backdrop
            Color.black.opacity(phase == .hidden ? 0 : 0.85)
                .ignoresSafeArea()
                .animation(.easeIn(duration: 0.3), value: phase == .hidden)

            VStack(spacing: 24) {
                // Flying suits
                HStack(spacing: 16) {
                    ForEach(0..<4) { i in
                        Text(suits[i])
                            .font(.system(size: 42))
                            .foregroundColor(suitColors[i])
                            .scaleEffect(suitScale[i])
                            .rotationEffect(.degrees(cardRotation * (i % 2 == 0 ? 1 : -1)))
                    }
                }

                // BUST! headline
                Text("BUST!")
                    .font(.system(size: 72, weight: .black, design: .rounded))
                    .foregroundColor(.gold)
                    .shadow(color: .gold.opacity(0.6), radius: 20)
                    .shadow(color: .gold.opacity(0.3), radius: 40)
                    .scaleEffect(titleScale)
                    .opacity(titleOpacity)

                // Player name
                Text("\(player.name) is out!")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(.white.opacity(0.85))
                    .scaleEffect(titleScale)
                    .opacity(titleOpacity)

                // 🃏 card
                Text("🃏")
                    .font(.system(size: 56))
                    .rotationEffect(.degrees(cardRotation))
                    .opacity(titleOpacity)

                // Tap to continue
                Text("Tap to continue")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.4))
                    .opacity(phase == .hold ? 1 : 0)
                    .animation(.easeIn(duration: 0.4).delay(0.5), value: phase == .hold)
            }
        }
        .onTapGesture { dismiss() }
        .onAppear { runAnimation() }
    }

    private func runAnimation() {
        // Phase 1: fade in backdrop
        withAnimation(.easeIn(duration: 0.25)) { phase = .fadeIn }

        // Phase 2: suits explode in with spring
        for i in 0..<4 {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.5).delay(0.1 + Double(i) * 0.08)) {
                suitScale[i] = 1.0
            }
        }

        // Phase 2b: card rotation wobble
        withAnimation(.easeInOut(duration: 0.6).delay(0.15)) {
            cardRotation = 15
        }
        withAnimation(.easeInOut(duration: 0.4).delay(0.75)) {
            cardRotation = -8
        }
        withAnimation(.easeInOut(duration: 0.3).delay(1.15)) {
            cardRotation = 0
        }

        // Phase 3: title bounces in
        withAnimation(.spring(response: 0.5, dampingFraction: 0.55).delay(0.3)) {
            titleScale = 1.0
            titleOpacity = 1.0
            phase = .explode
        }

        // Phase 4: hold
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
            phase = .hold
        }

        // Auto-dismiss after 3s if not tapped
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.5) {
            if phase == .hold { dismiss() }
        }
    }

    private func dismiss() {
        withAnimation(.easeOut(duration: 0.35)) {
            phase = .fadeOut
            titleOpacity = 0
            titleScale = 0.6
            for i in 0..<4 { suitScale[i] = 0 }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            onDone()
        }
    }
}
