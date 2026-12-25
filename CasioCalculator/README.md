# CasioCalculator (macOS)

A native macOS SwiftUI scientific calculator inspired by the **Casio fx-991EX ClassWiz**, redesigned with a **native macOS Calculator dark capsule aesthetic** and 8 calculation modes.

### Download & macOS Gatekeeper Notice
Download either the English or Chinese Universal Binary (`arm64` + `x86_64`) from [Releases](https://github.com/carson001202-bit/CasioCalculator/releases):
- `CasioCalculator-EN-v0.2.0-macOS-universal.zip` (English default, switchable to 中文 in menu)
- `CasioCalculator-CN-v0.2.0-macOS-universal.zip` (中文默认，菜单可切换 EN)

Since the app is ad-hoc signed rather than notarized with a paid Apple Developer certificate, macOS Gatekeeper may warn on first launch. After moving the `.app` to `/Applications`, clear the quarantine attribute in Terminal:

```bash
xattr -cr /Applications/CasioCalculator-EN.app
# or
xattr -cr /Applications/CasioCalculator.app
```

---

## Features

### Native macOS UI & Expression Engine
- **macOS Calculator-Inspired Interface**: Dark charcoal window, seamless right-aligned display with copyable results, 10-column capsule keypad (`2nd` secondary shift layer), collapsible left sidebar (History, Physical Constants, Unit Conversions), and top-right mode/format/language popover.
- **Shunting-Yard + RPN Evaluator (`ExpressionParser.swift`)**: Nested parentheses, implicit multiplication (`2π`, `2sin(30)`, `(1+2)(3+4)`), right-associative exponentiation, factorials, percentages, `nPr`/`nCr`, `mod`, `gcd`/`lcm`, arbitrary-base `logBase`, `nthRoot`, variables (`A–F`, `X`, `Y`, `M`, `Ans`), and numerical calculus (`d/dx(expr, x₀)`, `∫(expr, a, b)`).
- **Natural Post-Evaluation Flow (`CalculatorEngine.swift`)**: Typing a digit after `=` starts a new expression; pressing an operator chains automatically from `Ans`; pressing `⌫` edits the previous expression. Includes `S⇔D` fraction toggle, `° ′ ″` DMS conversion, `ENG` shift, `DEG`/`RAD`/`GRA` angle units, and `NORM`/`FIX`/`SCI`/`ENG` formats.

### 8 Calculation Modes
1. **COMP**: Standard & scientific calculations with hardware keyboard support (`0-9`, `+ - * / ^ ( )`, `Enter`, `Backspace`, `Esc`).
2. **CMPLX**: Complex arithmetic with `i`, polar input `r∠θ`, `conj`, `arg`, `abs`, `Re`, `Im`, and rectangular/polar toggling.
3. **STAT**: 1-variable & 2-variable statistics plus 7 regression models (linear, quadratic, logarithmic, exponential, `a·b^x`, power, inverse).
4. **BASE-N**: Real-time 32-bit `DEC`/`HEX`/`BIN`/`OCT` conversion, hex `A–F` keys, and bitwise `AND`/`OR`/`XOR`/`NOT`.
5. **EQN**: **Free Equation Solver** (`x^2 - 5x + 6 = 0`, `sin(x) = 0.5`) plus structured quadratic, cubic, and 2-/3-unknown linear system solvers with built-in equation keypad.
6. **MATRIX**: Up to `4×4` `MatA`/`MatB`/`MatC` editing (supports expressions in cells), `+`, `−`, `×`, `det`, `⁻¹`, and `ᵀ`.
7. **VECTOR**: 2D/3D `VctA`/`VctB`/`VctC` arithmetic, dot product, cross product, magnitude, and angle.
8. **TABLE**: `f(x)` value table generator with customizable start, end, step, and built-in expression keypad.

---

## Build from Source

```bash
cd CasioCalculator
swift test -Xswiftc -plugin-path -Xswiftc /Library/Developer/CommandLineTools/usr/lib/swift/host/plugins/testing
./build_app.sh
```
