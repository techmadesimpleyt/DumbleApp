import SwiftUI

struct ProfilesView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) var dismiss
    @State private var showClearAlert = false

    var sorted: [PlayerProfile] {
        store.profiles.sorted { a, b in
            if a.gamesWon != b.gamesWon { return a.gamesWon > b.gamesWon }
            return a.winRate > b.winRate
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                FeltBackground()
                Group {
                    if sorted.isEmpty {
                        emptyState
                    } else {
                        List {
                            ForEach(Array(sorted.enumerated()), id: \.element.id) { idx, profile in
                                ProfileRow(rank: idx + 1, profile: profile)
                                    .listRowBackground(Color.white.opacity(0.04))
                                    .listRowSeparator(.hidden)
                            }
                        }
                        .listStyle(.plain)
                        .scrollContentBackground(.hidden)
                    }
                }
            }
            .navigationTitle("Leaderboard")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") { dismiss() }
                        .foregroundColor(.gold)
                }
                if !sorted.isEmpty {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Clear") { showClearAlert = true }
                            .foregroundColor(.dangerRed)
                    }
                }
            }
            .alert("Clear all records?", isPresented: $showClearAlert) {
                Button("Clear", role: .destructive) { store.clearProfiles() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will permanently delete all player statistics.")
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "trophy")
                .font(.system(size: 56))
                .foregroundColor(.gold.opacity(0.4))
            Text("No profiles yet")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(.white.opacity(0.6))
            Text("Complete a game to save results.")
                .font(.system(size: 14))
                .foregroundColor(.textFaded)
        }
    }
}

struct ProfileRow: View {
    let rank: Int
    let profile: PlayerProfile

    private var rankColor: Color {
        switch rank {
        case 1: return .gold
        case 2: return Color(white: 0.75)
        case 3: return Color(red: 0.80, green: 0.50, blue: 0.20)
        default: return .white.opacity(0.4)
        }
    }

    var body: some View {
        HStack(spacing: 14) {
            // Rank badge
            ZStack {
                Circle().fill(rankColor.opacity(0.2))
                Text("\(rank)")
                    .font(.system(size: 15, weight: .black, design: .rounded))
                    .foregroundColor(rankColor)
            }
            .frame(width: 36, height: 36)

            // Info
            VStack(alignment: .leading, spacing: 3) {
                Text(profile.name)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
                Text("\(profile.gamesWon)W · \(profile.gamesPlayed)G · \(Int(profile.winRate * 100))% win rate")
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .foregroundColor(.textFaded)
            }

            Spacer()

            // Trophy count
            HStack(spacing: 4) {
                Text("🏆")
                    .font(.system(size: 18))
                Text("\(profile.gamesWon)")
                    .font(.system(size: 18, weight: .black, design: .rounded))
                    .foregroundColor(.gold)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(rank == 1 ? Color.gold.opacity(0.08) : Color.white.opacity(0.04))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(rank == 1 ? Color.gold.opacity(0.25) : Color.clear, lineWidth: 1)
                )
        )
        .padding(.vertical, 3)
    }
}
