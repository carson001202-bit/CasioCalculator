import SwiftUI

/// Vector mode workspace (VctA, VctB, VctC in 2D/3D + dot/cross/angle/magnitude)
struct VectorModeView: View {
    @EnvironmentObject var calculator: CalculatorEngine
    @State private var selectedVector = 0
    private let names = ["VctA", "VctB", "VctC"]
    private var lang: AppLanguage { calculator.language }

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 10) {
                    Picker("", selection: $selectedVector) {
                        ForEach(0..<3, id: \.self) { idx in
                            Text(names[idx]).tag(idx)
                        }
                    }
                    .pickerStyle(.segmented)

                    Picker("", selection: Binding(
                        get: { calculator.vectorDimensions[selectedVector] },
                        set: { calculator.resizeVector(selectedVector, dim: $0) }
                    )) {
                        Text("2D").tag(2)
                        Text("3D").tag(3)
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 96)
                }

                let dim = calculator.vectorDimensions[selectedVector]
                HStack(spacing: 10) {
                    ForEach(0..<dim, id: \.self) { idx in
                        VStack(alignment: .leading, spacing: 3) {
                            Text(["x", "y", "z"][idx])
                                .font(.system(size: 11, design: .monospaced))
                                .foregroundColor(.white.opacity(0.6))
                            TextField("0", text: coordBinding(idx))
                                .textFieldStyle(.plain)
                                .font(.system(size: 15, design: .monospaced))
                                .foregroundColor(.white)
                                .multilineTextAlignment(.center)
                                .padding(.vertical, 8)
                                .frame(maxWidth: .infinity)
                                .background(
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(Color.black.opacity(0.35))
                                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.white.opacity(0.14), lineWidth: 1))
                                )
                        }
                    }
                }
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(CasioTheme.panelSurface)
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(CasioTheme.panelBorder, lineWidth: 0.8))
                )

                if !calculator.vectorResultText.isEmpty {
                    Text(calculator.vectorResultText)
                        .font(.system(size: 15, weight: .medium, design: .monospaced))
                        .foregroundColor(.white)
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color.white.opacity(0.08))
                                .overlay(RoundedRectangle(cornerRadius: 10).stroke(CasioTheme.operatorOrange.opacity(0.35), lineWidth: 0.8))
                        )
                        .textSelection(.enabled)
                }

                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity)

            VStack(alignment: .leading, spacing: 8) {
                Text(L10n.text("Vector Operations", "向量运算", lang: lang))
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white.opacity(0.7))

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 7) {
                    CalcButton("A + B", style: .operator, height: 40) {
                        calculator.vectorResultText = VectorMath.add(calculator.vectors[0], calculator.vectors[1]).map(formatVec) ?? L10n.text("Dimension Error", "维度不匹配", lang: lang)
                    }
                    CalcButton("A − B", style: .operator, height: 40) {
                        calculator.vectorResultText = VectorMath.subtract(calculator.vectors[0], calculator.vectors[1]).map(formatVec) ?? L10n.text("Dimension Error", "维度不匹配", lang: lang)
                    }
                    CalcButton("A · B", style: .scientific, height: 40) {
                        if let d = VectorMath.dot(calculator.vectors[0], calculator.vectors[1]) {
                            calculator.vectorResultText = "A · B = \(CalcFormatter.format(d, displayFormat: .normal))"
                        } else { calculator.vectorResultText = L10n.text("Dimension Error", "维度不匹配", lang: lang) }
                    }
                    CalcButton("A × B", style: .scientific, height: 40) {
                        calculator.vectorResultText = VectorMath.cross(calculator.vectors[0], calculator.vectors[1]).map(formatVec) ?? L10n.text("3D vectors only", "仅支持 3D 向量", lang: lang)
                    }
                    CalcButton("|\(names[selectedVector])|", style: .scientific, height: 40) {
                        let m = VectorMath.magnitude(calculator.vectors[selectedVector])
                        calculator.vectorResultText = "|\(names[selectedVector])| = \(CalcFormatter.format(m, displayFormat: .normal))"
                    }
                    CalcButton("∠(A, B)", style: .scientific, height: 40) {
                        if let ang = VectorMath.angle(calculator.vectors[0], calculator.vectors[1], unit: calculator.angleUnit) {
                            calculator.vectorResultText = "θ = \(CalcFormatter.format(ang, displayFormat: .normal)) \(calculator.angleUnit.symbol)"
                        } else { calculator.vectorResultText = L10n.text("Math Error", "无法计算", lang: lang) }
                    }
                }
                Spacer(minLength: 0)
            }
            .frame(width: 240)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }

    private func formatVec(_ v: [Double]) -> String {
        "[ " + v.map { CalcFormatter.format($0, displayFormat: .normal) }.joined(separator: ", ") + " ]"
    }

    private func coordBinding(_ index: Int) -> Binding<String> {
        Binding(
            get: {
                guard selectedVector < calculator.vectors.count,
                      index < calculator.vectors[selectedVector].count else { return "0" }
                return CalcFormatter.format(calculator.vectors[selectedVector][index], displayFormat: .normal)
            },
            set: { val in
                if let num = Double(val),
                   selectedVector < calculator.vectors.count,
                   index < calculator.vectors[selectedVector].count {
                    calculator.vectors[selectedVector][index] = num
                }
            }
        )
    }
}
