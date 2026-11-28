import Foundation
import Combine

enum Operation: String {
    case add = "+", subtract = "−", multiply = "×", divide = "÷"

    func apply(_ a: Double, _ b: Double) -> Double? {
        switch self {
        case .add: return a + b
        case .subtract: return a - b
        case .multiply: return a * b
        case .divide: return b == 0 ? nil : a / b
        }
    }
}

/// Calculator state machine. Independent of the UI so it can be tested on its own.
final class CalcModel: ObservableObject {
    @Published private(set) var display = "0"
    @Published private(set) var expression = ""
    /// Operator waiting for its second operand (highlighted in the UI).
    @Published private(set) var activeOp: Operation?

    private var accumulator: Double?
    private var pending: Operation?
    private var lastOperand: Double?   // for repeated "=" presses
    private var lastOperation: Operation?
    private var typing = false         // digits currently append to the display
    private var hasOperand = false     // display holds a value not yet consumed
    private var isError = false

    private var value: Double { Double(display) ?? 0 }

    // MARK: Input

    func digit(_ d: String) {
        if isError { clear() }
        activeOp = nil
        if !typing {
            display = (d == ".") ? "0." : d
            typing = true
            hasOperand = true
            return
        }
        if d == "." && display.contains(".") { return }
        if display.filter(\.isNumber).count >= 15 { return }
        if display == "0" && d != "." {
            display = d
        } else if display == "-0" && d != "." {
            display = "-" + d
        } else {
            display += d
        }
        hasOperand = true
    }

    func operation(_ op: Operation) {
        if isError { return }
        if hasOperand {
            if let acc = accumulator, let p = pending {
                guard let r = finite(p.apply(acc, value)) else { return setError() }
                accumulator = r
                display = Self.format(r)
            } else {
                accumulator = value
            }
        } else if accumulator == nil {
            accumulator = value
        }
        pending = op
        activeOp = op
        typing = false
        hasOperand = false
        expression = "\(Self.format(accumulator ?? 0)) \(op.rawValue)"
    }

    func equals() {
        if isError { return }
        let a: Double
        let b: Double
        let op: Operation
        if let acc = accumulator, let p = pending {
            a = acc
            b = hasOperand ? value : acc     // "5 + =" gives 10
            op = p
        } else if let lo = lastOperation, let lb = lastOperand {
            a = value                        // repeat: "2 + 3 = =" gives 8
            b = lb
            op = lo
        } else {
            return
        }
        guard let r = finite(op.apply(a, b)) else { return setError() }
        expression = "\(Self.format(a)) \(op.rawValue) \(Self.format(b)) ="
        display = Self.format(r)
        lastOperand = b
        lastOperation = op
        accumulator = nil
        pending = nil
        activeOp = nil
        typing = false
        hasOperand = true
    }

    func negate() {
        if isError { return }
        if display.hasPrefix("-") {
            display.removeFirst()
        } else {
            display = "-" + display
        }
        if !typing { hasOperand = true }
    }

    func percent() {
        if isError { return }
        display = Self.format(value / 100)
        typing = false
        hasOperand = true
    }

    func backspace() {
        if isError { return clear() }
        guard typing else { return }
        display.removeLast()
        if display.isEmpty || display == "-" { display = "0" }
    }

    func clear() {
        display = "0"
        expression = ""
        accumulator = nil
        pending = nil
        activeOp = nil
        lastOperand = nil
        lastOperation = nil
        typing = false
        hasOperand = false
        isError = false
    }

    // MARK: Helpers

    private func finite(_ x: Double?) -> Double? {
        guard let x, x.isFinite else { return nil }
        return x
    }

    private func setError() {
        clear()
        display = "Error"
        isError = true
    }

    static func format(_ x: Double) -> String {
        if x == 0 { return "0" }                         // also turns -0 into 0
        if x == x.rounded(), abs(x) < 1e15 {
            return String(Int64(x))
        }
        var s = String(format: "%.10g", x)
        if s.contains("e") { return s }
        if s.contains(".") {
            while s.hasSuffix("0") { s.removeLast() }
            if s.hasSuffix(".") { s.removeLast() }
        }
        return s
    }
}
