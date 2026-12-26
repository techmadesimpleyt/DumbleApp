import SwiftUI

// MARK: - Colour palette

extension Color {
    static let feltGreen   = Color(red: 0.07, green: 0.22, blue: 0.10)
    static let feltMid     = Color(red: 0.09, green: 0.28, blue: 0.13)
    static let gold        = Color(red: 0.95, green: 0.77, blue: 0.20)
    static let goldLight   = Color(red: 1.00, green: 0.90, blue: 0.50)
    static let cardCream   = Color(red: 0.98, green: 0.96, blue: 0.90)
    static let dangerRed   = Color(red: 0.80, green: 0.15, blue: 0.15)
    static let warningAmber = Color(red: 0.95, green: 0.55, blue: 0.10)
    static let safeGreen   = Color(red: 0.18, green: 0.70, blue: 0.35)
    static let textFaded   = Color.white.opacity(0.45)
}

// MARK: - Background

struct FeltBackground: View {
    var body: some View {
        ZStack {
            Color.feltGreen.ignoresSafeArea()
            // Subtle radial highlight
            RadialGradient(
                gradient: Gradient(colors: [Color.feltMid.opacity(0.6), Color.clear]),
                center: .top,
                startRadius: 0,
                endRadius: 500
            )
            .ignoresSafeArea()
        }
    }
}

// MARK: - Card chip (score ring)

struct ScoreRing: View {
    let score: Int
    let bust: Int
    let isOut: Bool

    private var fraction: Double {
        guard bust > 0 else { return 0 }
        return min(Double(score) / Double(bust), 1.0)
    }

    private var ringColor: Color {
        if isOut { return .dangerRed }
        switch fraction {
        case ..<0.5:  return .safeGreen
        case ..<0.80: return .warningAmber
        default:       return .dangerRed
        }
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.12), lineWidth: 5)
            Circle()
                .trim(from: 0, to: fraction)
                .stroke(ringColor, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.5), value: fraction)
            Text("\(score)")
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .foregroundColor(isOut ? .dangerRed : .white)
        }
        .frame(width: 56, height: 56)
    }
}

// MARK: - Primary button

struct GoldButton: View {
    let label: String
    let action: () -> Void
    var disabled: Bool = false

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .foregroundColor(disabled ? .white.opacity(0.4) : .black)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(disabled ? Color.white.opacity(0.1) : Color.gold)
                )
        }
        .disabled(disabled)
    }
}

// MARK: - Secondary outline button

struct OutlineButton: View {
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundColor(.white.opacity(0.75))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.white.opacity(0.2), lineWidth: 1.5)
                )
        }
    }
}

// MARK: - Number input field

struct ScoreInputField: View {
    @Binding var text: String
    let placeholder: String

    var body: some View {
        TextField(placeholder, text: $text)
            .keyboardType(.numberPad)
            .multilineTextAlignment(.center)
            .font(.system(size: 20, weight: .semibold, design: .rounded))
            .foregroundColor(.white)
            .frame(width: 70, height: 44)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.white.opacity(0.08))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.white.opacity(0.15), lineWidth: 1)
                    )
            )
    }
}

// MARK: - Avatar circle

struct AvatarCircle: View {
    let initials: String
    let color: Color
    let size: CGFloat

    var body: some View {
        ZStack {
            Circle().fill(color.opacity(0.25))
            Circle().stroke(color.opacity(0.5), lineWidth: 1.5)
            Text(initials)
                .font(.system(size: size * 0.38, weight: .bold, design: .rounded))
                .foregroundColor(color)
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Suit symbols

struct SuitRow: View {
    var body: some View {
        HStack(spacing: 8) {
            ForEach(["♠", "♥", "♦", "♣"], id: \.self) { suit in
                Text(suit)
                    .font(.system(size: 28))
                    .foregroundColor(suit == "♥" || suit == "♦" ? .dangerRed : .white)
            }
        }
    }
}
