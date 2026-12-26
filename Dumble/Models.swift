import Foundation

// MARK: - Player

struct Player: Identifiable, Codable {
    var id: UUID = UUID()
    var name: String
    var score: Int = 0
    var isOut: Bool = false

    var initials: String {
        let parts = name.split(separator: " ")
        if parts.count >= 2 {
            return String(parts[0].prefix(1) + parts[1].prefix(1)).uppercased()
        }
        return String(name.prefix(2)).uppercased()
    }
}

// MARK: - Game

struct Game: Identifiable, Codable {
    var id: UUID = UUID()
    var players: [Player]
    var bustScore: Int
    var roundHistory: [Round] = []
    var isFinished: Bool = false
    var winnerId: UUID? = nil
    var date: Date = Date()

    var activePlayers: [Player] {
        players.filter { !$0.isOut }
    }

    var winner: Player? {
        guard let wid = winnerId else { return nil }
        return players.first { $0.id == wid }
    }
}

// MARK: - Round

struct Round: Identifiable, Codable {
    var id: UUID = UUID()
    var roundNumber: Int
    var scores: [UUID: Int]   // player id → points added this round
    var newlyBusted: [UUID]   // player ids that went bust this round
}

// MARK: - Profile (all-time stats)

struct PlayerProfile: Identifiable, Codable {
    var id: UUID = UUID()
    var name: String
    var gamesPlayed: Int = 0
    var gamesWon: Int = 0

    var winRate: Double {
        gamesPlayed == 0 ? 0 : Double(gamesWon) / Double(gamesPlayed)
    }
}

// MARK: - AppStore (observable)

@MainActor
class AppStore: ObservableObject {
    @Published var currentGame: Game? = nil
    @Published var profiles: [PlayerProfile] = []
    @Published var newlyBustedThisRound: [Player] = []
    @Published var showBustAnimation: Bool = false
    @Published var currentBustPlayer: Player? = nil

    private let profilesKey = "dumble_profiles_v1"

    init() {
        loadProfiles()
    }

    // MARK: - Game lifecycle

    func startGame(playerNames: [String], bustScore: Int) {
        let players = playerNames.map { Player(name: $0) }
        currentGame = Game(players: players, bustScore: bustScore)
        newlyBustedThisRound = []
    }

    func endGame() {
        currentGame = nil
        newlyBustedThisRound = []
    }

    // MARK: - Round scoring

    func commitRound(pointsMap: [UUID: Int]) {
        guard var game = currentGame else { return }

        var bustedThisRound: [UUID] = []
        var bustedPlayers: [Player] = []

        for i in 0..<game.players.count {
            guard !game.players[i].isOut,
                  let pts = pointsMap[game.players[i].id], pts > 0 else { continue }
            game.players[i].score += pts
            if game.players[i].score > game.bustScore {
                game.players[i].isOut = true
                bustedThisRound.append(game.players[i].id)
                bustedPlayers.append(game.players[i])
            }
        }

        let round = Round(
            roundNumber: (game.roundHistory.last?.roundNumber ?? 0) + 1,
            scores: pointsMap,
            newlyBusted: bustedThisRound
        )
        game.roundHistory.append(round)

        // Check win condition
        let stillIn = game.players.filter { !$0.isOut }
        if stillIn.count == 1 {
            game.isFinished = true
            game.winnerId = stillIn[0].id
            recordResult(game: game)
        } else if stillIn.count == 0 {
            // Edge case: everyone busted simultaneously — lowest score wins
            game.isFinished = true
            game.winnerId = game.players.min(by: { $0.score < $1.score })?.id
            recordResult(game: game)
        }

        currentGame = game

        // Queue bust animations
        newlyBustedThisRound = bustedPlayers
        if let first = bustedPlayers.first {
            currentBustPlayer = first
            showBustAnimation = true
        }
    }

    func nextBustAnimation() {
        guard let current = currentBustPlayer,
              let idx = newlyBustedThisRound.firstIndex(where: { $0.id == current.id }) else {
            showBustAnimation = false
            currentBustPlayer = nil
            return
        }
        let nextIdx = idx + 1
        if nextIdx < newlyBustedThisRound.count {
            currentBustPlayer = newlyBustedThisRound[nextIdx]
            showBustAnimation = true
        } else {
            showBustAnimation = false
            currentBustPlayer = nil
        }
    }

    // MARK: - Profiles

    private func recordResult(game: Game) {
        for player in game.players {
            if let idx = profiles.firstIndex(where: { $0.name.lowercased() == player.name.lowercased() }) {
                profiles[idx].gamesPlayed += 1
                if game.winnerId == player.id { profiles[idx].gamesWon += 1 }
            } else {
                var p = PlayerProfile(name: player.name)
                p.gamesPlayed = 1
                p.gamesWon = (game.winnerId == player.id) ? 1 : 0
                profiles.append(p)
            }
        }
        saveProfiles()
    }

    private func saveProfiles() {
        if let data = try? JSONEncoder().encode(profiles) {
            UserDefaults.standard.set(data, forKey: profilesKey)
        }
    }

    private func loadProfiles() {
        guard let data = UserDefaults.standard.data(forKey: profilesKey),
              let decoded = try? JSONDecoder().decode([PlayerProfile].self, from: data) else { return }
        profiles = decoded
    }

    func clearProfiles() {
        profiles = []
        saveProfiles()
    }
}
