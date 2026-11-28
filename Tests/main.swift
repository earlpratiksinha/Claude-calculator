// Logic tests: swiftc Sources/CalcModel.swift Tests/main.swift -o build/tests && build/tests
var failures = 0

func run(_ keys: String) -> String {
    let m = CalcModel()
    for k in keys.split(separator: " ") {
        switch k {
        case "+": m.operation(.add)
        case "-": m.operation(.subtract)
        case "*": m.operation(.multiply)
        case "/": m.operation(.divide)
        case "=": m.equals()
        case "%": m.percent()
        case "neg": m.negate()
        case "C": m.clear()
        case "del": m.backspace()
        default: for c in k { m.digit(String(c)) }
        }
    }
    return m.display
}

func check(_ keys: String, _ expected: String) {
    let got = run(keys)
    if got == expected { print("ok    \(keys) -> \(got)") }
    else { print("FAIL  \(keys) -> \(got), expected \(expected)"); failures += 1 }
}

check("2 + 3 =", "5")
check("2 + 3 * 4 =", "20")          // left to right, like a basic calculator
check("10 / 4 =", "2.5")
check("1 / 3 =", "0.3333333333")
check("5 / 0 =", "Error")
check("5 / 0 = 7", "7")
check("0.1 + 0.2 =", "0.3")
check("5 + =", "10")
check("2 + 3 = =", "8")
check("9 - 12 =", "-3")
check("50 %", "0.5")
check("7 neg", "-7")
check("7 neg * 3 =", "-21")
check("123 del", "12")
check("1 del", "0")
check("1.2.3", "1.23")
check("000", "0")
check("2 + 3 = 4", "4")
check("2 + 3 = * 2 =", "10")
check("2 + - 3 =", "-1")            // changing the operator mid-way
check("99999999 * 99999999 =", "9.9999998e+15")
check("4 + 5 C", "0")

print(failures == 0 ? "\nAll tests passed" : "\n\(failures) failed")
if failures > 0 { exit(1) }

import Foundation
