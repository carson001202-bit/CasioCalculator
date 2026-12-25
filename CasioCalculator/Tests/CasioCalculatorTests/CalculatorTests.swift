import Testing
import Foundation
@testable import CasioCalculator

@Suite("Casio Calculator Engine & Parser Tests")
struct CalculatorTests {

    private func approxEqual(_ a: Double, _ b: Double, tol: Double = 1e-9) -> Bool {
        abs(a - b) <= tol
    }

    @Test("Basic arithmetic and operator precedence")
    func basicArithmetic() {
        let parser = ExpressionParser(angleUnit: .degree)
        #expect(approxEqual(parser.evaluate("2+3×4"), 14))
        #expect(approxEqual(parser.evaluate("(2+3)×4"), 20))
        #expect(approxEqual(parser.evaluate("2^3^2"), 512))
        #expect(approxEqual(parser.evaluate("−2^2"), -4))
        #expect(approxEqual(parser.evaluate("(−2)^2"), 4))
        #expect(approxEqual(parser.evaluate("10÷4"), 2.5))
        #expect(approxEqual(parser.evaluate("17mod5"), 2))
    }

    @Test("Implicit multiplication and token-safe variables")
    func implicitMultiplicationAndVariables() {
        let parser = ExpressionParser(angleUnit: .degree, variables: ["A": 3, "X": 5], ansMemory: 10)
        #expect(approxEqual(parser.evaluate("2π"), 2 * Double.pi))
        #expect(approxEqual(parser.evaluate("2(3+4)"), 14))
        #expect(approxEqual(parser.evaluate("(1+2)(3+4)"), 21))
        #expect(approxEqual(parser.evaluate("2sin(30)"), 1))
        #expect(approxEqual(parser.evaluate("3Ans+A"), 33))
        #expect(approxEqual(parser.evaluate("2X^2"), 50))
        #expect(approxEqual(parser.evaluate("Ans"), 10))
        let sciParser = ExpressionParser(angleUnit: .degree, variables: ["E": 99])
        #expect(approxEqual(sciParser.evaluate("1.5E-2"), 0.015, tol: 1e-12))
        #expect(approxEqual(sciParser.evaluate("2e+1"), 2 * M_E + 1))
        #expect(approxEqual(sciParser.evaluate("log10(100)"), 2))
        #expect(approxEqual(parser.evaluate("x+1"), 6))
    }

    @Test("Post-evaluation chaining and fresh entry")
    func postEvaluationChaining() {
        let engine = CalculatorEngine()
        engine.appendToExpression("2+3")
        engine.evaluate()
        #expect(engine.displayResult == "5")
        #expect(engine.justEvaluated == true)

        // Operator chains from Ans
        engine.appendOperator("×")
        engine.appendToExpression("4")
        engine.evaluate()
        #expect(engine.displayResult == "20")

        // New digit starts fresh expression
        engine.appendToExpression("7")
        #expect(engine.expression == "7")
        #expect(engine.justEvaluated == false)
    }

    @Test("Trigonometric functions across DEG, RAD, GRA")
    func trigFunctions() {
        let deg = ExpressionParser(angleUnit: .degree)
        #expect(approxEqual(deg.evaluate("sin(30)"), 0.5))
        #expect(approxEqual(deg.evaluate("cos(60)"), 0.5))
        #expect(approxEqual(deg.evaluate("tan(45)"), 1.0))
        #expect(approxEqual(deg.evaluate("asin(0.5)"), 30))
        #expect(approxEqual(deg.evaluate("−sin(30)+5"), 4.5))

        let rad = ExpressionParser(angleUnit: .radian)
        #expect(approxEqual(rad.evaluate("sin(π÷6)"), 0.5))

        let gra = ExpressionParser(angleUnit: .gradian)
        #expect(approxEqual(gra.evaluate("sin(100)"), 1.0))
    }

    @Test("Combinatorics, GCD/LCM, arbitrary log, nthRoot")
    func combinatoricsAndNumberTheory() {
        let parser = ExpressionParser()
        #expect(approxEqual(parser.evaluate("5!"), 120))
        #expect(approxEqual(parser.evaluate("5nPr2+1"), 21))
        #expect(approxEqual(parser.evaluate("6nCr2"), 15))
        #expect(approxEqual(parser.evaluate("gcd(48,18)"), 6))
        #expect(approxEqual(parser.evaluate("lcm(12,18)"), 36))
        #expect(approxEqual(parser.evaluate("logBase(2,32)"), 5))
        #expect(approxEqual(parser.evaluate("nthRoot(4,81)"), 3))
    }

    @Test("Numerical derivative and definite integral")
    func numericalCalculus() {
        let parser = ExpressionParser(angleUnit: .radian)
        #expect(approxEqual(parser.evaluate("d/dx(X^3, 2)"), 12, tol: 1e-5))
        #expect(approxEqual(parser.evaluate("∫(X^2, 0, 3)"), 9, tol: 1e-6))
    }

    @Test("Complex number arithmetic and polar conversion")
    func complexArithmetic() {
        let parser = ExpressionParser(angleUnit: .degree)
        let z1 = parser.evaluateComplex("(3+4i)+(1−2i)")
        #expect(approxEqual(z1.real, 4))
        #expect(approxEqual(z1.imag, 2))

        let z2 = parser.evaluateComplex("(1+i)×(1−i)")
        #expect(approxEqual(z2.real, 2))
        #expect(approxEqual(z2.imag, 0))

        let polar = parser.evaluateComplex("2∠60")
        #expect(approxEqual(polar.real, 1))
        #expect(approxEqual(polar.imag, Foundation.sqrt(3)))

        let mag = parser.evaluateComplex("abs(3+4i)")
        #expect(approxEqual(mag.real, 5))
    }

    @Test("Base-N arithmetic and bitwise logic")
    func baseNCalculations() {
        let parser = ExpressionParser()
        #expect(parser.evaluateBaseN("FF+1", base: .hexadecimal) == 256)
        #expect(parser.evaluateBaseN("1010 AND 1100", base: .binary) == 0b1000)
        #expect(parser.evaluateBaseN("1010 OR 0101", base: .binary) == 0b1111)
        #expect(parser.evaluateBaseN("77+1", base: .octal) == 64)
        #expect(parser.evaluateBaseN("NOT 0", base: .decimal) == -1)
    }

    @Test("Fraction S<=>D and DMS formatting")
    func fractionAndDMS() {
        let frac = CalcFormatter.toFraction(0.375)
        #expect(frac?.numerator == 3)
        #expect(frac?.denominator == 8)
        #expect(CalcFormatter.formatDMS(1.5) == "1°30′0″")
    }

    @Test("Equation solver: quadratic and simultaneous linear")
    func equationSolver() {
        let engine = CalculatorEngine()
        engine.equationType = .quadratic
        engine.equationCoefficients = [1, -5, 6, 0]
        engine.solveEquation()
        #expect(engine.equationResults.contains("x₁ = 3"))
        #expect(engine.equationResults.contains("x₂ = 2"))

        engine.equationType = .simultaneousLinear2
        engine.equationCoefficients = [2, 1, 1, -1, 5, 1]
        engine.solveEquation()
        #expect(engine.equationResults.contains("x = 2"))
        #expect(engine.equationResults.contains("y = 1"))

        engine.equationType = .freeSolve
        engine.freeEquationInput = "x^2 - 5x + 6 = 0"
        engine.solveEquation()
        #expect(engine.equationResults.count == 2)
        #expect(engine.equationResults.contains("x₁ = 2"))
        #expect(engine.equationResults.contains("x₂ = 3"))

        engine.freeEquationInput = "2x + 3 = 11"
        engine.solveEquation()
        #expect(engine.equationResults == ["x = 4"])
    }

    @Test("Matrix and vector math")
    func matrixAndVector() {
        let a = [[1.0, 2.0], [3.0, 4.0]]
        #expect(approxEqual(MatrixMath.determinant(a) ?? 0, -2))
        let inv = MatrixMath.inverse(a)!
        let prod = MatrixMath.multiply(a, inv)!
        #expect(approxEqual(prod[0][0], 1))
        #expect(approxEqual(prod[0][1], 0))
        #expect(approxEqual(prod[1][1], 1))

        let v1 = [1.0, 0.0, 0.0]
        let v2 = [0.0, 1.0, 0.0]
        #expect(approxEqual(VectorMath.dot(v1, v2) ?? -1, 0))
        #expect(VectorMath.cross(v1, v2) == [0.0, 0.0, 1.0])
        #expect(approxEqual(VectorMath.angle(v1, v2, unit: .degree) ?? 0, 90))
    }

    @Test("Statistics mean and linear regression")
    func statisticsAndRegression() {
        let engine = CalculatorEngine()
        engine.regressionType = .linear
        engine.addStatData(x: 1, y: 3)
        engine.addStatData(x: 2, y: 5)
        engine.addStatData(x: 3, y: 7)
        #expect(approxEqual(engine.statResults["x̄"] ?? 0, 2))
        #expect(approxEqual(engine.statResults["a"] ?? 0, 1))
        #expect(approxEqual(engine.statResults["b"] ?? 0, 2))
        #expect(approxEqual(engine.statResults["r"] ?? 0, 1))
    }
}
