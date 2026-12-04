import SwiftUI

/// Equation mode workspace: fits cleanly inside default window and supports both
/// free-form equation solving ("x^2-5x+6=0") and structured coefficient templates.
struct EquationModeView: View {
    @EnvironmentObject var calculator: CalculatorEngine
    @State private var coeffStrings: [String] = Array(repeating: "", count: 12)
    @FocusState private var focusedCoeffIndex: Int?
    @FocusState private var isFreeFieldFocused: Bool

    private var lang: AppLanguage { calculator.language }

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            // Left: Equation type selector + inputs + results
            VStack(alignment: .leading, spacing: 12) {
                Picker("", selection: $calculator.equationType) {
                    ForEach(EquationType.allCases, id: \.self) { type in
                        Text(type.title(lang: lang)).tag(type)
                    }
                }
                .pickerStyle(.segmented)
                .onChange(of: calculator.equationType) {
                    calculator.equationResults = []
                    calculator.errorMessage = nil
                    if calculator.equationType == .freeSolve {
                        isFreeFieldFocused = true
                    } else {
                        focusedCoeffIndex = 0
                    }
                }

                // Input section
                inputSection
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(CasioTheme.panelSurface)
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(CasioTheme.panelBorder, lineWidth: 0.8))
                    )

                // Solve / Clear buttons
                HStack(spacing: 10) {
                    Button {
                        solveNow()
                    } label: {
                        Text(L10n.text("Solve (=)", "求解 (=)", lang: lang))
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 34)
                            .background(Capsule().fill(CasioTheme.operatorOrange))
                    }
                    .buttonStyle(.plain)

                    Button {
                        clearInputs()
                    } label: {
                        Text(L10n.text("Clear", "清空", lang: lang))
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.white.opacity(0.85))
                            .frame(width: 84, height: 34)
                            .background(Capsule().fill(CasioTheme.utilityButton))
                    }
                    .buttonStyle(.plain)
                }

                // Result / Error display
                resultSection

                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity)

            // Right: Built-in Equation Keypad (works seamlessly with active input field)
            equationKeypad
                .frame(width: 248)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .onAppear {
            if calculator.equationType == .freeSolve {
                isFreeFieldFocused = true
            } else {
                focusedCoeffIndex = 0
            }
        }
    }

    // MARK: - Input Sections

    @ViewBuilder
    private var inputSection: some View {
        switch calculator.equationType {
        case .freeSolve:
            freeEquationSection
        case .quadratic:
            quadraticInput
        case .cubic:
            cubicInput
        case .simultaneousLinear2:
            simultaneous2Input
        case .simultaneousLinear3:
            simultaneous3Input
        }
    }

    private var freeEquationSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(L10n.text("Enter any equation in x (supports trig, exp, log & powers)", "输入任意含未知数 x 的方程（支持三角、指数、对数与幂运算）", lang: lang))
                .font(.system(size: 11))
                .foregroundColor(.white.opacity(0.6))

            TextField(L10n.text("e.g. x^2 - 5x + 6 = 0", "例如: x^2 - 5x + 6 = 0", lang: lang), text: $calculator.freeEquationInput)
                .textFieldStyle(.plain)
                .font(.system(size: 18, weight: .regular, design: .monospaced))
                .foregroundColor(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.black.opacity(0.35))
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(isFreeFieldFocused ? CasioTheme.operatorOrange.opacity(0.8) : Color.white.opacity(0.15), lineWidth: 1)
                        )
                )
                .focused($isFreeFieldFocused)
                .onSubmit { solveNow() }

            // Quick example chips
            HStack(spacing: 6) {
                Text(L10n.text("Examples:", "示例:", lang: lang))
                    .font(.system(size: 10))
                    .foregroundColor(.white.opacity(0.45))
                ForEach(["x^2-5x+6=0", "2x+3=11", "sin(x)=0.5"], id: \.self) { sample in
                    Button(sample) {
                        calculator.freeEquationInput = sample
                        solveNow()
                    }
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundColor(.white.opacity(0.85))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(Color.white.opacity(0.10)))
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var quadraticInput: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("ax² + bx + c = 0")
                .font(.system(size: 13, weight: .medium, design: .monospaced))
                .foregroundColor(.white.opacity(0.8))
            HStack(spacing: 10) {
                coeffField("a", index: 0)
                coeffField("b", index: 1)
                coeffField("c", index: 2)
            }
        }
    }

    private var cubicInput: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("ax³ + bx² + cx + d = 0")
                .font(.system(size: 13, weight: .medium, design: .monospaced))
                .foregroundColor(.white.opacity(0.8))
            HStack(spacing: 8) {
                coeffField("a", index: 0)
                coeffField("b", index: 1)
                coeffField("c", index: 2)
                coeffField("d", index: 3)
            }
        }
    }

    private var simultaneous2Input: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("ax + by = e   |   cx + dy = f")
                .font(.system(size: 12, weight: .medium, design: .monospaced))
                .foregroundColor(.white.opacity(0.75))
            HStack(spacing: 8) {
                coeffField("a", index: 0)
                coeffField("b", index: 1)
                coeffField("e", index: 4)
            }
            HStack(spacing: 8) {
                coeffField("c", index: 2)
                coeffField("d", index: 3)
                coeffField("f", index: 5)
            }
        }
    }

    private var simultaneous3Input: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(L10n.text("3-Unknown Linear System (aᵢx + bᵢy + cᵢz = dᵢ)", "三元一次方程组 (aᵢx + bᵢy + cᵢz = dᵢ)", lang: lang))
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(.white.opacity(0.75))
            ForEach(0..<3, id: \.self) { row in
                HStack(spacing: 6) {
                    coeffField("x\(row+1)", index: row * 3 + 0)
                    coeffField("y\(row+1)", index: row * 3 + 1)
                    coeffField("z\(row+1)", index: row * 3 + 2)
                    Text("=")
                        .foregroundColor(.white.opacity(0.5))
                        .font(.system(size: 12, design: .monospaced))
                    coeffField("d\(row+1)", index: 9 + row)
                }
            }
        }
    }

    private func coeffField(_ label: String, index: Int) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.system(size: 10, weight: .medium, design: .monospaced))
                .foregroundColor(.white.opacity(0.55))
            TextField("0", text: binding(for: index))
                .textFieldStyle(.plain)
                .font(.system(size: 13, design: .monospaced))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.vertical, 6)
                .padding(.horizontal, 6)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.black.opacity(0.35))
                        .overlay(
                            RoundedRectangle(cornerRadius: 6)
                                .stroke(focusedCoeffIndex == index ? CasioTheme.operatorOrange.opacity(0.85) : Color.white.opacity(0.14), lineWidth: 1)
                        )
                )
                .focused($focusedCoeffIndex, equals: index)
                .onSubmit { solveNow() }
        }
    }

    private func binding(for index: Int) -> Binding<String> {
        Binding(
            get: { index < coeffStrings.count ? coeffStrings[index] : "" },
            set: { newValue in
                while coeffStrings.count <= index { coeffStrings.append("") }
                coeffStrings[index] = newValue
            }
        )
    }

    // MARK: - Result Section

    @ViewBuilder
    private var resultSection: some View {
        if let error = calculator.errorMessage {
            HStack(spacing: 6) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundColor(Color(red: 1.0, green: 0.42, blue: 0.38))
                Text(error)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(Color(red: 1.0, green: 0.42, blue: 0.38))
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 10).fill(Color.red.opacity(0.12)))
        } else if !calculator.equationResults.isEmpty {
            VStack(alignment: .leading, spacing: 5) {
                Text(L10n.text("Solution", "求解结果", lang: lang))
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(CasioTheme.operatorOrange)
                ForEach(calculator.equationResults, id: \.self) { res in
                    Text(res)
                        .font(.system(size: 15, weight: .medium, design: .monospaced))
                        .foregroundColor(.white)
                        .textSelection(.enabled)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.white.opacity(0.08))
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(CasioTheme.operatorOrange.opacity(0.35), lineWidth: 0.8))
            )
        }
    }

    // MARK: - Compact Soft Keypad for Equation Entry

    private var equationKeypad: some View {
        VStack(spacing: 6) {
            HStack(spacing: 6) {
                CalcButton("x", style: .scientific, height: 38) { insertText("x") }
                CalcButton("^", style: .scientific, height: 38) { insertText("^") }
                CalcButton("=", style: .scientific, height: 38) { insertText("=") }
                CalcButton("⌫", style: .utility, height: 38) { backspaceActive() }
            }
            HStack(spacing: 6) {
                CalcButton("(", style: .scientific, height: 38) { insertText("(") }
                CalcButton(")", style: .scientific, height: 38) { insertText(")") }
                CalcButton("√", style: .scientific, height: 38) { insertText("sqrt(") }
                CalcButton("÷", style: .operator, height: 38) { insertText("/") }
            }
            HStack(spacing: 6) {
                CalcButton("7", style: .number, height: 42) { insertText("7") }
                CalcButton("8", style: .number, height: 42) { insertText("8") }
                CalcButton("9", style: .number, height: 42) { insertText("9") }
                CalcButton("×", style: .operator, height: 42) { insertText("*") }
            }
            HStack(spacing: 6) {
                CalcButton("4", style: .number, height: 42) { insertText("4") }
                CalcButton("5", style: .number, height: 42) { insertText("5") }
                CalcButton("6", style: .number, height: 42) { insertText("6") }
                CalcButton("−", style: .operator, height: 42) { insertText("-") }
            }
            HStack(spacing: 6) {
                CalcButton("1", style: .number, height: 42) { insertText("1") }
                CalcButton("2", style: .number, height: 42) { insertText("2") }
                CalcButton("3", style: .number, height: 42) { insertText("3") }
                CalcButton("+", style: .operator, height: 42) { insertText("+") }
            }
            HStack(spacing: 6) {
                CalcButton("0", style: .number, height: 42) { insertText("0") }
                CalcButton(".", style: .number, height: 42) { insertText(".") }
                CalcButton("π", style: .scientific, height: 42) { insertText("π") }
                CalcButton("e", style: .scientific, height: 42) { insertText("e") }
            }
            HStack(spacing: 6) {
                CalcButton("sin", style: .scientific, height: 42) { insertText("sin(") }
                CalcButton("cos", style: .scientific, height: 42) { insertText("cos(") }
                CalcButton("tan", style: .scientific, height: 42) { insertText("tan(") }
                CalcButton("x²", style: .scientific, height: 42) { insertText("^2") }
            }
            HStack(spacing: 6) {
                CalcButton("log", style: .scientific, height: 42) { insertText("log(") }
                CalcButton("ln", style: .scientific, height: 42) { insertText("ln(") }
                CalcButton("abs", style: .scientific, height: 42) { insertText("abs(") }
                CalcButton(L10n.text("Solve", "求解", lang: lang), style: .operator, height: 42) { solveNow() }
            }
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(CasioTheme.panelSurface)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(CasioTheme.panelBorder, lineWidth: 0.8))
        )
    }

    // MARK: - Actions

    private func insertText(_ text: String) {
        if calculator.equationType == .freeSolve {
            calculator.freeEquationInput += text
            isFreeFieldFocused = true
        } else {
            let idx = focusedCoeffIndex ?? 0
            while coeffStrings.count <= idx { coeffStrings.append("") }
            coeffStrings[idx] += text
            focusedCoeffIndex = idx
        }
    }

    private func backspaceActive() {
        if calculator.equationType == .freeSolve {
            if !calculator.freeEquationInput.isEmpty {
                calculator.freeEquationInput.removeLast()
            }
        } else {
            let idx = focusedCoeffIndex ?? 0
            if idx < coeffStrings.count && !coeffStrings[idx].isEmpty {
                coeffStrings[idx].removeLast()
            }
        }
    }

    private func clearInputs() {
        calculator.freeEquationInput = ""
        coeffStrings = Array(repeating: "", count: 12)
        calculator.equationCoefficients = Array(repeating: 0, count: 12)
        calculator.equationResults = []
        calculator.errorMessage = nil
    }

    private func solveNow() {
        if calculator.equationType != .freeSolve {
            let parser = ExpressionParser(angleUnit: calculator.angleUnit)
            calculator.equationCoefficients = coeffStrings.map { str in
                let trimmed = str.trimmingCharacters(in: .whitespaces)
                if trimmed.isEmpty { return 0 }
                if let direct = Double(trimmed) { return direct }
                let evaluated = parser.evaluate(trimmed)
                return evaluated.isFinite ? evaluated : 0
            }
        }
        calculator.solveEquation()
    }
}
