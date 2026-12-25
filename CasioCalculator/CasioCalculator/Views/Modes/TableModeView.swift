import SwiftUI

/// Table mode workspace - generates f(x) value table cleanly
struct TableModeView: View {
    @EnvironmentObject var calculator: CalculatorEngine
    private var lang: AppLanguage { calculator.language }

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(L10n.text("f(x) Expression", "f(x) 表达式", lang: lang))
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.white.opacity(0.6))
                    TextField(L10n.text("e.g. X^2 + 2X - 1", "例如: X^2 + 2X - 1", lang: lang), text: $calculator.tableExpression)
                        .textFieldStyle(.plain)
                        .font(.system(size: 16, design: .monospaced))
                        .foregroundColor(.white)
                        .padding(10)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.black.opacity(0.35))
                                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.white.opacity(0.15), lineWidth: 1))
                        )
                        .onSubmit { calculator.generateTable() }
                }

                HStack(spacing: 10) {
                    rangeField(L10n.text("Start", "起点 Start", lang: lang), binding: tableStartBinding)
                    rangeField(L10n.text("End", "终点 End", lang: lang), binding: tableEndBinding)
                    rangeField(L10n.text("Step", "步长 Step", lang: lang), binding: tableStepBinding)
                }

                Button {
                    calculator.generateTable()
                } label: {
                    Text(L10n.text("Generate Table", "生成数表", lang: lang))
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 36)
                        .background(Capsule().fill(CasioTheme.operatorOrange))
                }
                .buttonStyle(.plain)

                // Generated value table fills the rest of the column
                valueTable
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .frame(maxWidth: .infinity)

            // Right: expression keypad (same layout conventions as Equation mode)
            tableKeypad
                .frame(width: 248)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }

    // MARK: - Generated Value Table

    private var valueTable: some View {
        VStack(spacing: 0) {
            HStack {
                Text("x").frame(maxWidth: .infinity)
                Divider().frame(height: 14).background(Color.white.opacity(0.15))
                Text("f(x)").frame(maxWidth: .infinity)
            }
            .font(.system(size: 12, weight: .bold, design: .monospaced))
            .foregroundColor(CasioTheme.operatorOrange)
            .padding(.vertical, 8)
            .background(Color.white.opacity(0.08))
            .clipShape(UnevenRoundedRectangle(topLeadingRadius: 12, topTrailingRadius: 12))

            if let error = calculator.errorMessage {
                Spacer()
                Text(error)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Color(red: 1.0, green: 0.42, blue: 0.38))
                    .padding(.horizontal, 10)
                Spacer()
            } else if calculator.tableResults.isEmpty {
                Spacer()
                Text(L10n.text("Enter an expression and click Generate Table", "输入函数并点击“生成数表”", lang: lang))
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.4))
                Spacer()
            } else {
                ScrollView {
                    VStack(spacing: 0) {
                        ForEach(0..<calculator.tableResults.count, id: \.self) { i in
                            HStack {
                                Text(CalcFormatter.format(calculator.tableResults[i].x, displayFormat: .normal))
                                    .frame(maxWidth: .infinity)
                                Divider().frame(height: 14).background(Color.white.opacity(0.08))
                                Text(CalcFormatter.format(calculator.tableResults[i].y, displayFormat: .normal))
                                    .frame(maxWidth: .infinity)
                            }
                            .font(.system(size: 13, design: .monospaced))
                            .foregroundColor(.white)
                            .padding(.vertical, 5)
                            .background(i % 2 == 0 ? Color.clear : Color.white.opacity(0.03))
                        }
                    }
                }
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(CasioTheme.panelSurface)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(CasioTheme.panelBorder, lineWidth: 0.8))
        )
    }

    // MARK: - Expression Keypad (inserts into the f(x) field)

    private var tableKeypad: some View {
        VStack(spacing: 6) {
            HStack(spacing: 6) {
                CalcButton("x", style: .scientific, height: 38) { insertText("x") }
                CalcButton("^", style: .scientific, height: 38) { insertText("^") }
                CalcButton("(", style: .scientific, height: 38) { insertText("(") }
                CalcButton("⌫", style: .utility, height: 38) { backspace() }
            }
            HStack(spacing: 6) {
                CalcButton(")", style: .scientific, height: 38) { insertText(")") }
                CalcButton("√", style: .scientific, height: 38) { insertText("sqrt(") }
                CalcButton("x²", style: .scientific, height: 38) { insertText("^2") }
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
                CalcButton("log", style: .scientific, height: 42) { insertText("log(") }
            }
            HStack(spacing: 6) {
                CalcButton("ln", style: .scientific, height: 42) { insertText("ln(") }
                CalcButton("eˣ", style: .scientific, height: 42) { insertText("exp(") }
                CalcButton("abs", style: .scientific, height: 42) { insertText("abs(") }
                CalcButton(L10n.text("Generate", "生成", lang: lang), style: .operator, height: 42) { calculator.generateTable() }
            }
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(CasioTheme.panelSurface)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(CasioTheme.panelBorder, lineWidth: 0.8))
        )
    }

    private func insertText(_ text: String) {
        calculator.tableExpression += text
    }

    private func backspace() {
        if !calculator.tableExpression.isEmpty {
            calculator.tableExpression.removeLast()
        }
    }

    private func rangeField(_ title: String, binding: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.system(size: 10))
                .foregroundColor(.white.opacity(0.55))
            TextField("0", text: binding)
                .textFieldStyle(.plain)
                .font(.system(size: 13, design: .monospaced))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.vertical, 7)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 6).fill(Color.black.opacity(0.35)))
        }
    }

    private var tableStartBinding: Binding<String> {
        Binding(
            get: { CalcFormatter.format(calculator.tableStart, displayFormat: .normal) },
            set: { calculator.tableStart = Double($0) ?? 0 }
        )
    }

    private var tableEndBinding: Binding<String> {
        Binding(
            get: { CalcFormatter.format(calculator.tableEnd, displayFormat: .normal) },
            set: { calculator.tableEnd = Double($0) ?? 10 }
        )
    }

    private var tableStepBinding: Binding<String> {
        Binding(
            get: { CalcFormatter.format(calculator.tableStep, displayFormat: .normal) },
            set: { calculator.tableStep = Double($0) ?? 1 }
        )
    }
}
