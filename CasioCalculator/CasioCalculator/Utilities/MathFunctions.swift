import Foundation

/// Scientific math functions and constants
struct MathFunctions {

    // MARK: - Trigonometric (angle-aware)

    static func toRadians(_ value: Double, unit: AngleUnit) -> Double {
        switch unit {
        case .degree: return value * .pi / 180.0
        case .radian: return value
        case .gradian: return value * .pi / 200.0
        }
    }

    static func fromRadians(_ value: Double, unit: AngleUnit) -> Double {
        switch unit {
        case .degree: return value * 180.0 / .pi
        case .radian: return value
        case .gradian: return value * 200.0 / .pi
        }
    }

    static func sin(_ x: Double, unit: AngleUnit) -> Double {
        Foundation.sin(toRadians(x, unit: unit))
    }

    static func cos(_ x: Double, unit: AngleUnit) -> Double {
        Foundation.cos(toRadians(x, unit: unit))
    }

    static func tan(_ x: Double, unit: AngleUnit) -> Double {
        Foundation.tan(toRadians(x, unit: unit))
    }

    static func asin(_ x: Double, unit: AngleUnit) -> Double {
        fromRadians(Foundation.asin(x), unit: unit)
    }

    static func acos(_ x: Double, unit: AngleUnit) -> Double {
        fromRadians(Foundation.acos(x), unit: unit)
    }

    static func atan(_ x: Double, unit: AngleUnit) -> Double {
        fromRadians(Foundation.atan(x), unit: unit)
    }

    // MARK: - Hyperbolic

    static func sinh(_ x: Double) -> Double { Foundation.sinh(x) }
    static func cosh(_ x: Double) -> Double { Foundation.cosh(x) }
    static func tanh(_ x: Double) -> Double { Foundation.tanh(x) }
    static func asinh(_ x: Double) -> Double { Foundation.asinh(x) }
    static func acosh(_ x: Double) -> Double { Foundation.acosh(x) }
    static func atanh(_ x: Double) -> Double { Foundation.atanh(x) }

    // MARK: - Logarithmic & Exponential

    static func log10(_ x: Double) -> Double { Foundation.log10(x) }
    static func ln(_ x: Double) -> Double { Foundation.log(x) }
    static func logBase(_ base: Double, _ x: Double) -> Double { Foundation.log(x) / Foundation.log(base) }
    static func exp(_ x: Double) -> Double { Foundation.exp(x) }
    static func pow10(_ x: Double) -> Double { Foundation.pow(10.0, x) }

    // MARK: - Power & Root

    static func power(_ base: Double, _ exp: Double) -> Double { Foundation.pow(base, exp) }
    static func sqrt(_ x: Double) -> Double { Foundation.sqrt(x) }
    static func cbrt(_ x: Double) -> Double { Foundation.cbrt(x) }
    static func nthRoot(_ n: Double, _ x: Double) -> Double { Foundation.pow(x, 1.0 / n) }

    // MARK: - Combinatorics

    static func factorial(_ n: Int) -> Double {
        guard n >= 0 else { return .nan }
        guard n <= 170 else { return .infinity }
        if n <= 1 { return 1.0 }
        var result = 1.0
        for i in 2...n { result *= Double(i) }
        return result
    }

    static func permutation(_ n: Int, _ r: Int) -> Double {
        guard n >= 0, r >= 0, n >= r else { return .nan }
        return factorial(n) / factorial(n - r)
    }

    static func combination(_ n: Int, _ r: Int) -> Double {
        guard n >= 0, r >= 0, n >= r else { return .nan }
        return factorial(n) / (factorial(r) * factorial(n - r))
    }

    // MARK: - Other

    static func abs(_ x: Double) -> Double { Swift.abs(x) }

    static func reciprocal(_ x: Double) -> Double {
        guard x != 0 else { return .nan }
        return 1.0 / x
    }

    static func percent(_ x: Double) -> Double { x / 100.0 }

    // MARK: - Numerical Calculus

    /// Numerical differentiation using central difference
    static func derivative(of f: (Double) -> Double, at x: Double, h: Double = 1e-8) -> Double {
        (f(x + h) - f(x - h)) / (2 * h)
    }

    /// Numerical integration using Simpson's rule
    static func integrate(from a: Double, to b: Double, n: Int = 1000, f: (Double) -> Double) -> Double {
        let h = (b - a) / Double(n)
        var sum = f(a) + f(b)
        for i in 1..<n {
            let x = a + Double(i) * h
            sum += (i % 2 == 0 ? 2 : 4) * f(x)
        }
        return sum * h / 3.0
    }

    // MARK: - GCD / LCM

    static func gcd(_ a: Int, _ b: Int) -> Int {
        var a = Swift.abs(a)
        var b = Swift.abs(b)
        while b != 0 { (a, b) = (b, a % b) }
        return a
    }

    static func lcm(_ a: Int, _ b: Int) -> Int {
        guard a != 0 && b != 0 else { return 0 }
        return Swift.abs(a * b) / gcd(a, b)
    }
}
