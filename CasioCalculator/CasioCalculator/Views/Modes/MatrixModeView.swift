import SwiftUI

/// Matrix mode workspace (MatA, MatB, MatC up to 4x4 + operations)
struct MatrixModeView: View {
    @EnvironmentObject var calculator: CalculatorEngine
    @State private var selectedMatrix = 0
    @State private var cellStrings: [[String]] = Array(repeating: Array(repeating: "0", count: 4), count: 4)
    private let names = ["MatA", "MatB", "MatC"]
    private var lang: AppLanguage { calculator.language }

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            // Left: Matrix editor
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 10) {
                    Picker("", selection: $selectedMatrix) {
                        ForEach(0..<3, id: \.self) { idx in
                            Text(names[idx]).tag(idx)
                        }
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: selectedMatrix) { syncFromModel() }

                    Stepper("\(L10n.text("R", "行", lang: lang)) \(calculator.matrixSizes[selectedMatrix].rows)",
                            value: Binding(
                                get: { calculator.matrixSizes[selectedMatrix].rows },
                                set: {
                                    commitAllCells()
                                    calculator.resizeMatrix(selectedMatrix, rows: $0, cols: calculator.matrixSizes[selectedMatrix].cols)
                                    syncFromModel()
                                }
                            ),
                            in: 1...4)
                    .font(.system(size: 11))
                    .foregroundColor(.white)

                    Stepper("\(L10n.text("C", "列", lang: lang)) \(calculator.matrixSizes[selectedMatrix].cols)",
                            value: Binding(
                                get: { calculator.matrixSizes[selectedMatrix].cols },
                                set: {
                                    commitAllCells()
                                    calculator.resizeMatrix(selectedMatrix, rows: calculator.matrixSizes[selectedMatrix].rows, cols: $0)
                                    syncFromModel()
                                }
                            ),
                            in: 1...4)
                    .font(.system(size: 11))
                    .foregroundColor(.white)
                }

                let rows = calculator.matrixSizes[selectedMatrix].rows
                let cols = calculator.matrixSizes[selectedMatrix].cols
                VStack(spacing: 6) {
                    ForEach(0..<rows, id: \.self) { r in
                        HStack(spacing: 6) {
                            ForEach(0..<cols, id: \.self) { c in
                                TextField("0", text: cellBinding(row: r, col: c))
                                    .textFieldStyle(.plain)
                                    .font(.system(size: 14, design: .monospaced))
                                    .foregroundColor(.white)
                                    .multilineTextAlignment(.center)
                                    .padding(.vertical, 7)
                                    .frame(maxWidth: .infinity)
                                    .background(
                                        RoundedRectangle(cornerRadius: 6)
                                            .fill(Color.black.opacity(0.35))
                                            .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.white.opacity(0.14), lineWidth: 1))
                                    )
                            }
                        }
                    }
                }
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(CasioTheme.panelSurface)
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(CasioTheme.panelBorder, lineWidth: 0.8))
                )

                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity)

            // Right: Matrix Operations & Result
            VStack(alignment: .leading, spacing: 10) {
                Text(L10n.text("Matrix Operations", "矩阵运算", lang: lang))
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white.opacity(0.7))

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 7) {
                    opButton("A + B") {
                        commitAllCells()
                        calculator.matrixResultText = MatrixMath.add(calculator.matrices[0], calculator.matrices[1]).map(calculator.formatMatrix) ?? L10n.text("Dimension Error", "维度不匹配", lang: lang)
                    }
                    opButton("A − B") {
                        commitAllCells()
                        calculator.matrixResultText = MatrixMath.subtract(calculator.matrices[0], calculator.matrices[1]).map(calculator.formatMatrix) ?? L10n.text("Dimension Error", "维度不匹配", lang: lang)
                    }
                    opButton("A × B") {
                        commitAllCells()
                        calculator.matrixResultText = MatrixMath.multiply(calculator.matrices[0], calculator.matrices[1]).map(calculator.formatMatrix) ?? L10n.text("Dimension Error", "维度不匹配", lang: lang)
                    }
                    opButton("det(\(names[selectedMatrix]))") {
                        commitAllCells()
                        if let d = MatrixMath.determinant(calculator.matrices[selectedMatrix]) {
                            calculator.matrixResultText = "det = \(CalcFormatter.format(d, displayFormat: .normal))"
                        } else {
                            calculator.matrixResultText = L10n.text("Square matrix required", "需为方阵", lang: lang)
                        }
                    }
                    opButton("\(names[selectedMatrix])⁻¹") {
                        commitAllCells()
                        calculator.matrixResultText = MatrixMath.inverse(calculator.matrices[selectedMatrix]).map(calculator.formatMatrix) ?? L10n.text("Singular / Not square", "不可逆 / 非方阵", lang: lang)
                    }
                    opButton("\(names[selectedMatrix])ᵀ") {
                        commitAllCells()
                        calculator.matrixResultText = calculator.formatMatrix(MatrixMath.transpose(calculator.matrices[selectedMatrix]))
                    }
                }

                if !calculator.matrixResultText.isEmpty {
                    FittingScrollView {
                        Text(calculator.matrixResultText)
                            .font(.system(size: 13, design: .monospaced))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .textSelection(.enabled)
                    }
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.white.opacity(0.08))
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(CasioTheme.operatorOrange.opacity(0.35), lineWidth: 0.8))
                    )
                }

                Spacer(minLength: 0)
            }
            .frame(width: 280)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .onAppear { syncFromModel() }
    }

    private func opButton(_ title: String, action: @escaping () -> Void) -> some View {
        CalcButton(title, style: .operator, height: 36, action: action)
    }

    private func syncFromModel() {
        let rows = calculator.matrixSizes[selectedMatrix].rows
        let cols = calculator.matrixSizes[selectedMatrix].cols
        for r in 0..<rows {
            for c in 0..<cols {
                cellStrings[r][c] = CalcFormatter.format(calculator.matrices[selectedMatrix][r][c], displayFormat: .normal)
            }
        }
    }

    private func commitAllCells() {
        let parser = ExpressionParser(angleUnit: calculator.angleUnit)
        let rows = calculator.matrixSizes[selectedMatrix].rows
        let cols = calculator.matrixSizes[selectedMatrix].cols
        for r in 0..<rows {
            for c in 0..<cols {
                let raw = cellStrings[r][c].trimmingCharacters(in: .whitespaces)
                if raw.isEmpty {
                    calculator.matrices[selectedMatrix][r][c] = 0
                } else if let direct = Double(raw) {
                    calculator.matrices[selectedMatrix][r][c] = direct
                } else {
                    let val = parser.evaluate(raw)
                    if val.isFinite {
                        calculator.matrices[selectedMatrix][r][c] = val
                    }
                }
            }
        }
    }

    private func cellBinding(row: Int, col: Int) -> Binding<String> {
        Binding(
            get: { cellStrings[row][col] },
            set: { val in
                cellStrings[row][col] = val
                let trimmed = val.trimmingCharacters(in: .whitespaces)
                if trimmed.isEmpty {
                    calculator.matrices[selectedMatrix][row][col] = 0
                } else if let num = Double(trimmed) {
                    calculator.matrices[selectedMatrix][row][col] = num
                } else {
                    let parsed = ExpressionParser(angleUnit: calculator.angleUnit).evaluate(trimmed)
                    if parsed.isFinite {
                        calculator.matrices[selectedMatrix][row][col] = parsed
                    }
                }
            }
        )
    }
}
