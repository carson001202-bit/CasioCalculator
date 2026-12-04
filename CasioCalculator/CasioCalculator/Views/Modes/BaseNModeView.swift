import SwiftUI

/// Compact Base-N bar (DEC, HEX, BIN, OCT + bitwise operators) fitting cleanly above keypad
struct BaseNModeView: View {
    @EnvironmentObject var calculator: CalculatorEngine

    var body: some View {
        VStack(spacing: 6) {
            // Base selector + live 4-radix readout side by side
            HStack(spacing: 6) {
                ForEach(NumberBase.allCases, id: \.self) { base in
                    let selected = calculator.numberBase == base
                    Button {
                        calculator.switchNumberBase(base)
                    } label: {
                        HStack(spacing: 6) {
                            Text(base.rawValue)
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .foregroundColor(selected ? CasioTheme.operatorOrange : .white.opacity(0.6))
                            Spacer(minLength: 2)
                            Text(CalcFormatter.formatBaseN(calculator.lastBaseNResult, base: base))
                                .font(.system(size: 11, design: .monospaced))
                                .foregroundColor(.white)
                                .lineLimit(1)
                                .minimumScaleFactor(0.5)
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 5)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(selected ? CasioTheme.operatorOrange.opacity(0.18) : Color.white.opacity(0.06))
                                .overlay(RoundedRectangle(cornerRadius: 8).stroke(selected ? CasioTheme.operatorOrange.opacity(0.6) : Color.clear, lineWidth: 1))
                        )
                    }
                    .buttonStyle(.plain)
                }
            }

            // Bitwise & Hex A-F strip
            HStack(spacing: 5) {
                ForEach(["AND", "OR", "XOR", "NOT"], id: \.self) { op in
                    CalcButton(op, style: .chip, height: 28) {
                        calculator.appendToExpression(op == "NOT" ? "NOT " : " \(op) ")
                    }
                }
                if calculator.numberBase == .hexadecimal {
                    ForEach(["A", "B", "C", "D", "E", "F"], id: \.self) { hex in
                        CalcButton(hex, style: .scientific, height: 28) {
                            calculator.appendToExpression(hex)
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 14)
    }
}
