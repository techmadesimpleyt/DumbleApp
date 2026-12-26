import SwiftUI

struct WinnerView: View {
    @EnvironmentObject var store: AppStore
    @State private var trophyScale: CGFloat = 0.3
    @State private var nameOpacity: Double = 0
    @State private var showScores: Bool = false

    var game: Game { store.currentGame! }

    var body: some View {
        ZStack {
            FeltBackground()

            VStack(spacing: 28) {
                Spacer()

                // Trophy
                Text("🏆")
                    .font(.system(size: 90))
                    .scaleEffect(trophyScale)
                    .shadow(color: .gold.opacity(0.6), radius: 20)

                VStack(spacing: 8) {
                    Text(game.winner?.name ?? "")
                        .font(.system(size: 42, weight: .black, design: .rounded))
                        .foregroundColor(.gold)
                        .shadow(color: .gold.opacity(0.4), radius: 10)
                        .opacity(nameOpacity)

                    Text("WINS THE GAME!")
                        .font(.system(size: 14, weight: .bold, design: .monospaced))
                        .foregroundColor(.textFaded)
                        .tracking(4)
                        .opacity(nameOpacity)
                }

                // Final scores card
                VStack(spacing: 0) {
                    Text("FINAL SCORES")
                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                        .foregroundColor(.textFaded)
                        .tracking(3)
                        .padding(.bottom, 10)

                    ForEach(Array(game.players.sorted(by: { $0.score < $1.score }).enumerated()), id: \.element.id) { idx, player in
                        HStack {
                            Text(rankEmoji(idx))
                                .font(.system(size: 20))
                            Text(player.name)
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                                .foregroundColor(player.id == game.winnerId ? .gold : .white.opacity(0.75))
                            Spacer()
                            Text("\(player.score)")
                                .font(.system(size: 16, weight: .bold, design: .monospaced))
                                .foregroundColor(player.isOut ? .dangerRed : .safeGreen)
                        }
                        .padding(.vertical, 8)
                        if idx < game.players.count - 1 {
                            Divider().overlay(Color.white.opacity(0.08))
                        }
                    }
                }
                .padding(18)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.white.opacity(0.06))
                )
                .padding(.horizontal, 20)
                .opacity(nameOpacity)

                Spacer()

                VStack(spacing: 12) {
                    GoldButton(label: "Play Again") {
                        withAnimation { store.endGame() }
                    }
                    OutlineButton(label: "New Players") {
                        withAnimation { store.endGame() }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 36)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.55).delay(0.1)) {
                trophyScale = 1.0
            }
            withAnimation(.easeIn(duration: 0.5).delay(0.5)) {
                nameOpacity = 1.0
            }
        }
    }

    private func rankEmoji(_ idx: Int) -> String {
        switch idx {
        case 0: return "🥇"
        case 1: return "🥈"
        case 2: return "🥉"
        default: return "💀"
        }
    }
}
