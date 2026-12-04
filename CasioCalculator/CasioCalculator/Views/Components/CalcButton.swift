import SwiftUI

/// Theme matching native macOS Calculator dark aesthetic
struct CasioTheme {
    static let bodyColor = Color(red: 0.11, green: 0.11, blue: 0.12)
    static let panelSurface = Color.white.opacity(0.06)
    static let panelBorder = Color.white.opacity(0.10)

    // Native macOS Calculator 3-tier capsule palette
    static let scientificButton = Color(white: 0.22)
    static let scientificActive = Color(white: 0.42)
    static let utilityButton = Color(white: 0.37)
    static let numberButton = Color(white: 0.30)
    static let operatorOrange = Color(red: 1.0, green: 0.62, blue: 0.04)

    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.6)
    static let borderColor = Color.white.opacity(0.08)
    static let accentBlue = Color(red: 0.25, green: 0.60, blue: 1.0)
    static let shiftLabelColor = Color(red: 1.0, green: 0.62, blue: 0.04)
    static let alphaLabelColor = Color(red: 0.35, green: 0.72, blue: 1.0)
}

/// Custom button style with hover and press feedback matching macOS Calculator
struct MacCalcButtonStyle: ButtonStyle {
    let baseColor: Color
    let isHighlighted: Bool
    @State private var isHovered = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(
                Capsule()
                    .fill(
                        configuration.isPressed
                        ? baseColor.opacity(0.72)
                        : (isHovered || isHighlighted ? baseColor.opacity(1.25).blend(with: .white, amount: isHighlighted ? 0.18 : 0.10) : baseColor)
                    )
            )
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
            .onHover { hovering in
                isHovered = hovering
            }
    }
}

private extension Color {
    func blend(with other: Color, amount: Double) -> Color {
        self.opacity(1.0) // Keep clean appearance; overlay handled cleanly via brightness
    }
}

/// Native macOS-style capsule calculator button
struct CalcButton: View {
    let label: String
    let style: ButtonStyleKind
    let height: CGFloat
    let isActive: Bool
    let action: () -> Void

    enum ButtonStyleKind {
        case scientific
        case utility
        case number
        case `operator`
        case chip

        var bgColor: Color {
            switch self {
            case .scientific: return CasioTheme.scientificButton
            case .utility: return CasioTheme.utilityButton
            case .number: return CasioTheme.numberButton
            case .operator: return CasioTheme.operatorOrange
            case .chip: return Color.white.opacity(0.10)
            }
        }

        var fontWeight: Font.Weight {
            switch self {
            case .number, .operator: return .regular
            case .utility: return .medium
            case .scientific, .chip: return .regular
            }
        }
    }

    init(_ label: String,
         style: ButtonStyleKind = .number,
         height: CGFloat = 44,
         isActive: Bool = false,
         action: @escaping () -> Void) {
        self.label = label
        self.style = style
        self.height = height
        self.isActive = isActive
        self.action = action
    }

    /// Operator key carrying a word ("Solve", "A + B") instead of a single glyph
    private var isWordOperator: Bool {
        style == .operator && label.count > 1
    }

    private var fontSize: CGFloat {
        if style == .chip { return 11 }
        if style == .operator { return isWordOperator ? 14 : 21 }
        if style == .number && label.count == 1 { return 20 }
        if label.count >= 5 { return 12 }
        if label.count >= 3 { return 13 }
        return 15
    }

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: fontSize, weight: isWordOperator ? .medium : style.fontWeight, design: .default))
                .foregroundColor(isActive && style == .scientific ? .black : CasioTheme.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .frame(maxWidth: .infinity)
                .frame(height: height)
                .contentShape(Capsule())
        }
        .buttonStyle(MacCalcButtonStyle(
            baseColor: isActive ? Color(white: 0.78) : style.bgColor,
            isHighlighted: isActive
        ))
    }
}

/// Circular translucent macOS toolbar icon button (like sidebar / mode buttons in screenshot)
struct MacToolbarCircleButton: View {
    let systemName: String
    let isActive: Bool
    let action: () -> Void
    @State private var isHovered = false

    init(_ systemName: String, isActive: Bool = false, action: @escaping () -> Void) {
        self.systemName = systemName
        self.isActive = isActive
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(isActive ? CasioTheme.operatorOrange : .white.opacity(0.85))
                .frame(width: 28, height: 28)
                .background(
                    Circle()
                        .fill(isHovered || isActive ? Color.white.opacity(0.16) : Color.white.opacity(0.09))
                )
                .overlay(
                    Circle()
                        .stroke(Color.white.opacity(0.12), lineWidth: 0.5)
                )
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
    }
}
