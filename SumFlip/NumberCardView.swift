import SwiftUI

struct NumberCardView: View {
    let card: NumberCard
    let onTap: () -> Void

    var body: some View {
        ZStack {
            cardBack
                .opacity(card.isFaceUp ? 0 : 1)

            cardFront
                .opacity(card.isFaceUp ? 1 : 0)
                .rotation3DEffect(
                    .degrees(180),
                    axis: (x: 0, y: 1, z: 0)
                )
        }
        .aspectRatio(0.72, contentMode: .fit)
        .rotation3DEffect(
            .degrees(card.isFaceUp ? 180 : 0),
            axis: (x: 0, y: 1, z: 0)
        )
        .scaleEffect(card.feedback == .correct ? 1.05 : 1)
        .shadow(
            color: feedbackColor.opacity(0.3),
            radius: card.isFaceUp ? 7 : 4,
            x: 0,
            y: 3
        )
        .contentShape(
            RoundedRectangle(cornerRadius: 14)
        )
        .onTapGesture {
            onTap()
        }
        .animation(
            .easeInOut(duration: 0.35),
            value: card.isFaceUp
        )
        .animation(
            .easeInOut(duration: 0.2),
            value: card.feedback
        )
        .accessibilityLabel(accessibilityText)
        .accessibilityAddTraits(
            card.isFaceUp ? .isSelected : []
        )
    }

    private var cardBack: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 14)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.indigo,
                            Color.blue
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            RoundedRectangle(cornerRadius: 14)
                .stroke(
                    Color.white.opacity(0.65),
                    lineWidth: 2
                )

            Image(systemName: "number")
                .font(
                    .system(
                        size: 30,
                        weight: .bold
                    )
                )
                .foregroundStyle(.white)
        }
    }

    private var cardFront: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 14)
                .fill(frontBackgroundColor)

            RoundedRectangle(cornerRadius: 14)
                .stroke(
                    feedbackColor,
                    lineWidth: 3
                )

            Text("\(card.value)")
                .font(
                    .system(
                        size: 36,
                        weight: .bold,
                        design: .rounded
                    )
                )
                .foregroundStyle(frontTextColor)
                .minimumScaleFactor(0.5)
                .lineLimit(1)
                .padding(8)
        }
    }

    private var feedbackColor: Color {
        switch card.feedback {
        case .none:
            return .indigo

        case .correct:
            return .green

        case .incorrect:
            return .red
        }
    }

    private var frontBackgroundColor: Color {
        switch card.feedback {
        case .none:
            return Color(.systemBackground)

        case .correct:
            return Color.green.opacity(0.16)

        case .incorrect:
            return Color.red.opacity(0.16)
        }
    }

    private var frontTextColor: Color {
        switch card.feedback {
        case .none:
            return .primary

        case .correct:
            return .green

        case .incorrect:
            return .red
        }
    }

    private var accessibilityText: String {
        if card.isMatched {
            return "Matched number card \(card.value)"
        }

        if card.isFaceUp {
            return "Number card \(card.value)"
        }

        return "Hidden number card"
    }
}

#Preview {
    HStack {
        NumberCardView(
            card: NumberCard(value: 7),
            onTap: {}
        )

        NumberCardView(
            card: NumberCard(
                value: 12,
                isFaceUp: true,
                feedback: .correct
            ),
            onTap: {}
        )

        NumberCardView(
            card: NumberCard(
                value: 4,
                isFaceUp: true,
                feedback: .incorrect
            ),
            onTap: {}
        )
    }
    .padding()
}
