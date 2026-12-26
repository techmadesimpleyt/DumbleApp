import SwiftUI

struct SetupView: View {
    @EnvironmentObject var store: AppStore
    @State private var playerNames: [String] = ["", ""]
    @State private var bustScore: Int = 100
    @State private var customBust: String = ""
    @State private var showProfiles: Bool = false
    @State private var errorMessage: String? = nil
    @FocusState private var focusedField: Int?

    private let presets = [50, 75, 100, 150, 200]

    var body: some View {
        NavigationStack {
            ZStack {
                FeltBackground()
                ScrollView {
                    VStack(spacing: 32) {
                        headerSection
                        playersSection
                        bustSection
                        if let err = errorMessage {
                            Text(err)
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.dangerRed)
                                .multilineTextAlignment(.center)
                        }
                        GoldButton(label: "Deal the Cards") {
                            startGame()
                        }
                        .padding(.bottom, 40)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                }
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showProfiles = true
                    } label: {
                        Image(systemName: "trophy.fill")
                            .foregroundColor(.gold)
                    }
                }
            }
            .sheet(isPresented: $showProfiles) {
                ProfilesView()
                    .environmentObject(store)
            }
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(spacing: 6) {
            SuitRow()
            Text("DUMBLE")
                .font(.system(size: 48, weight: .black, design: .rounded))
                .foregroundColor(.gold)
                .shadow(color: .gold.opacity(0.4), radius: 12)
            Text("CARD GAME SCORER")
                .font(.system(size: 12, weight: .semibold, design: .monospaced))
                .foregroundColor(.textFaded)
                .tracking(4)
        }
        .padding(.top, 10)
    }

    // MARK: - Players

    private var playersSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Players", systemImage: "person.2.fill")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.textFaded)
                .tracking(2)

            ForEach(playerNames.indices, id: \.self) { idx in
                HStack(spacing: 10) {
                    TextField("Player \(idx + 1)", text: $playerNames[idx])
                        .focused($focusedField, equals: idx)
                        .font(.system(size: 17, weight: .semibold, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.white.opacity(0.07))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.white.opacity(0.15), lineWidth: 1)
                                )
                        )

                    if playerNames.count > 2 {
                        Button {
                            withAnimation { _ = playerNames.remove(at: idx) }
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 22))
                                .foregroundColor(.dangerRed.opacity(0.8))
                        }
                    }
                }
            }

            if playerNames.count < 8 {
                Button {
                    withAnimation { playerNames.append("") }
                    focusedField = playerNames.count - 1
                } label: {
                    HStack {
                        Image(systemName: "plus.circle")
                        Text("Add Player")
                    }
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.gold.opacity(0.85))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 11)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.gold.opacity(0.3), lineWidth: 1.5)
                    )
                }
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.05))
        )
    }

    // MARK: - Bust score

    private var bustSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Out Score", systemImage: "exclamationmark.triangle.fill")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.textFaded)
                .tracking(2)

            // Preset chips
            HStack(spacing: 8) {
                ForEach(presets, id: \.self) { preset in
                    Button {
                        bustScore = preset
                        customBust = ""
                    } label: {
                        Text("\(preset)")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundColor(bustScore == preset ? .black : .white.opacity(0.7))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(bustScore == preset ? Color.gold : Color.white.opacity(0.08))
                            )
                    }
                }
            }

            // Custom
            HStack {
                Text("Custom:")
                    .font(.system(size: 14))
                    .foregroundColor(.textFaded)
                TextField("e.g. 120", text: $customBust)
                    .keyboardType(.numberPad)
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .frame(width: 100)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.white.opacity(0.07))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(!customBust.isEmpty ? Color.gold.opacity(0.6) : Color.white.opacity(0.15), lineWidth: 1)
                            )
                    )
                    .onChange(of: customBust) { _, val in
                        if let n = Int(val), n > 0 { bustScore = n }
                    }

                Spacer()
                Text("Current: \(bustScore)")
                    .font(.system(size: 14, weight: .semibold, design: .monospaced))
                    .foregroundColor(.gold)
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.05))
        )
    }

    // MARK: - Start game

    private func startGame() {
        let cleaned = playerNames.map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        guard cleaned.count >= 2 else {
            errorMessage = "Add at least 2 players."
            return
        }
        guard Set(cleaned.map { $0.lowercased() }).count == cleaned.count else {
            errorMessage = "Player names must be unique."
            return
        }
        guard bustScore >= 10 else {
            errorMessage = "Out score must be at least 10."
            return
        }
        errorMessage = nil
        store.startGame(playerNames: cleaned, bustScore: bustScore)
    }
}
