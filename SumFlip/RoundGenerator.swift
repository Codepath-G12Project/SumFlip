import Foundation

struct RoundGenerator {
    func makeRound(
        operation: MathOperation,
        difficulty: Difficulty
    ) -> GameRound {
        let solution = makeSolution(
            operation: operation,
            difficulty: difficulty
        )

        var values = [
            solution.first,
            solution.second
        ]

        while values.count < difficulty.cardCount {
            values.append(
                Int.random(in: difficulty.numberRange)
            )
        }

        let cards = values
            .map { NumberCard(value: $0) }
            .shuffled()

        return GameRound(
            target: solution.target,
            cards: cards,
            solutionValues: (
                solution.first,
                solution.second
            )
        )
    }

    private func makeSolution(
        operation: MathOperation,
        difficulty: Difficulty
    ) -> (
        first: Int,
        second: Int,
        target: Int
    ) {
        switch operation {
        case .addition:
            let first = Int.random(
                in: difficulty.numberRange
            )

            let second = Int.random(
                in: difficulty.numberRange
            )

            return (
                first,
                second,
                first + second
            )

        case .subtraction:
            let target = Int.random(
                in: difficulty.numberRange
            )

            let smaller = Int.random(
                in: difficulty.numberRange
            )

            let larger = smaller + target

            return (
                larger,
                smaller,
                target
            )

        case .multiplication:
            let first = Int.random(
                in: difficulty.numberRange
            )

            let second = Int.random(
                in: difficulty.numberRange
            )

            return (
                first,
                second,
                first * second
            )

        case .division:
            let target = Int.random(
                in: difficulty.numberRange
            )

            let divisor = Int.random(
                in: difficulty.numberRange
            )

            let dividend = target * divisor

            return (
                dividend,
                divisor,
                target
            )
        }
    }
}
