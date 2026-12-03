# CasioCalculator (macOS)

A native macOS SwiftUI scientific calculator inspired by the **Casio fx-991EX ClassWiz**, featuring a dual-line LCD display, SHIFT/ALPHA dual-layer keycaps, and 8 calculation modes.

### macOS Gatekeeper Notice
Since this app is not notarized with a paid Apple Developer certificate, macOS may show *"CasioCalculator-EN is damaged and can’t be opened"* after downloading from GitHub.
After moving the app to **Applications**, run the following command in Terminal to clear the quarantine attribute:

    xattr -cr /Applications/CasioCalculator-EN.app

## Features

### Expression Engine & Core Math
- **Shunting-Yard + RPN Evaluator (`ExpressionParser.swift`)**: Supports nested parentheses, implicit multiplication (e.g., `2π`, `2sin(30)`, `(1+2)(3+4)`), right-associative exponentiation, factorials, percentages, permutations/combinations (`nPr`/`nCr`), modulo (`mod`), `gcd`/`lcm`, arbitrary-base logarithms (`logBase`), `nthRoot`, variables (`A–F`, `X`, `Y`, `M`, `Ans`), and numerical calculus (`d/dx(expr, x)`, `∫(expr, a, b)`).
- **State & Memory (`CalculatorEngine.swift`)**: Up to 50 history entries, `STO`/`RCL` variable storage, `M+`/`M-` independent memory, `S⇔D` (fraction/decimal toggle), `° ′ ″` (DMS conversion), and `ENG` engineering notation shifting.
- **Functions & Formatting (`MathFunctions.swift`, `Formatter.swift`)**: `DEG`/`RAD`/`GRA` angle units, hyperbolic functions, continued-fraction rational approximation, and `NORM`/`FIX`/`SCI`/`ENG` display formats.

### 8 Calculation Modes (`MODE` Menu)
1. **COMP**: Standard scientific calculations.
2. **CMPLX (`ComplexNumber.swift`)**: Complex arithmetic with `i`, polar input `r∠θ`, `conj`, `arg`, `abs`, and rectangular/polar toggle (`S⇔D`).
3. **STAT (`StatisticsModeView.swift`)**: 1-variable and 2-variable statistics (mean, standard deviation, median, min/max) plus 7 regression models (linear, quadratic, logarithmic, exponential, `a·b^x`, power, inverse).
4. **BASE-N (`BaseNModeView.swift`)**: Real-time `DEC`/`HEX`/`BIN`/`OCT` conversion, hex `A–F` keys, and bitwise `AND`/`OR`/`XOR`/`NOT`.
5. **EQN (`EquationModeView.swift`)**: Quadratic (with complex roots & extrema), cubic, and 2-/3-variable linear systems.
6. **MATRIX (`MatrixModeView.swift`, `MatrixVectorMath.swift`)**: Up to 4×4 `MatA`/`MatB`/`MatC` editing, arithmetic, determinant (`det`), inverse (`⁻¹`), and transpose (`ᵀ`).
7. **VECTOR (`VectorModeView.swift`)**: 2D/3D `VctA`/`VctB`/`VctC` addition/subtraction, dot product, cross product, magnitude, and angle.
8. **TABLE (`TableModeView.swift`)**: Function table generation for `f(x)` with customizable start, end, and step.

### Constants, Conversions & UI
- **Constants & Units (`ScientificConstants.swift`, `UnitConversions.swift`, `ConstantsView.swift`)**: Built-in physical constants browser and bidirectional unit conversions (length, area, volume, mass, speed, pressure, energy, temperature).
- **SwiftUI Interface (`ContentView.swift`, `DisplayView.swift`, `KeypadView.swift`, `CalcButton.swift`)**: Authentic dual-line LCD layout with SHIFT/ALPHA secondary labels.
- **Keyboard Support (`KeyboardShortcutHandler.swift`)**: Hardware keyboard input for digits, operators, Enter/Return evaluation, Backspace, and Esc clear (automatically yields when editing text fields).
