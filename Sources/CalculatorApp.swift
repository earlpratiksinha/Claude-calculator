import SwiftUI

@main
struct CalculatorApp: App {
    var body: some Scene {
        WindowGroup("Calculator") {
            CalculatorView()
        }
        .windowResizability(.contentSize)
    }
}

// MARK: - Buttons

enum Key: Hashable {
    case digit(String), op(Operation), equals, clear, negate, percent

    var label: String {
        switch self {
        case .digit(let d): return d
        case .op(let o): return o.rawValue
        case .equals: return "="
        case .clear: return "AC"
        case .negate: return "±"
        case .percent: return "%"
        }
    }

    var kind: KeyKind {
        switch self {
        case .digit: return .number
        case .op, .equals: return .operation
        default: return .function
        }
    }
}

enum KeyKind { case number, operation, function }

/// Accent colour for the operator keys (÷ × − + =). Change this to recolour the app.
let accentColor = Color.orange

struct KeyButtonStyle: ButtonStyle {
    let kind: KeyKind
    var highlighted = false

    func makeBody(configuration: Configuration) -> some View {
        let bg: Color = switch kind {
        case .number: Color.primary.opacity(0.10)
        case .function: Color.primary.opacity(0.22)
        case .operation: highlighted ? Color.white : accentColor
        }
        let fg: Color = (kind == .operation && highlighted) ? accentColor : (kind == .operation ? .white : .primary)

        configuration.label
            .font(.system(size: 22, weight: .medium, design: .rounded))
            .foregroundStyle(fg)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(bg, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .opacity(configuration.isPressed ? 0.6 : 1)
            .contentShape(Rectangle())
    }
}

// MARK: - Main view

struct CalculatorView: View {
    @StateObject private var model = CalcModel()
    @FocusState private var focused: Bool

    private let rows: [[Key]] = [
        [.clear, .negate, .percent, .op(.divide)],
        [.digit("7"), .digit("8"), .digit("9"), .op(.multiply)],
        [.digit("4"), .digit("5"), .digit("6"), .op(.subtract)],
        [.digit("1"), .digit("2"), .digit("3"), .op(.add)],
    ]

    var body: some View {
        VStack(spacing: 10) {
            VStack(alignment: .trailing, spacing: 2) {
                Text(model.expression.isEmpty ? " " : model.expression)
                    .font(.system(size: 14, design: .rounded))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                Text(model.display)
                    .font(.system(size: 44, weight: .light, design: .rounded))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.4)
                    .textSelection(.enabled)
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
            .padding(.horizontal, 6)
            .padding(.bottom, 4)

            Grid(horizontalSpacing: 8, verticalSpacing: 8) {
                ForEach(rows, id: \.self) { row in
                    GridRow {
                        ForEach(row, id: \.self) { key in button(key) }
                    }
                }
                GridRow {
                    button(.digit("0")).gridCellColumns(2)
                    button(.digit("."))
                    button(.equals)
                }
            }
        }
        .padding(14)
        .frame(width: 280, height: 400)
        .focusable()
        .focusEffectDisabled()
        .focused($focused)
        .onAppear { focused = true }
        .onKeyPress(phases: .down) { press in handleKey(press) }
    }

    private func button(_ key: Key) -> some View {
        let highlighted: Bool = {
            if case .op(let o) = key { return o == model.activeOp }
            return false
        }()
        return Button(key.label) { press(key) }
            .buttonStyle(KeyButtonStyle(kind: key.kind, highlighted: highlighted))
            .frame(minHeight: 54)
    }

    private func press(_ key: Key) {
        switch key {
        case .digit(let d): model.digit(d)
        case .op(let o): model.operation(o)
        case .equals: model.equals()
        case .clear: model.clear()
        case .negate: model.negate()
        case .percent: model.percent()
        }
        focused = true
    }

    private func handleKey(_ press: KeyPress) -> KeyPress.Result {
        switch press.key {
        case .return: self.press(.equals); return .handled
        case .escape: self.press(.clear); return .handled
        case .delete, .deleteForward: model.backspace(); return .handled
        default: break
        }
        switch press.characters {
        case "0"..."9" where press.characters.count == 1: self.press(.digit(press.characters))
        case ".", ",": self.press(.digit("."))
        case "+": self.press(.op(.add))
        case "-": self.press(.op(.subtract))
        case "*", "x", "X": self.press(.op(.multiply))
        case "/": self.press(.op(.divide))
        case "=": self.press(.equals)
        case "%": self.press(.percent)
        case "c", "C": self.press(.clear)
        default: return .ignored
        }
        return .handled
    }
}
