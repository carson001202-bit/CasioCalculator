import Foundation

/// All modes supported by the calculator, mirroring Casio fx-991EX ClassWiz
enum CalculatorMode: String, CaseIterable, Identifiable {
    case compute = "COMP"
    case complex = "CMPLX"
    case statistics = "STAT"
    case baseN = "BASE-N"
    case equation = "EQN"
    case matrix = "MATRIX"
    case vector = "VECTOR"
    case table = "TABLE"

    var id: String { rawValue }

    func displayName(lang: AppLanguage) -> String {
        switch self {
        case .compute: return L10n.text("Calculate", "科学计算", lang: lang)
        case .complex: return L10n.text("Complex", "复数", lang: lang)
        case .statistics: return L10n.text("Statistics", "统计回归", lang: lang)
        case .baseN: return L10n.text("Base-N", "进制转换", lang: lang)
        case .equation: return L10n.text("Equation", "解方程", lang: lang)
        case .matrix: return L10n.text("Matrix", "矩阵", lang: lang)
        case .vector: return L10n.text("Vector", "向量", lang: lang)
        case .table: return L10n.text("Table", "函数数表", lang: lang)
        }
    }

    var displayName: String {
        displayName(lang: .en)
    }

    var icon: String {
        switch self {
        case .compute: return "function"
        case .complex: return "number.circle"
        case .statistics: return "chart.bar"
        case .baseN: return "01.square"
        case .equation: return "equal.circle"
        case .matrix: return "square.grid.3x3"
        case .vector: return "arrow.up.right"
        case .table: return "tablecells"
        }
    }
}

/// Angle unit for trigonometric functions
enum AngleUnit: String, CaseIterable {
    case degree = "DEG"
    case radian = "RAD"
    case gradian = "GRA"

    var symbol: String { rawValue }
}

/// Number display format
enum DisplayFormat: String, CaseIterable {
    case normal = "NORM"
    case fix = "FIX"
    case scientific = "SCI"
    case engineering = "ENG"
}

/// Base for Base-N mode
enum NumberBase: String, CaseIterable {
    case decimal = "DEC"
    case hexadecimal = "HEX"
    case binary = "BIN"
    case octal = "OCT"

    var radix: Int {
        switch self {
        case .decimal: return 10
        case .hexadecimal: return 16
        case .binary: return 2
        case .octal: return 8
        }
    }
}

/// Statistics regression types
enum RegressionType: String, CaseIterable {
    case linear = "y=a+bx"
    case quadratic = "y=a+bx+cx²"
    case logarithmic = "y=a+b·ln(x)"
    case exponential = "y=a·e^(bx)"
    case abExponential = "y=a·b^x"
    case power = "y=a·x^b"
    case inverse = "y=a+b/x"
}

/// Equation types
enum EquationType: String, CaseIterable {
    case freeSolve = "Free Solve"
    case quadratic = "Quadratic"
    case cubic = "Cubic"
    case simultaneousLinear2 = "2-Unknown"
    case simultaneousLinear3 = "3-Unknown"

    func title(lang: AppLanguage) -> String {
        switch self {
        case .freeSolve: return L10n.text("Solver", "自由方程", lang: lang)
        case .quadratic: return L10n.text("Quadratic", "一元二次", lang: lang)
        case .cubic: return L10n.text("Cubic", "一元三次", lang: lang)
        case .simultaneousLinear2: return L10n.text("2-Var", "二元一次", lang: lang)
        case .simultaneousLinear3: return L10n.text("3-Var", "三元一次", lang: lang)
        }
    }
}
