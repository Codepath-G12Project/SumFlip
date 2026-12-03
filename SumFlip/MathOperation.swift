import Foundation

enum MathOperation: String, CaseIterable, Identifiable, Codable {
    case addition
    case subtraction
    case multiplication
    case division

    var id: Self { self }

    var title: String {
        switch self {
        case .addition:
            return "Addition"
        case .subtraction:
            return "Subtraction"
        case .multiplication:
            return "Multiplication"
        case .division:
            return "Division"
        }
    }

    var symbol: String {
        switch self {
        case .addition:
            return "+"
        case .subtraction:
            return "−"
        case .multiplication:
            return "×"
        case .division:
            return "÷"
        }
    }

    func calculate(first: Int, second: Int) -> Int? {
        switch self {
        case .addition:
            return first + second

        case .subtraction:
            return max(first, second) - min(first, second)

        case .multiplication:
            return first * second

        case .division:
            let larger = max(first, second)
            let smaller = min(first, second)

            guard smaller != 0,
                  larger.isMultiple(of: smaller) else {
                return nil
            }

            return larger / smaller
        }
    }
}
