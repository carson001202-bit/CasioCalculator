import SwiftUI

/// Native macOS-style popover menu for switching Casio modes, display format, and language
struct ModeMenuView: View {
    @EnvironmentObject var calculator: CalculatorEngine
    @Binding var isPresented: Bool

    private var lang: AppLanguage { calculator.language }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(L10n.text("Mode", "计算模式", lang: lang))
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white.opacity(0.65))
                Spacer()
                Text("v\(L10n.appVersion)")
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .foregroundColor(CasioTheme.operatorOrange.opacity(0.9))
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Capsule().fill(CasioTheme.operatorOrange.opacity(0.14)))
            }
            .padding(.horizontal, 2)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 6) {
                ForEach(CalculatorMode.allCases) { mode in
                    let selected = calculator.currentMode == mode
                    Button {
                        calculator.setMode(mode)
                        isPresented = false
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: mode.icon)
                                .font(.system(size: 13))
                                .foregroundColor(selected ? CasioTheme.operatorOrange : .white.opacity(0.8))
                                .frame(width: 18)
                            VStack(alignment: .leading, spacing: 1) {
                                Text(mode.displayName(lang: lang))
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundColor(.white)
                                Text(mode.rawValue)
                                    .font(.system(size: 9, design: .monospaced))
                                    .foregroundColor(.white.opacity(0.45))
                            }
                            Spacer()
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 7)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(selected ? CasioTheme.operatorOrange.opacity(0.20) : Color.white.opacity(0.06))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(selected ? CasioTheme.operatorOrange.opacity(0.6) : Color.clear, lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }

            Divider().background(Color.white.opacity(0.1))

            HStack {
                Text(L10n.text("Angle", "角度制", lang: lang))
                    .font(.system(size: 11))
                    .foregroundColor(.white.opacity(0.6))
                Spacer()
                Picker("", selection: $calculator.angleUnit) {
                    ForEach(AngleUnit.allCases, id: \.self) { unit in
                        Text(unit.rawValue).tag(unit)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 160)
            }

            HStack {
                Text(L10n.text("Format", "格式", lang: lang))
                    .font(.system(size: 11))
                    .foregroundColor(.white.opacity(0.6))
                Spacer()
                Picker("", selection: $calculator.displayFormat) {
                    ForEach(DisplayFormat.allCases, id: \.self) { fmt in
                        Text(fmt.rawValue).tag(fmt)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 190)
            }

            HStack {
                Text(L10n.text("Language", "语言", lang: lang))
                    .font(.system(size: 11))
                    .foregroundColor(.white.opacity(0.6))
                Spacer()
                Picker("", selection: $calculator.language) {
                    ForEach(AppLanguage.allCases, id: \.self) { l in
                        Text(l.rawValue).tag(l)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 120)
            }
        }
        .padding(14)
        .frame(width: 300)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(red: 0.16, green: 0.16, blue: 0.18))
                .shadow(color: .black.opacity(0.55), radius: 16, y: 6)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.white.opacity(0.12), lineWidth: 0.8)
        )
    }
}
