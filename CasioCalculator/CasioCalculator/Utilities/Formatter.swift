import Foundation

#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#endif

/// Number formatting utilities for the calculator display
struct CalcFormatter {

    /// Format a Double for display, respecting format settings
    static func format(_ value: Double, displayFormat: DisplayFormat, fixedDigits: Int = 4, engShift: Int = 0) -> String {
        if value.isNaN { return "Math ERROR" }
        if value.isInfinite { return value > 0 ? "∞" : "-∞" }

        switch displayFormat {
        case .normal:
            return formatNormal(value)
        case .fix:
            return String(format: "%.\(fixedDigits)f", cleanZero(value))
        case .scientific:
            return formatScientific(value, digits: max(1, fixedDigits))
        case .engineering:
            return formatEngineering(value, shiftSteps: engShift)
        }
    }

    private static func cleanZero(_ value: Double) -> Double {
        Swift.abs(value) < 1e-12 ? 0 : value
    }

    private static func formatNormal(_ value: Double) -> String {
        let v = cleanZero(value)
        if v == 0 { return "0" }
        let absVal = Swift.abs(v)
        if absVal >= 1e10 || (absVal < 1e-4 && absVal > 0) {
            return formatScientific(v, digits: 10)
        }
        return String(format: "%.10g", v)
    }

    private static func formatScientific(_ value: Double, digits: Int) -> String {
        if value == 0 { return "0×10⁰" }
        let exponent = Int(floor(log10(Swift.abs(value))))
        let mantissa = value / pow(10.0, Double(exponent))
        let mantissaStr = String(format: "%.\(digits)g", mantissa)
        return "\(mantissaStr)×10\(superscript(exponent))"
    }

    static func formatEngineering(_ value: Double, shiftSteps: Int = 0) -> String {
        if value == 0 { return "0" }
        let exponent = Int(floor(log10(Swift.abs(value))))
        let baseEngExp = Int(floor(Double(exponent) / 3.0)) * 3
        let adjustedExp = baseEngExp - shiftSteps * 3
        let mantissa = value / pow(10.0, Double(adjustedExp))
        let mantissaStr = String(format: "%.8g", cleanZero(mantissa))
        if adjustedExp == 0 { return mantissaStr }
        return "\(mantissaStr)×10\(superscript(adjustedExp))"
    }

    static func superscript(_ n: Int) -> String {
        let superDigits: [Character: Character] = [
            "0": "⁰", "1": "¹", "2": "²", "3": "³", "4": "⁴",
            "5": "⁵", "6": "⁶", "7": "⁷", "8": "⁸", "9": "⁹"
        ]
        let str = String(n < 0 ? -n : n)
        let prefix = n < 0 ? "⁻" : ""
        let digits = str.map { superDigits[$0] ?? $0 }
        return prefix + String(digits)
    }

    /// Continued fraction rational approximation for S⇔D display
    static func toFraction(_ value: Double, maxDenominator: Int = 10000) -> (numerator: Int, denominator: Int)? {
        guard value.isFinite, Swift.abs(value) < 1e9 else { return nil }
        let sign = value < 0 ? -1 : 1
        let x = Swift.abs(value)
        let whole = floor(x)
        let frac = x - whole
        if frac < 1e-10 {
            return (sign * Int(whole), 1)
        }

        var h1 = 1, h2 = 0
        var k1 = 0, k2 = 1
        var b = x
        for _ in 0..<32 {
            let a = Int(floor(b))
            let auxH = a * h1 + h2
            let auxK = a * k1 + k2
            if auxK > maxDenominator { break }
            h2 = h1; h1 = auxH
            k2 = k1; k1 = auxK
            let rem = b - Double(a)
            if rem < 1e-11 { break }
            b = 1.0 / rem
        }

        guard k1 > 0 else { return nil }
        let approx = Double(h1) / Double(k1)
        if Swift.abs(approx - x) < 1e-9 {
            return (sign * h1, k1)
        }
        return nil
    }

    /// Format a fraction representation (improper or mixed)
    static func formatFraction(numerator: Int, denominator: Int, mixed: Bool = false) -> String {
        if denominator == 1 { return "\(numerator)" }
        if mixed {
            let whole = numerator / denominator
            let remainder = Swift.abs(numerator % denominator)
            if whole != 0 && remainder != 0 {
                return "\(whole)⌟\(remainder)/\(denominator)"
            }
        }
        return "\(numerator)/\(denominator)"
    }

    /// Format decimal degrees as Degrees° Minutes′ Seconds″
    static func formatDMS(_ value: Double) -> String {
        guard value.isFinite else { return "Math ERROR" }
        let sign = value < 0 ? "-" : ""
        let absVal = Swift.abs(value)
        let deg = Int(floor(absVal))
        let minFloat = (absVal - Double(deg)) * 60.0
        var min = Int(floor(minFloat))
        var sec = (minFloat - Double(min)) * 60.0
        if sec >= 59.995 {
            sec = 0
            min += 1
        }
        let secStr = String(format: "%.2g", sec)
        return "\(sign)\(deg)°\(min)′\(secStr)″"
    }

    /// Format for Base-N display (32-bit signed two's complement like Casio fx-991EX)
    static func formatBaseN(_ value: Int32, base: NumberBase) -> String {
        let unsigned = UInt32(bitPattern: value)
        switch base {
        case .decimal:
            return String(value)
        case .hexadecimal:
            return String(unsigned, radix: 16, uppercase: true)
        case .binary:
            return String(unsigned, radix: 2)
        case .octal:
            return String(unsigned, radix: 8)
        }
    }

    /// Format complex number
    static func formatComplex(real: Double, imaginary: Double) -> String {
        ComplexNumber(real, imaginary).formatted(polar: false, angleUnit: .degree, displayFormat: .normal, fixedDigits: 4)
    }
}
