import SwiftUI

struct GameView: View {
    @EnvironmentObject var store: AppStore
    @State private var pointsMap: [UUID: String] = [:]
    @State private var showHistory: Bool = false
    @State private var showProfiles: Bool = false

    var game: Game { store.currentGame! }

    var body: some View {
        NavigationStack {
            ZStack {
                FeltBackground()
                ScrollView {
                    VStack(spacing: 16) {
                        roundBadge
                        playersGrid
                        Spacer(minLength: 10)
                        addScoresButton
                        Divider().overlay(Color.white.opacity(0.1))
                        OutlineButton(label: "View Score History") { showHistory = true }
                        OutlineButton(label: "End Game Early") {
                            store.endGame()
                        }
                    }
                    .padding(18)
                    .padding(.bottom, 30)
                }
            }
            .navigationTitle("Dumble")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("DUMBLE")
                        .font(.system(size: 18, weight: .black, design: .rounded))
                        .foregroundColor(.gold)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showProfiles = true } label: {
                        Image(systemName: "trophy.fill").foregroundColor(.gold)
                    }
                }
            }
            .sheet(isPresented: $showHistory) {
                HistoryView(game: game)
            }
            .sheet(isPresented: $showProfiles) {
                ProfilesView().environmentObject(store)
            }
        }
    }

    // MARK: - Round badge

    private var roundBadge: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("ROUND \((game.roundHistory.last?.roundNumber ?? 0) + 1)")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundColor(.textFaded)
                    .tracking(3)
                Text("Out at \(game.bustScore) points")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.white.opacity(0.6))
            }
            Spacer()
            Text("\(game.activePlayers.count) in play")
                .font(.system(size: 12, weight: .semibold, design: .monospaced))
                .foregroundColor(.safeGreen)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Capsule().fill(Color.safeGreen.opacity(0.15)))
        }
        .padding(.horizontal, 4)
    }

    // MARK: - Players grid

    private var playersGrid: some View {
        VStack(spacing: 10) {
            ForEach(game.players) { player in
                PlayerRow(
                    player: player,
                    bustScore: game.bustScore,
                    pointsText: Binding(
                        get: { pointsMap[player.id] ?? "" },
                        set: { pointsMap[player.id] = $0 }
                    )
                )
            }
        }
    }

    // MARK: - Add scores button

    private var addScoresButton: some View {
        GoldButton(
            label: "Add Round Scores",
            action: {
                let map = pointsMap.compactMapValues { Int($0) }
                store.commitRound(pointsMap: map)
                pointsMap = [:]
            },
            disabled: game.activePlayers.isEmpty
        )
    }
}

// MARK: - Player row

struct PlayerRow: View {
    let player: Player
    let bustScore: Int
    @Binding var pointsText: String

    private var avatarColor: Color {
        let colors: [Color] = [.gold, .safeGreen, .warningAmber, .dangerRed, .blue, .purple, .teal, .orange]
        let hash = abs(player.name.hashValue) % colors.count
        return colors[hash]
    }

    private var fromBust: Int { bustScore - player.score }

    var body: some View {
        HStack(spacing: 14) {
            // Avatar
            AvatarCircle(initials: player.initials, color: player.isOut ? .dangerRed : avatarColor, size: 46)
                .opacity(player.isOut ? 0.5 : 1)

            // Name + status
            VStack(alignment: .leading, spacing: 3) {
                Text(player.name)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundColor(player.isOut ? .white.opacity(0.4) : .white)
                Text(player.isOut ? "OUT" : "\(max(fromBust, 0)) from out")
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundColor(player.isOut ? .dangerRed : .textFaded)
                    .tracking(1)
            }

            Spacer()

            // Score ring
            ScoreRing(score: player.score, bust: bustScore, isOut: player.isOut)

            // Input
            if !player.isOut {
                ScoreInputField(text: $pointsText, placeholder: "+pts")
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(player.isOut
                      ? Color.dangerRed.opacity(0.08)
                      : Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(player.isOut
                                ? Color.dangerRed.opacity(0.2)
                                : Color.white.opacity(0.08), lineWidth: 1)
                )
        )
        .opacity(player.isOut ? 0.65 : 1)
        .animation(.easeInOut(duration: 0.3), value: player.isOut)
    }
}
