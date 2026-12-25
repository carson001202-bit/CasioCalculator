import Foundation
import Combine

/// Central calculator engine: manages state, expression input, history, and all modes
class CalculatorEngine: ObservableObject {

    // MARK: - Display State
    @Published var expression: String = ""
    @Published var displayResult: String = "0"
    @Published var errorMessage: String? = nil

    // Display representation toggles (S⇔D, DMS, Complex Polar, ENG shift)
    @Published var lastNumericResult: Double? = nil
    @Published var lastComplexResult: ComplexNumber? = nil
    @Published var lastBaseNResult: Int32 = 0
    @Published var isShowingFraction: Bool = false
    @Published var isShowingDMS: Bool = false
    @Published var isComplexPolar: Bool = false
    @Published var engShiftSteps: Int = 0
    @Published var justEvaluated: Bool = false

    // MARK: - Settings
    @Published var language: AppLanguage = AppLanguage.defaultFromBundle
    @Published var currentMode: CalculatorMode = .compute
    @Published var angleUnit: AngleUnit = .degree
    @Published var displayFormat: DisplayFormat = .normal
    @Published var fixedDigits: Int = 4
    @Published var numberBase: NumberBase = .decimal
    @Published var isShiftActive: Bool = false
    @Published var isAlphaActive: Bool = false
    @Published var isHyperbolicActive: Bool = false
    @Published var pendingStore: Bool = false
    @Published var pendingRecall: Bool = false

    // MARK: - Memory
    @Published var ansMemory: Double = 0
    @Published var variableMemories: [String: Double] = [
        "A": 0, "B": 0, "C": 0, "D": 0, "E": 0, "F": 0,
        "X": 0, "Y": 0, "M": 0
    ]

    // MARK: - History
    @Published var history: [(expression: String, result: String)] = []
    @Published var historyIndex: Int = -1

    // MARK: - Equation mode
    @Published var equationType: EquationType = .freeSolve
    @Published var freeEquationInput: String = ""
    @Published var equationCoefficients: [Double] = Array(repeating: 0, count: 12)
    @Published var equationResults: [String] = []

    // MARK: - Statistics mode
    @Published var regressionType: RegressionType = .linear
    @Published var statDataX: [Double] = []
    @Published var statDataY: [Double] = []
    @Published var statResults: [String: Double] = [:]

    // MARK: - Matrix mode (MatA, MatB, MatC up to 4x4)
    @Published var matrixSizes: [(rows: Int, cols: Int)] = [(2, 2), (2, 2), (2, 2)]
    @Published var matrices: [[[Double]]] = [
        [[1, 0], [0, 1]],
        [[1, 0], [0, 1]],
        [[0, 0], [0, 0]]
    ]
    @Published var matrixResultText: String = ""

    // MARK: - Vector mode (VctA, VctB, VctC, 2D or 3D)
    @Published var vectorDimensions: [Int] = [3, 3, 3]
    @Published var vectors: [[Double]] = [
        [1, 0, 0],
        [0, 1, 0],
        [0, 0, 0]
    ]
    @Published var vectorResultText: String = ""

    // MARK: - Table mode
    @Published var tableExpression: String = ""
    @Published var tableStart: Double = 0
    @Published var tableEnd: Double = 10
    @Published var tableStep: Double = 1
    @Published var tableResults: [(x: Double, y: Double)] = []

    // MARK: - Parser

    private var parser: ExpressionParser {
        ExpressionParser(angleUnit: angleUnit, variables: variableMemories, ansMemory: ansMemory)
    }

    // MARK: - Input Methods

    var syntaxHint: String? {
        if expression.hasSuffix("∫(") || (expression.contains("∫(") && !expression.hasSuffix(")")) {
            return L10n.text("Syntax: ∫(expr, a, b) using X", "格式: ∫(表达式, 下限, 上限) 变量用 X", lang: language)
        }
        if expression.hasSuffix("d/dx(") || (expression.contains("d/dx(") && !expression.hasSuffix(")")) {
            return L10n.text("Syntax: d/dx(expr, x₀) using X", "格式: d/dx(表达式, 求导点) 变量用 X", lang: language)
        }
        if expression.hasSuffix("logBase(") {
            return L10n.text("Syntax: logBase(base, x)", "格式: logBase(底数, 真数)", lang: language)
        }
        if expression.hasSuffix("nthRoot(") {
            return L10n.text("Syntax: nthRoot(n, x)", "格式: nthRoot(根指数n, 被开方数x)", lang: language)
        }
        if expression.hasSuffix("gcd(") || expression.hasSuffix("lcm(") || expression.hasSuffix("ranInt(") {
            return L10n.text("Syntax: func(a, b)", "格式: 函数(a, b)", lang: language)
        }
        return nil
    }

    func appendToExpression(_ text: String) {
        errorMessage = nil
        if (pendingStore || pendingRecall) && variableMemories.keys.contains(text) {
            if pendingStore {
                storeToMemory(text)
                pendingStore = false
            } else {
                recallMemory(text)
                pendingRecall = false
            }
            return
        }
        pendingStore = false
        pendingRecall = false
        if justEvaluated {
            expression = ""
            justEvaluated = false
        }
        if currentMode == .baseN && !isValidBaseNInput(text) {
            errorMessage = L10n.text("Invalid digit for \(numberBase.rawValue)", "\(numberBase.rawValue) 模式下无效数字", lang: language)
            return
        }
        expression += text
    }

    private func isValidBaseNInput(_ text: String) -> Bool {
        let allowedChars: Set<Character>
        switch numberBase {
        case .binary: allowedChars = Set("01() ")
        case .octal: allowedChars = Set("01234567() ")
        case .decimal: allowedChars = Set("0123456789() ")
        case .hexadecimal: allowedChars = Set("0123456789ABCDEFabcdef() ")
        }
        if text.contains("AND") || text.contains("OR") || text.contains("XOR") || text.contains("NOT") {
            return true
        }
        return text.allSatisfy { allowedChars.contains($0) }
    }

    func insertFunction(_ name: String) {
        errorMessage = nil
        pendingStore = false
        pendingRecall = false
        if justEvaluated {
            expression = ""
            justEvaluated = false
        }
        expression += "\(name)("
    }

    func appendOperator(_ op: String) {
        errorMessage = nil
        pendingStore = false
        pendingRecall = false
        if justEvaluated {
            justEvaluated = false
            switch currentMode {
            case .baseN:
                expression = CalcFormatter.formatBaseN(lastBaseNResult, base: numberBase) + op
                return
            case .complex:
                if !expression.isEmpty {
                    expression = "(\(expression))" + op
                    return
                }
            default:
                if lastNumericResult != nil {
                    expression = "Ans" + op
                    return
                }
            }
        }
        let trimmed = expression.trimmingCharacters(in: .whitespaces)
        if let last = trimmed.last, "+−×÷^".contains(last), "+−×÷^".contains(op) {
            expression = String(trimmed.dropLast()) + op
        } else {
            expression += op
        }
    }

    func appendPostfix(_ suffix: String) {
        errorMessage = nil
        pendingStore = false
        pendingRecall = false
        if justEvaluated {
            justEvaluated = false
            if currentMode == .complex && !expression.isEmpty {
                expression = "(\(expression))" + suffix
            } else if lastNumericResult != nil {
                expression = "Ans" + suffix
            }
            return
        }
        expression += suffix
    }

    func backspace() {
        justEvaluated = false
        errorMessage = nil
        if !expression.isEmpty {
            expression.removeLast()
        }
    }

    func clearExpression() {
        expression = ""
        displayResult = "0"
        errorMessage = nil
        lastNumericResult = nil
        lastComplexResult = nil
        isShowingFraction = false
        isShowingDMS = false
        engShiftSteps = 0
        justEvaluated = false
    }

    func allClear() {
        clearExpression()
        isShiftActive = false
        isAlphaActive = false
        isHyperbolicActive = false
        pendingStore = false
        pendingRecall = false
    }

    // MARK: - Evaluation

    func evaluate() {
        errorMessage = nil
        isShowingFraction = false
        isShowingDMS = false
        engShiftSteps = 0

        switch currentMode {
        case .compute:
            guard !expression.isEmpty else { return }
            evaluateExpression()
        case .complex:
            guard !expression.isEmpty else { return }
            evaluateComplexExpression()
        case .baseN:
            guard !expression.isEmpty else { return }
            evaluateBaseN()
        case .equation:
            solveEquation()
        case .statistics:
            calculateStatistics()
        case .table:
            generateTable()
        case .matrix, .vector:
            break
        }

        isShiftActive = false
        isAlphaActive = false
        isHyperbolicActive = false
        pendingStore = false
        pendingRecall = false
    }

    private func evaluateExpression() {
        let result = parser.evaluate(expression)

        if result.isNaN || result.isInfinite {
            errorMessage = "Math ERROR"
            displayResult = "Math ERROR"
            lastNumericResult = nil
            justEvaluated = false
        } else {
            ansMemory = result
            lastNumericResult = result
            displayResult = CalcFormatter.format(result, displayFormat: displayFormat, fixedDigits: fixedDigits)
            recordHistory(expression: expression, result: displayResult)
            justEvaluated = true
        }
    }

    private func evaluateComplexExpression() {
        let z = parser.evaluateComplex(expression)
        if z.real.isNaN || z.imag.isNaN {
            errorMessage = "Math ERROR"
            displayResult = "Math ERROR"
            lastComplexResult = nil
            justEvaluated = false
        } else {
            lastComplexResult = z
            if z.isReal { ansMemory = z.real }
            displayResult = z.formatted(polar: isComplexPolar, angleUnit: angleUnit, displayFormat: displayFormat, fixedDigits: fixedDigits)
            recordHistory(expression: expression, result: displayResult)
            justEvaluated = true
        }
    }

    private func evaluateBaseN() {
        guard let result = parser.evaluateBaseN(expression, base: numberBase) else {
            errorMessage = "Syntax ERROR"
            displayResult = "Syntax ERROR"
            justEvaluated = false
            return
        }
        lastBaseNResult = result
        ansMemory = Double(result)
        displayResult = CalcFormatter.formatBaseN(result, base: numberBase)
        recordHistory(expression: expression, result: displayResult)
        justEvaluated = true
    }

    func switchNumberBase(_ newBase: NumberBase) {
        if !expression.isEmpty, let val = parser.evaluateBaseN(expression, base: numberBase) {
            lastBaseNResult = val
            displayResult = CalcFormatter.formatBaseN(val, base: newBase)
        } else {
            displayResult = CalcFormatter.formatBaseN(lastBaseNResult, base: newBase)
        }
        numberBase = newBase
    }

    private func recordHistory(expression: String, result: String) {
        history.append((expression: expression, result: result))
        if history.count > 50 { history.removeFirst() }
        historyIndex = -1
    }

    // MARK: - Display Conversions (S⇔D, DMS, ENG, Polar)

    func toggleFractionDisplay() {
        if currentMode == .complex, let z = lastComplexResult {
            isComplexPolar.toggle()
            displayResult = z.formatted(polar: isComplexPolar, angleUnit: angleUnit, displayFormat: displayFormat, fixedDigits: fixedDigits)
            return
        }
        guard let val = lastNumericResult else { return }
        isShowingDMS = false
        if isShowingFraction {
            isShowingFraction = false
            displayResult = CalcFormatter.format(val, displayFormat: displayFormat, fixedDigits: fixedDigits)
        } else if let frac = CalcFormatter.toFraction(val), frac.denominator > 1 {
            isShowingFraction = true
            displayResult = CalcFormatter.formatFraction(numerator: frac.numerator, denominator: frac.denominator)
        }
    }

    func toggleDMSDisplay() {
        guard let val = lastNumericResult else { return }
        isShowingFraction = false
        if isShowingDMS {
            isShowingDMS = false
            displayResult = CalcFormatter.format(val, displayFormat: displayFormat, fixedDigits: fixedDigits)
        } else {
            isShowingDMS = true
            displayResult = CalcFormatter.formatDMS(val)
        }
    }

    func stepEngineeringNotation(reverse: Bool = false) {
        guard let val = lastNumericResult, val != 0 else { return }
        isShowingFraction = false
        isShowingDMS = false
        engShiftSteps += reverse ? -1 : 1
        displayResult = CalcFormatter.formatEngineering(val, shiftSteps: engShiftSteps)
    }

    func clearMemory() {
        variableMemories["M"] = 0
    }

    func negateLastNumber() {
        errorMessage = nil
        if justEvaluated || expression.isEmpty {
            if currentMode == .complex, let z = lastComplexResult {
                let neg = -z
                lastComplexResult = neg
                if neg.isReal { ansMemory = neg.real }
                displayResult = neg.formatted(polar: isComplexPolar, angleUnit: angleUnit, displayFormat: displayFormat, fixedDigits: fixedDigits)
                return
            }
            if let val = lastNumericResult {
                let neg = -val
                lastNumericResult = neg
                ansMemory = neg
                displayResult = CalcFormatter.format(neg, displayFormat: displayFormat, fixedDigits: fixedDigits)
                return
            }
            if expression.isEmpty {
                expression = "−"
                return
            }
        }
        if expression.hasPrefix("−") {
            expression.removeFirst()
        } else {
            expression = "−(" + expression + ")"
        }
    }

    // MARK: - Equation Solver

    func solveEquation() {
        equationResults = []
        errorMessage = nil
        switch equationType {
        case .freeSolve:
            solveFreeEquation()
        case .quadratic:
            solveQuadratic()
        case .cubic:
            solveCubic()
        case .simultaneousLinear2:
            solveSimultaneous2()
        case .simultaneousLinear3:
            solveSimultaneous3()
        }
    }

    /// Numerical solver for arbitrary equations like "x^2 - 5x + 6 = 0" or "sin(x) = 0.5"
    func solveFreeEquation() {
        let raw = freeEquationInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !raw.isEmpty else {
            errorMessage = L10n.text("Enter an equation, e.g. x^2-5x+6=0", "请输入方程，例如 x^2-5x+6=0", lang: language)
            return
        }

        let parts = raw.components(separatedBy: "=")
        guard parts.count <= 2 else {
            errorMessage = L10n.text("Equation can contain at most one '='", "方程只能包含一个等号 =", lang: language)
            return
        }

        let lhs = parts[0].trimmingCharacters(in: .whitespaces)
        let rhs = parts.count == 2 ? parts[1].trimmingCharacters(in: .whitespaces) : "0"
        guard !lhs.isEmpty && !rhs.isEmpty else {
            errorMessage = L10n.text("Both sides of '=' must be non-empty", "等号两侧不能为空", lang: language)
            return
        }

        let residualExpr = "(\(lhs))−(\(rhs))"
        func evalAt(_ x: Double) -> Double {
            var vars = variableMemories
            vars["X"] = x
            vars["x"] = x
            return ExpressionParser(angleUnit: angleUnit, variables: vars, ansMemory: ansMemory).evaluate(residualExpr)
        }

        let testSample = evalAt(0.12345)
        let testSample2 = evalAt(1.23456)
        if testSample.isNaN && testSample2.isNaN {
            errorMessage = L10n.text("Syntax ERROR in equation", "方程语法错误", lang: language)
            return
        }

        var roots: [Double] = []
        func addRoot(_ r: Double) {
            guard r.isFinite else { return }
            let cleaned = Swift.abs(r) < 1e-11 ? 0.0 : r
            if !roots.contains(where: { Swift.abs($0 - cleaned) < 1e-6 }) {
                roots.append(cleaned)
            }
        }

        // Multi-scale scan brackets to catch roots near zero and further out
        var samplePoints: [Double] = []
        for i in -200...200 { samplePoints.append(Double(i) * 0.1) }     // [-20, 20] step 0.1
        for i in -200...200 { samplePoints.append(Double(i) * 5.0) }     // [-1000, 1000] step 5
        samplePoints = Array(Set(samplePoints)).sorted()

        for idx in 0..<(samplePoints.count - 1) {
            let a = samplePoints[idx]
            let b = samplePoints[idx + 1]
            let fa = evalAt(a)
            let fb = evalAt(b)
            if fa.isNaN || fb.isNaN { continue }
            if Swift.abs(fa) < 1e-10 {
                addRoot(a)
                continue
            }
            if fa * fb < 0 {
                var lo = a, hi = b, flo = fa
                for _ in 0..<60 {
                    let mid = 0.5 * (lo + hi)
                    let fmid = evalAt(mid)
                    if fmid.isNaN { break }
                    if Swift.abs(fmid) < 1e-12 || (hi - lo) < 1e-12 {
                        lo = mid; hi = mid; break
                    }
                    if flo * fmid <= 0 {
                        hi = mid
                    } else {
                        lo = mid
                        flo = fmid
                    }
                }
                let root = 0.5 * (lo + hi)
                if Swift.abs(evalAt(root)) < 1e-5 {
                    addRoot(root)
                }
            }
        }

        // Also try Newton-Raphson from a few seeds to catch even-multiplicity tangent roots (e.g. (x-3)^2=0)
        for seed in [-10.0, -2.0, -1.0, 0.0, 1.0, 2.0, 3.0, 5.0, 10.0] {
            var x = seed
            for _ in 0..<40 {
                let fx = evalAt(x)
                if fx.isNaN { break }
                if Swift.abs(fx) < 1e-10 {
                    addRoot(x)
                    break
                }
                let h = 1e-6
                let fpx = (evalAt(x + h) - evalAt(x - h)) / (2 * h)
                if fpx.isNaN || Swift.abs(fpx) < 1e-12 { break }
                let next = x - fx / fpx
                if !next.isFinite || Swift.abs(next) > 1e6 { break }
                x = next
            }
        }

        roots.sort()
        if roots.isEmpty {
            errorMessage = L10n.text("No real roots found in [-1000, 1000]", "在 [-1000, 1000] 内未找到实数解", lang: language)
        } else {
            equationResults = roots.enumerated().map { idx, val in
                let label = roots.count == 1 ? "x" : "x\(subscriptNumber(idx + 1))"
                return "\(label) = \(CalcFormatter.format(val, displayFormat: displayFormat, fixedDigits: fixedDigits))"
            }
        }
    }

    private func subscriptNumber(_ n: Int) -> String {
        let map: [Character: Character] = [
            "0": "₀", "1": "₁", "2": "₂", "3": "₃", "4": "₄",
            "5": "₅", "6": "₆", "7": "₇", "8": "₈", "9": "₉"
        ]
        return String(String(n).map { map[$0] ?? $0 })
    }

    private func solveQuadratic() {
        let a = equationCoefficients[0]
        let b = equationCoefficients[1]
        let c = equationCoefficients[2]
        guard a != 0 else {
            errorMessage = L10n.text("Coefficient 'a' cannot be 0", "系数 a 不能为 0", lang: language)
            return
        }
        let discriminant = b * b - 4 * a * c
        if discriminant >= 0 {
            let x1 = (-b + Foundation.sqrt(discriminant)) / (2 * a)
            let x2 = (-b - Foundation.sqrt(discriminant)) / (2 * a)
            let vx = -b / (2 * a)
            let vy = a * vx * vx + b * vx + c
            let extremumLabel = a > 0 ? "Min" : "Max"
            equationResults = [
                "x₁ = \(CalcFormatter.format(x1, displayFormat: .normal))",
                "x₂ = \(CalcFormatter.format(x2, displayFormat: .normal))",
                "\(extremumLabel): (\(CalcFormatter.format(vx, displayFormat: .normal)), \(CalcFormatter.format(vy, displayFormat: .normal)))"
            ]
        } else {
            let real = -b / (2 * a)
            let imag = Foundation.sqrt(-discriminant) / (2 * a)
            equationResults = [
                "x₁ = \(CalcFormatter.formatComplex(real: real, imaginary: imag))",
                "x₂ = \(CalcFormatter.formatComplex(real: real, imaginary: -imag))"
            ]
        }
    }

    private func solveCubic() {
        let a = equationCoefficients[0]
        let b = equationCoefficients[1]
        let c = equationCoefficients[2]
        let d = equationCoefficients[3]
        guard a != 0 else {
            errorMessage = L10n.text("Coefficient 'a' cannot be 0", "系数 a 不能为 0", lang: language)
            return
        }

        let p = (3 * a * c - b * b) / (3 * a * a)
        let q = (2 * b * b * b - 9 * a * b * c + 27 * a * a * d) / (27 * a * a * a)
        let discriminant = q * q / 4 + p * p * p / 27

        if discriminant > 1e-12 {
            let u = cbrt(-q / 2 + Foundation.sqrt(discriminant))
            let v = cbrt(-q / 2 - Foundation.sqrt(discriminant))
            let x1 = u + v - b / (3 * a)
            let realPart = -(u + v) / 2 - b / (3 * a)
            let imagPart = Foundation.sqrt(3.0) / 2 * (u - v)
            equationResults = [
                "x₁ = \(CalcFormatter.format(x1, displayFormat: .normal))",
                "x₂ = \(CalcFormatter.formatComplex(real: realPart, imaginary: imagPart))",
                "x₃ = \(CalcFormatter.formatComplex(real: realPart, imaginary: -imagPart))"
            ]
        } else if Swift.abs(discriminant) <= 1e-12 {
            let u = cbrt(-q / 2)
            let x1 = 2 * u - b / (3 * a)
            let x2 = -u - b / (3 * a)
            equationResults = [
                "x₁ = \(CalcFormatter.format(x1, displayFormat: .normal))",
                "x₂ = \(CalcFormatter.format(x2, displayFormat: .normal))"
            ]
        } else {
            let r = Foundation.sqrt(-p * p * p / 27)
            let theta = acos(max(-1.0, min(1.0, -q / (2 * r))))
            let m = 2 * cbrt(r)
            let x1 = m * cos(theta / 3) - b / (3 * a)
            let x2 = m * cos((theta + 2 * .pi) / 3) - b / (3 * a)
            let x3 = m * cos((theta + 4 * .pi) / 3) - b / (3 * a)
            equationResults = [
                "x₁ = \(CalcFormatter.format(x1, displayFormat: .normal))",
                "x₂ = \(CalcFormatter.format(x2, displayFormat: .normal))",
                "x₃ = \(CalcFormatter.format(x3, displayFormat: .normal))"
            ]
        }
    }

    private func solveSimultaneous2() {
        let a = equationCoefficients[0], b = equationCoefficients[1]
        let c = equationCoefficients[2], d = equationCoefficients[3]
        let e = equationCoefficients.count > 4 ? equationCoefficients[4] : 0
        let f = equationCoefficients.count > 5 ? equationCoefficients[5] : 0

        let det = a * d - b * c
        guard Swift.abs(det) > 1e-14 else {
            errorMessage = L10n.text("No unique solution", "方程组无唯一解", lang: language)
            return
        }
        let x = (e * d - b * f) / det
        let y = (a * f - e * c) / det
        equationResults = [
            "x = \(CalcFormatter.format(x, displayFormat: .normal))",
            "y = \(CalcFormatter.format(y, displayFormat: .normal))"
        ]
    }

    private func solveSimultaneous3() {
        guard equationCoefficients.count >= 12 else {
            errorMessage = "Insufficient coefficients"
            return
        }
        let a = equationCoefficients
        let det = a[0]*(a[4]*a[8]-a[5]*a[7]) - a[1]*(a[3]*a[8]-a[5]*a[6]) + a[2]*(a[3]*a[7]-a[4]*a[6])
        guard Swift.abs(det) > 1e-14 else {
            errorMessage = L10n.text("No unique solution", "方程组无唯一解", lang: language)
            return
        }
        let d1 = a[9], d2 = a[10], d3 = a[11]
        let x = (d1*(a[4]*a[8]-a[5]*a[7]) - a[1]*(d2*a[8]-a[5]*d3) + a[2]*(d2*a[7]-a[4]*d3)) / det
        let y = (a[0]*(d2*a[8]-a[5]*d3) - d1*(a[3]*a[8]-a[5]*a[6]) + a[2]*(a[3]*d3-d2*a[6])) / det
        let z = (a[0]*(a[4]*d3-d2*a[7]) - a[1]*(a[3]*d3-d2*a[6]) + d1*(a[3]*a[7]-a[4]*a[6])) / det
        equationResults = [
            "x = \(CalcFormatter.format(x, displayFormat: .normal))",
            "y = \(CalcFormatter.format(y, displayFormat: .normal))",
            "z = \(CalcFormatter.format(z, displayFormat: .normal))"
        ]
    }

    // MARK: - Statistics & Regressions

    func addStatData(x: Double, y: Double? = nil) {
        statDataX.append(x)
        if let y = y { statDataY.append(y) }
        calculateStatistics()
    }

    func clearStatData() {
        statDataX = []
        statDataY = []
        statResults = [:]
    }

    func calculateStatistics() {
        statResults = [:]
        guard !statDataX.isEmpty else { return }
        let n = Double(statDataX.count)
        let sumX = statDataX.reduce(0, +)
        let meanX = sumX / n
        let sumX2 = statDataX.map { $0 * $0 }.reduce(0, +)
        let varianceX = max(0, sumX2 / n - meanX * meanX)
        let stdDevPopX = Foundation.sqrt(varianceX)
        let stdDevSampleX = n > 1 ? Foundation.sqrt(max(0, (sumX2 - sumX * sumX / n) / (n - 1))) : 0

        let sortedX = statDataX.sorted()
        let medianX = statDataX.count % 2 == 0
            ? (sortedX[statDataX.count / 2 - 1] + sortedX[statDataX.count / 2]) / 2.0
            : sortedX[statDataX.count / 2]

        statResults["n"] = n
        statResults["Σx"] = sumX
        statResults["Σx²"] = sumX2
        statResults["x̄"] = meanX
        statResults["σx"] = stdDevPopX
        statResults["sx"] = stdDevSampleX
        statResults["Med"] = medianX
        statResults["minX"] = sortedX.first
        statResults["maxX"] = sortedX.last

        if !statDataY.isEmpty && statDataY.count == statDataX.count {
            let sumY = statDataY.reduce(0, +)
            let meanY = sumY / n
            let sumY2 = statDataY.map { $0 * $0 }.reduce(0, +)
            let sumXY = zip(statDataX, statDataY).map(*).reduce(0, +)

            statResults["Σy"] = sumY
            statResults["Σy²"] = sumY2
            statResults["Σxy"] = sumXY
            statResults["ȳ"] = meanY

            computeRegression(xs: statDataX, ys: statDataY)
        }
    }

    private func computeRegression(xs: [Double], ys: [Double]) {
        switch regressionType {
        case .linear:
            fitLinear(xs: xs, ys: ys)
        case .logarithmic:
            guard xs.allSatisfy({ $0 > 0 }) else { return }
            fitLinear(xs: xs.map { Foundation.log($0) }, ys: ys)
        case .exponential:
            guard ys.allSatisfy({ $0 > 0 }) else { return }
            fitLinear(xs: xs, ys: ys.map { Foundation.log($0) }, expA: true)
        case .abExponential:
            guard ys.allSatisfy({ $0 > 0 }) else { return }
            fitLinear(xs: xs, ys: ys.map { Foundation.log($0) }, expA: true, expB: true)
        case .power:
            guard xs.allSatisfy({ $0 > 0 }), ys.allSatisfy({ $0 > 0 }) else { return }
            fitLinear(xs: xs.map { Foundation.log($0) }, ys: ys.map { Foundation.log($0) }, expA: true)
        case .inverse:
            guard xs.allSatisfy({ $0 != 0 }) else { return }
            fitLinear(xs: xs.map { 1.0 / $0 }, ys: ys)
        case .quadratic:
            fitQuadratic(xs: xs, ys: ys)
        }
    }

    private func fitLinear(xs: [Double], ys: [Double], expA: Bool = false, expB: Bool = false) {
        let n = Double(xs.count)
        let sx = xs.reduce(0, +)
        let sy = ys.reduce(0, +)
        let sxx = xs.map { $0 * $0 }.reduce(0, +)
        let syy = ys.map { $0 * $0 }.reduce(0, +)
        let sxy = zip(xs, ys).map(*).reduce(0, +)

        let denom = n * sxx - sx * sx
        guard Swift.abs(denom) > 1e-14 else { return }
        let bRaw = (n * sxy - sx * sy) / denom
        let aRaw = (sy - bRaw * sx) / n

        statResults["a"] = expA ? Foundation.exp(aRaw) : aRaw
        statResults["b"] = expB ? Foundation.exp(bRaw) : bRaw

        let yDenom = n * syy - sy * sy
        if yDenom > 0 {
            let r = (n * sxy - sx * sy) / Foundation.sqrt(denom * yDenom)
            statResults["r"] = r
            statResults["r²"] = r * r
        }
    }

    private func fitQuadratic(xs: [Double], ys: [Double]) {
        guard xs.count >= 3 else { return }
        let n = Double(xs.count)
        let sx = xs.reduce(0, +)
        let sx2 = xs.map { $0 * $0 }.reduce(0, +)
        let sx3 = xs.map { $0 * $0 * $0 }.reduce(0, +)
        let sx4 = xs.map { $0 * $0 * $0 * $0 }.reduce(0, +)
        let sy = ys.reduce(0, +)
        let sxy = zip(xs, ys).map(*).reduce(0, +)
        let sx2y = zip(xs, ys).map { $0 * $0 * $1 }.reduce(0, +)

        let matrix: [[Double]] = [
            [n, sx, sx2],
            [sx, sx2, sx3],
            [sx2, sx3, sx4]
        ]
        guard let inv = MatrixMath.inverse(matrix),
              let coeffs = MatrixMath.multiply(inv, [[sy], [sxy], [sx2y]]) else { return }
        statResults["a"] = coeffs[0][0]
        statResults["b"] = coeffs[1][0]
        statResults["c"] = coeffs[2][0]
    }

    // MARK: - Matrix & Vector Helpers

    func resizeMatrix(_ index: Int, rows: Int, cols: Int) {
        matrixSizes[index] = (rows, cols)
        var newMat = Array(repeating: Array(repeating: 0.0, count: cols), count: rows)
        for r in 0..<min(rows, matrices[index].count) {
            for c in 0..<min(cols, matrices[index][r].count) {
                newMat[r][c] = matrices[index][r][c]
            }
        }
        matrices[index] = newMat
    }

    func formatMatrix(_ mat: [[Double]]) -> String {
        mat.map { row in
            "[ " + row.map { CalcFormatter.format($0, displayFormat: .normal) }.joined(separator: "  ") + " ]"
        }.joined(separator: "\n")
    }

    func resizeVector(_ index: Int, dim: Int) {
        vectorDimensions[index] = dim
        var vec = Array(repeating: 0.0, count: dim)
        for i in 0..<min(dim, vectors[index].count) {
            vec[i] = vectors[index][i]
        }
        vectors[index] = vec
    }

    // MARK: - Table Generation

    func generateTable() {
        tableResults = []
        errorMessage = nil
        let expr = tableExpression.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !expr.isEmpty else {
            errorMessage = L10n.text("Enter an f(x) expression", "请输入 f(x) 表达式", lang: language)
            return
        }
        guard tableStep > 0 else {
            errorMessage = L10n.text("Step must be > 0", "步长 Step 必须大于 0", lang: language)
            return
        }
        guard tableStart <= tableEnd else {
            errorMessage = L10n.text("Start must be ≤ End", "起点 Start 须小于等于终点 End", lang: language)
            return
        }

        var x = tableStart
        while x <= tableEnd + 1e-12 {
            var vars = variableMemories
            vars["X"] = x
            vars["x"] = x
            let y = ExpressionParser(angleUnit: angleUnit, variables: vars, ansMemory: ansMemory).evaluate(expr)
            tableResults.append((x: x, y: y))
            x += tableStep
            if tableResults.count > 200 { break }
        }
    }

    // MARK: - Memory Operations

    func storeToMemory(_ key: String) {
        let value = lastNumericResult ?? Double(displayResult) ?? ansMemory
        variableMemories[key] = value
    }

    func recallMemory(_ key: String) {
        if let value = variableMemories[key] {
            let formatted = String(format: "%.10g", Swift.abs(value) < 1e-12 ? 0 : value)
            appendToExpression(formatted)
        }
    }

    func addToMemory() {
        variableMemories["M", default: 0] += ansMemory
    }

    func subtractFromMemory() {
        variableMemories["M", default: 0] -= ansMemory
    }

    // MARK: - History Navigation

    func previousHistory() {
        guard !history.isEmpty else { return }
        if historyIndex == -1 {
            historyIndex = history.count - 1
        } else if historyIndex > 0 {
            historyIndex -= 1
        }
        expression = history[historyIndex].expression
        displayResult = history[historyIndex].result
        justEvaluated = false
    }

    func nextHistory() {
        guard historyIndex != -1 else { return }
        if historyIndex < history.count - 1 {
            historyIndex += 1
            expression = history[historyIndex].expression
            displayResult = history[historyIndex].result
        } else {
            historyIndex = -1
            expression = ""
            displayResult = "0"
        }
        justEvaluated = false
    }

    // MARK: - Mode switching

    func setMode(_ mode: CalculatorMode) {
        currentMode = mode
        clearExpression()
        errorMessage = nil
        if mode == .statistics {
            clearStatData()
        }
    }
}
