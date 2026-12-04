import SwiftUI

/// Statistics & Regression workspace
struct StatisticsModeView: View {
    @EnvironmentObject var calculator: CalculatorEngine
    @State private var xInput = ""
    @State private var yInput = ""
    @State private var showPairedData = false
    private var lang: AppLanguage { calculator.language }

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            // Left: Data entry & data points
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Toggle(L10n.text("Paired Data (x, y)", "双变量回归 (x, y)", lang: lang), isOn: $showPairedData)
                        .toggleStyle(.switch)
                        .foregroundColor(.white)
                        .font(.system(size: 12))

                    Spacer()

                    if showPairedData {
                        Picker("", selection: $calculator.regressionType) {
                            ForEach(RegressionType.allCases, id: \.self) { type in
                                Text(type.rawValue).tag(type)
                            }
                        }
                        .frame(width: 150)
                        .onChange(of: calculator.regressionType) {
                            calculator.calculateStatistics()
                        }
                    }
                }

                HStack(spacing: 8) {
                    TextField(L10n.text("x value", "x 值", lang: lang), text: $xInput)
                        .textFieldStyle(.plain)
                        .font(.system(size: 14, design: .monospaced))
                        .foregroundColor(.white)
                        .padding(8)
                        .background(RoundedRectangle(cornerRadius: 8).fill(Color.black.opacity(0.35)))
                        .onSubmit { addPoint() }

                    if showPairedData {
                        TextField(L10n.text("y value", "y 值", lang: lang), text: $yInput)
                            .textFieldStyle(.plain)
                            .font(.system(size: 14, design: .monospaced))
                            .foregroundColor(.white)
                            .padding(8)
                            .background(RoundedRectangle(cornerRadius: 8).fill(Color.black.opacity(0.35)))
                            .onSubmit { addPoint() }
                    }

                    Button(L10n.text("Add", "添加", lang: lang)) { addPoint() }
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(CasioTheme.operatorOrange))
                        .buttonStyle(.plain)

                    if !calculator.statDataX.isEmpty {
                        Button(L10n.text("Clear", "清空", lang: lang)) { calculator.clearStatData() }
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.8))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Capsule().fill(CasioTheme.utilityButton))
                            .buttonStyle(.plain)
                    }
                }

                // Data table
                Group {
                    if calculator.statDataX.isEmpty {
                        Text(L10n.text("No data yet. Enter a value above and press Add.", "暂无数据，请在上方输入数值后点击“添加”", lang: lang))
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.45))
                            .multilineTextAlignment(.center)
                            .padding(12)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        FittingScrollView {
                            VStack(spacing: 4) {
                                ForEach(0..<calculator.statDataX.count, id: \.self) { i in
                                    HStack {
                                        Text("#\(i + 1)")
                                            .font(.system(size: 11, design: .monospaced))
                                            .foregroundColor(.white.opacity(0.45))
                                            .frame(width: 30, alignment: .leading)
                                        Text("x = \(CalcFormatter.format(calculator.statDataX[i], displayFormat: .normal))")
                                            .font(.system(size: 12, design: .monospaced))
                                            .foregroundColor(.white)
                                        if showPairedData && i < calculator.statDataY.count {
                                            Text("y = \(CalcFormatter.format(calculator.statDataY[i], displayFormat: .normal))")
                                                .font(.system(size: 12, design: .monospaced))
                                                .foregroundColor(CasioTheme.operatorOrange)
                                        }
                                        Spacer()
                                    }
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(RoundedRectangle(cornerRadius: 6).fill(Color.white.opacity(0.05)))
                                }
                            }
                        }
                    }
                }
                .padding(8)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(CasioTheme.panelSurface)
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(CasioTheme.panelBorder, lineWidth: 0.8))
                )
            }
            .frame(maxWidth: .infinity)

            // Right: Statistical results
            VStack(alignment: .leading, spacing: 8) {
                Text(L10n.text("Results", "统计结果", lang: lang))
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(CasioTheme.operatorOrange)

                if calculator.statResults.isEmpty {
                    Text(L10n.text("Add data points to compute mean, std dev, and regression parameters.", "添加数据后将自动计算均值、标准差及回归参数", lang: lang))
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.45))
                        .padding(12)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                        .background(RoundedRectangle(cornerRadius: 12).fill(CasioTheme.panelSurface))
                } else {
                    FittingScrollView {
                        VStack(spacing: 5) {
                            ForEach(calculator.statResults.sorted(by: { $0.key < $1.key }), id: \.key) { key, value in
                                HStack {
                                    Text(key)
                                        .font(.system(size: 12, weight: .semibold, design: .monospaced))
                                        .foregroundColor(.white.opacity(0.65))
                                    Spacer()
                                    Text(CalcFormatter.format(value, displayFormat: .normal))
                                        .font(.system(size: 13, design: .monospaced))
                                        .foregroundColor(.white)
                                        .textSelection(.enabled)
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(RoundedRectangle(cornerRadius: 6).fill(Color.white.opacity(0.06)))
                            }
                        }
                    }
                }
            }
            .frame(width: 260)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }

    private func addPoint() {
        guard let x = Double(xInput) else { return }
        let y = showPairedData ? Double(yInput) : nil
        calculator.addStatData(x: x, y: y)
        xInput = ""
        yInput = ""
    }
}
