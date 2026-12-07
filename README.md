# Claude-calculator
App built using Claude

A simple native macOS calculator written in Swift and SwiftUI.

- Basic arithmetic (+ − × ÷), percent, sign change, clear
- Shows the calculation in progress; pressing `=` again repeats the last step
- Keyboard input: digits, `+ - * /`, Return for `=`, Esc to clear, Delete to backspace
- Light and dark mode

## Build

Needs macOS 14+ and Apple's Command Line Tools (`xcode-select --install`). Full Xcode is not required.

```bash
./build.sh
open build/Calculator.app
```

## Test

```bash
mkdir -p build
swiftc Sources/CalcModel.swift Tests/main.swift -o build/tests && build/tests
```

## Layout

- `Sources/CalcModel.swift`: calculator logic
- `Sources/CalculatorApp.swift`: window and buttons
- `Tests/main.swift`: logic tests
- `build.sh`: compiles and packages `Calculator.app`

## Portfolio site

`portfolio/` holds a static personal portfolio page, separate from the calculator app (plain HTML/CSS/JS, no build step). `vercel.json` tells Vercel to serve that folder.

Deploy: import this repository at https://vercel.com/new (framework preset "Other"), keep the defaults, and deploy. Every push to the production branch redeploys automatically.

Preview locally: `npx serve portfolio` or just open `portfolio/index.html`.
