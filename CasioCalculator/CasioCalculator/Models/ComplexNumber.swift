import Foundation

/// Represents a complex number a + bi for CMPLX mode
struct ComplexNumber: Equatable {
    var real: Double
    var imag: Double

    init(_ real: Double = 0, _ imag: Double = 0) {
        self.real = real
        self.imag = imag
    }

    init(magnitude r: Double, angleRadians theta: Double) {
        self.real = r * cos(theta)
        self.imag = r * sin(theta)
    }

    var magnitude: Double {
        hypot(real, imag)
    }

    func argument(unit: AngleUnit) -> Double {
        MathFunctions.fromRadians(atan2(imag, real), unit: unit)
    }

    var conjugate: ComplexNumber {
        ComplexNumber(real, -imag)
    }

    var isReal: Bool {
        Swift.abs(imag) < 1e-12
    }

    static func + (lhs: ComplexNumber, rhs: ComplexNumber) -> ComplexNumber {
        ComplexNumber(lhs.real + rhs.real, lhs.imag + rhs.imag)
    }

    static func - (lhs: ComplexNumber, rhs: ComplexNumber) -> ComplexNumber {
        ComplexNumber(lhs.real - rhs.real, lhs.imag - rhs.imag)
    }

    static func * (lhs: ComplexNumber, rhs: ComplexNumber) -> ComplexNumber {
        ComplexNumber(
            lhs.real * rhs.real - lhs.imag * rhs.imag,
            lhs.real * rhs.imag + lhs.imag * rhs.real
        )
    }

    static func / (lhs: ComplexNumber, rhs: ComplexNumber) -> ComplexNumber {
        let denom = rhs.real * rhs.real + rhs.imag * rhs.imag
        guard denom != 0 else { return ComplexNumber(.nan, .nan) }
        return ComplexNumber(
            (lhs.real * rhs.real + lhs.imag * rhs.imag) / denom,
            (lhs.imag * rhs.real - lhs.real * rhs.imag) / denom
        )
    }

    static prefix func - (z: ComplexNumber) -> ComplexNumber {
        ComplexNumber(-z.real, -z.imag)
    }

    func pow(_ exponent: ComplexNumber) -> ComplexNumber {
        if real == 0 && imag == 0 {
            return exponent.real == 0 && exponent.imag == 0 ? ComplexNumber(1, 0) : ComplexNumber(0, 0)
        }
        // z^w = exp(w * ln(z))
        let lnZ = ComplexNumber(Foundation.log(magnitude), atan2(imag, real))
        return (exponent * lnZ).exp()
    }

    func exp() -> ComplexNumber {
        let eReal = Foundation.exp(real)
        return ComplexNumber(eReal * cos(imag), eReal * sin(imag))
    }

    func ln() -> ComplexNumber {
        ComplexNumber(Foundation.log(magnitude), atan2(imag, real))
    }

    func sqrt() -> ComplexNumber {
        let r = magnitude
        let theta = atan2(imag, real) / 2.0
        let rootR = Foundation.sqrt(r)
        return ComplexNumber(rootR * cos(theta), rootR * sin(theta))
    }

    func formatted(polar: Bool, angleUnit: AngleUnit, displayFormat: DisplayFormat, fixedDigits: Int) -> String {
        if real.isNaN || imag.isNaN { return "Math ERROR" }
        if polar {
            let rStr = CalcFormatter.format(magnitude, displayFormat: displayFormat, fixedDigits: fixedDigits)
            let angStr = CalcFormatter.format(argument(unit: angleUnit), displayFormat: displayFormat, fixedDigits: fixedDigits)
            return "\(rStr)∠\(angStr)"
        }
        let cleanReal = Swift.abs(real) < 1e-12 ? 0 : real
        let cleanImag = Swift.abs(imag) < 1e-12 ? 0 : imag
        if cleanImag == 0 {
            return CalcFormatter.format(cleanReal, displayFormat: displayFormat, fixedDigits: fixedDigits)
        }
        let imagAbsStr = Swift.abs(cleanImag) == 1 ? "" : CalcFormatter.format(Swift.abs(cleanImag), displayFormat: displayFormat, fixedDigits: fixedDigits)
        if cleanReal == 0 {
            return cleanImag < 0 ? "-\(imagAbsStr)i" : "\(imagAbsStr)i"
        }
        let sign = cleanImag > 0 ? "+" : "-"
        let realStr = CalcFormatter.format(cleanReal, displayFormat: displayFormat, fixedDigits: fixedDigits)
        return "\(realStr)\(sign)\(imagAbsStr)i"
    }
}
