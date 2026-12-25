import SwiftUI

/// Seamless dark macOS Calculator-style display area
struct DisplayView: View {
    @EnvironmentObject var calculator: CalculatorEngine

    var body: some View {
        VStack(alignment: .trailing, spacing: 2) {
            // Subtle expression + status row
            HStack(spacing: 6) {
                statusBadges

                Spacer(minLength: 8)

                ScrollView(.horizontal, showsIndicators: false) {
                    Text(calculator.expression.isEmpty ? " " : calculator.expression)
                        .font(.system(size: 16, weight: .regular, design: .default))
                        .foregroundColor(.white.opacity(0.55))
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .trailing)
            }
            .frame(height: 22)

            // Large native-style right-aligned result
            HStack {
                if let error = calculator.errorMessage {
                    Text(error)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(Color(red: 1.0, green: 0.42, blue: 0.38))
                        .lineLimit(1)
                } else if let hint = calculator.syntaxHint {
                    Text(hint)
                        .font(.system(size: 11, weight: .regular, design: .monospaced))
                        .foregroundColor(.white.opacity(0.45))
                        .lineLimit(1)
                }
                Spacer()
                Text(calculator.displayResult)
                    .font(.system(size: 42, weight: .light, design: .default))
                    .foregroundColor(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.35)
                    .textSelection(.enabled)
            }
            .frame(height: 50)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 4)
    }

    private var statusBadges: some View {
        HStack(spacing: 5) {
            if calculator.currentMode != .compute {
                badge(calculator.currentMode.rawValue, color: CasioTheme.operatorOrange)
            }
            if calculator.currentMode == .baseN {
                badge(calculator.numberBase.rawValue, color: CasioTheme.accentBlue)
            }
            if calculator.angleUnit != .degree {
                badge(calculator.angleUnit.symbol, color: .white.opacity(0.5))
            }
            if calculator.displayFormat != .normal {
                badge(calculator.displayFormat.rawValue, color: .white.opacity(0.5))
            }
            if calculator.isShiftActive {
                badge("2nd", color: CasioTheme.operatorOrange)
            }
            if calculator.isAlphaActive {
                badge("ALPHA", color: CasioTheme.accentBlue)
            }
            if calculator.pendingStore {
                badge("STO →", color: CasioTheme.operatorOrange)
            }
            if calculator.pendingRecall {
                badge("RCL →", color: CasioTheme.accentBlue)
            }
            if (calculator.variableMemories["M"] ?? 0) != 0 {
                badge("M", color: .white.opacity(0.55))
            }
            if calculator.isShowingFraction {
                badge("S⇔D", color: CasioTheme.accentBlue)
            }
            if calculator.isShowingDMS {
                badge("DMS", color: CasioTheme.accentBlue)
            }
        }
    }

    private func badge(_ text: String, color: Color) -> some View {
        Text(text)
            .font(.system(size: 10, weight: .semibold, design: .rounded))
            .foregroundColor(color)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(Capsule().fill(Color.white.opacity(0.08)))
    }
}
