import SwiftUI

struct HistoryView: View {
    let game: Game
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                FeltBackground()
                if game.roundHistory.isEmpty {
                    Text("No rounds played yet.")
                        .foregroundColor(.textFaded)
                        .font(.system(size: 16))
                } else {
                    List {
                        ForEach(game.roundHistory) { round in
                            RoundHistoryRow(round: round, game: game)
                                .listRowBackground(Color.white.opacity(0.04))
                                .listRowSeparator(.hidden)
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("Score History")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }.foregroundColor(.gold)
                }
            }
        }
    }
}

struct RoundHistoryRow: View {
    let round: Round
    let game: Game

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Round \(round.roundNumber)")
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .foregroundColor(.textFaded)
                .tracking(2)

            ForEach(game.players) { player in
                let pts = round.scores[player.id] ?? 0
                let busted = round.newlyBusted.contains(player.id)
                if pts > 0 || busted {
                    HStack {
                        Text(player.name)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.white.opacity(0.85))
                        Spacer()
                        if pts > 0 {
                            Text("+\(pts)")
                                .font(.system(size: 15, weight: .bold, design: .monospaced))
                                .foregroundColor(.warningAmber)
                        }
                        if busted {
                            Text("BUST")
                                .font(.system(size: 11, weight: .black, design: .monospaced))
                                .foregroundColor(.dangerRed)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Capsule().fill(Color.dangerRed.opacity(0.2)))
                        }
                    }
                }
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.04))
        )
        .padding(.vertical, 3)
    }
}
