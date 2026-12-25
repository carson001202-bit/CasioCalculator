import Foundation

// MARK: - Token

/// Represents a token in a mathematical expression
enum Token: Equatable {
    case number(Double)
    case complex(ComplexNumber)
    case op(Operator)
    case function(MathFunc)
    case leftParen
    case rightParen
    case comma

    enum Operator: String, CaseIterable {
        case add = "+"
        case subtract = "−"
        case multiply = "×"
        case divide = "÷"
        case power = "^"
        case modulo = "mod"
        case nPr = "nPr"
        case nCr = "nCr"
        case polarAngle = "∠"

        var precedence: Int {
            switch self {
            case .add, .subtract: return 1
            case .multiply, .divide, .modulo: return 2
            case .nPr, .nCr: return 3
            case .power: return 4
            case .polarAngle: return 5
            }
        }

        var isRightAssociative: Bool {
            self == .power
        }
    }

    enum MathFunc: String, CaseIterable {
        case sin, cos, tan
        case asin, acos, atan
        case sinh, cosh, tanh
        case asinh, acosh, atanh
        case log, ln, log2
        case sqrt, cbrt
        case abs
        case exp
        case pow10
        case factorial = "!"
        case percent = "%"
        case negate = "neg"
        case logBase
        case nthRoot
        case gcd, lcm, ranInt
        case conj, arg, realPart = "Re", imagPart = "Im"
    }
}

// MARK: - Tokenizer

struct Tokenizer {
    let input: String
    let variables: [String: Double]
    let ansMemory: Double
    private var index: String.Index

    init(_ input: String, variables: [String: Double] = [:], ansMemory: Double = 0) {
        self.input = input
        self.variables = variables
        self.ansMemory = ansMemory
        self.index = input.startIndex
    }

    private var current: Character? {
        index < input.endIndex ? input[index] : nil
    }

    private func peek(offset: Int = 1) -> Character? {
        guard let target = input.index(index, offsetBy: offset, limitedBy: input.endIndex),
              target < input.endIndex else { return nil }
        return input[target]
    }

    private mutating func advance() {
        if index < input.endIndex { index = input.index(after: index) }
    }

    private mutating func readNumber() -> Double? {
        var numStr = ""
        while let ch = current, ch.isNumber || ch == "." {
            numStr.append(ch)
            advance()
        }
        // Scientific notation: e.g. 1.5E-4 (uppercase E from EE key, so 2e+1 means 2*e+1)
        if let ch = current, ch == "E",
           let next = peek(), (next.isNumber || next == "+" || next == "-") {
            let saved = index
            numStr.append(ch)
            advance()
            if let sign = current, (sign == "+" || sign == "-") {
                if let afterSign = peek(), afterSign.isNumber {
                    numStr.append(sign)
                    advance()
                } else {
                    index = saved
                    return Double(String(numStr.dropLast()))
                }
            }
            while let d = current, d.isNumber {
                numStr.append(d)
                advance()
            }
        }
        return Double(numStr)
    }

    private mutating func readIdentifier() -> String {
        var str = ""
        while let ch = current, ch.isLetter || ch == "#" {
            str.append(ch)
            advance()
        }
        if str == "log", current == "2", peek() == "(" {
            str.append("2")
            advance()
        } else if str == "log", current == "1", peek() == "0", peek(offset: 2) == "(" {
            advance()
            advance()
        }
        return str
    }

    private func shouldInsertImplicitMultiply(previous: Token?, next: Token) -> Bool {
        guard let prev = previous else { return false }
        let prevCanMultiply: Bool
        switch prev {
        case .number, .complex, .rightParen:
            prevCanMultiply = true
        case .function(let f):
            prevCanMultiply = (f == .factorial || f == .percent)
        default:
            prevCanMultiply = false
        }

        let nextCanMultiply: Bool
        switch next {
        case .number, .complex, .leftParen:
            nextCanMultiply = true
        case .function(let f):
            nextCanMultiply = (f != .factorial && f != .percent && f != .negate)
        default:
            nextCanMultiply = false
        }

        return prevCanMultiply && nextCanMultiply
    }

    mutating func tokenize() -> [Token] {
        var tokens: [Token] = []

        func appendWithImplicitMultiply(_ token: Token) {
            if shouldInsertImplicitMultiply(previous: tokens.last, next: token) {
                tokens.append(.op(.multiply))
            }
            tokens.append(token)
        }

        while let ch = current {
            if ch.isWhitespace {
                advance()
                continue
            }

            if ch.isNumber || ch == "." {
                if let num = readNumber() {
                    appendWithImplicitMultiply(.number(num))
                } else {
                    advance()
                }
                continue
            }

            switch ch {
            case "+":
                tokens.append(.op(.add))
                advance()
            case "−", "-":
                let isUnary: Bool
                if let last = tokens.last {
                    switch last {
                    case .leftParen, .comma, .op, .function(.negate):
                        isUnary = true
                    case .function(let f) where f != .factorial && f != .percent:
                        isUnary = true
                    default:
                        isUnary = false
                    }
                } else {
                    isUnary = true
                }
                advance()
                if isUnary {
                    tokens.append(.function(.negate))
                } else {
                    tokens.append(.op(.subtract))
                }
            case "×", "*":
                tokens.append(.op(.multiply))
                advance()
            case "÷", "/":
                tokens.append(.op(.divide))
                advance()
            case "^":
                tokens.append(.op(.power))
                advance()
            case "∠":
                tokens.append(.op(.polarAngle))
                advance()
            case "(":
                appendWithImplicitMultiply(.leftParen)
                advance()
            case ")":
                tokens.append(.rightParen)
                advance()
            case ",":
                tokens.append(.comma)
                advance()
            case "π":
                appendWithImplicitMultiply(.number(Double.pi))
                advance()
            case "√":
                appendWithImplicitMultiply(.function(.sqrt))
                advance()
            case "!":
                tokens.append(.function(.factorial))
                advance()
            case "%":
                tokens.append(.function(.percent))
                advance()
            default:
                if ch.isLetter {
                    let ident = readIdentifier()
                    if ident == "i" {
                        appendWithImplicitMultiply(.complex(ComplexNumber(0, 1)))
                    } else if ident == "e" {
                        appendWithImplicitMultiply(.number(M_E))
                    } else if ident == "Ans" {
                        appendWithImplicitMultiply(.number(ansMemory))
                    } else if ident == "Ran#" {
                        appendWithImplicitMultiply(.number(Double.random(in: 0..<1)))
                    } else if ident == "mod" {
                        tokens.append(.op(.modulo))
                    } else if ident == "nPr" {
                        tokens.append(.op(.nPr))
                    } else if ident == "nCr" {
                        tokens.append(.op(.nCr))
                    } else if let f = Token.MathFunc(rawValue: ident) {
                        appendWithImplicitMultiply(.function(f))
                    } else if let val = variables[ident] ?? (ident.count == 1 ? variables[ident.uppercased()] : nil) {
                        appendWithImplicitMultiply(.number(val))
                    } else if ident.count > 1 && ident.hasPrefix("nPr") {
                        tokens.append(.op(.nPr))
                    } else {
                        return []
                    }
                } else {
                    advance()
                }
            }
        }
        return tokens
    }
}

// MARK: - Expression Parser (Real, Calculus, Complex, Base-N)

struct ExpressionParser {
    let angleUnit: AngleUnit
    let variables: [String: Double]
    let ansMemory: Double

    init(angleUnit: AngleUnit = .degree, variables: [String: Double] = [:], ansMemory: Double = 0) {
        self.angleUnit = angleUnit
        self.variables = variables
        self.ansMemory = ansMemory
    }

    // MARK: - Calculus Preprocessing: d/dx(expr, x0) & ∫(expr, a, b)

    private func resolveCalculusCalls(_ expression: String) -> String {
        var expr = expression
        expr = replaceCalculusFunction(in: expr, prefix: "d/dx(") { args in
            guard args.count == 2 else { return .nan }
            let body = args[0]
            let x0 = ExpressionParser(angleUnit: angleUnit, variables: variables, ansMemory: ansMemory).evaluate(args[1])
            guard x0.isFinite else { return .nan }
            return MathFunctions.derivative(of: { x in
                var vars = self.variables
                vars["X"] = x
                vars["x"] = x
                return ExpressionParser(angleUnit: self.angleUnit, variables: vars, ansMemory: self.ansMemory).evaluate(body)
            }, at: x0)
        }
        expr = replaceCalculusFunction(in: expr, prefix: "∫(") { args in
            guard args.count == 3 else { return .nan }
            let body = args[0]
            let a = ExpressionParser(angleUnit: angleUnit, variables: variables, ansMemory: ansMemory).evaluate(args[1])
            let b = ExpressionParser(angleUnit: angleUnit, variables: variables, ansMemory: ansMemory).evaluate(args[2])
            guard a.isFinite && b.isFinite else { return .nan }
            return MathFunctions.integrate(from: a, to: b) { x in
                var vars = self.variables
                vars["X"] = x
                vars["x"] = x
                return ExpressionParser(angleUnit: self.angleUnit, variables: vars, ansMemory: self.ansMemory).evaluate(body)
            }
        }
        return expr
    }

    private func replaceCalculusFunction(in expr: String, prefix: String, solver: ([String]) -> Double) -> String {
        var result = expr
        while let range = result.range(of: prefix) {
            var depth = 1
            var idx = range.upperBound
            var args: [String] = []
            var currentArg = ""

            while idx < result.endIndex && depth > 0 {
                let ch = result[idx]
                if ch == "(" {
                    depth += 1
                    currentArg.append(ch)
                } else if ch == ")" {
                    depth -= 1
                    if depth == 0 {
                        args.append(currentArg)
                    } else {
                        currentArg.append(ch)
                    }
                } else if ch == "," && depth == 1 {
                    args.append(currentArg)
                    currentArg = ""
                } else {
                    currentArg.append(ch)
                }
                idx = result.index(after: idx)
            }

            if depth != 0 { break }
            let val = solver(args)
            let replacement = val.isFinite ? "(\(val))" : "NaN"
            result.replaceSubrange(range.lowerBound..<idx, with: replacement)
        }
        return result
    }

    // MARK: - Real Evaluation

    func evaluate(_ expression: String) -> Double {
        let resolved = resolveCalculusCalls(expression)
        if resolved.contains("NaN") { return .nan }
        var tokenizer = Tokenizer(resolved, variables: variables, ansMemory: ansMemory)
        let tokens = tokenizer.tokenize()
        return evaluateRealTokens(tokens)
    }

    private func toRPN(_ tokens: [Token]) -> [Token] {
        var output: [Token] = []
        var operatorStack: [Token] = []

        for token in tokens {
            switch token {
            case .number, .complex:
                output.append(token)

            case .function(let f):
                if f == .factorial || f == .percent {
                    output.append(token)
                } else {
                    operatorStack.append(token)
                }

            case .op(let op):
                while let top = operatorStack.last {
                    if case .op(let topOp) = top {
                        if (!op.isRightAssociative && op.precedence <= topOp.precedence) ||
                            (op.isRightAssociative && op.precedence < topOp.precedence) {
                            output.append(operatorStack.removeLast())
                        } else { break }
                    } else if case .function(let f) = top {
                        if f == .negate && op == .power {
                            break
                        }
                        output.append(operatorStack.removeLast())
                    } else {
                        break
                    }
                }
                operatorStack.append(token)

            case .leftParen:
                operatorStack.append(token)

            case .rightParen:
                while let top = operatorStack.last, top != .leftParen {
                    output.append(operatorStack.removeLast())
                }
                if operatorStack.last == .leftParen {
                    operatorStack.removeLast()
                }
                while let top = operatorStack.last, case .function = top {
                    output.append(operatorStack.removeLast())
                    if case .function(let popped) = output.last, popped != .negate {
                        break
                    }
                }

            case .comma:
                while let top = operatorStack.last, top != .leftParen {
                    output.append(operatorStack.removeLast())
                }
            }
        }

        while !operatorStack.isEmpty {
            let popped = operatorStack.removeLast()
            if popped != .leftParen {
                output.append(popped)
            }
        }

        return output
    }

    private func evaluateRealTokens(_ tokens: [Token]) -> Double {
        let rpn = toRPN(tokens)
        var stack: [Double] = []

        for token in rpn {
            switch token {
            case .number(let value):
                stack.append(value)

            case .complex:
                return .nan

            case .op(let op):
                guard stack.count >= 2 else { return .nan }
                let b = stack.removeLast()
                let a = stack.removeLast()
                switch op {
                case .add: stack.append(a + b)
                case .subtract: stack.append(a - b)
                case .multiply: stack.append(a * b)
                case .divide:
                    if b == 0 { return .nan }
                    stack.append(a / b)
                case .power: stack.append(pow(a, b))
                case .modulo:
                    if b == 0 { return .nan }
                    stack.append(a.truncatingRemainder(dividingBy: b))
                case .nPr:
                    stack.append(MathFunctions.permutation(Int(a), Int(b)))
                case .nCr:
                    stack.append(MathFunctions.combination(Int(a), Int(b)))
                case .polarAngle:
                    return .nan
                }

            case .function(let f):
                switch f {
                case .factorial:
                    guard let a = stack.popLast(), a >= 0, a.rounded() == a else { return .nan }
                    stack.append(MathFunctions.factorial(Int(a)))
                case .percent:
                    guard let a = stack.popLast() else { return .nan }
                    stack.append(a / 100.0)
                case .sin:
                    guard let a = stack.popLast() else { return .nan }
                    stack.append(MathFunctions.sin(a, unit: angleUnit))
                case .cos:
                    guard let a = stack.popLast() else { return .nan }
                    stack.append(MathFunctions.cos(a, unit: angleUnit))
                case .tan:
                    guard let a = stack.popLast() else { return .nan }
                    stack.append(MathFunctions.tan(a, unit: angleUnit))
                case .asin:
                    guard let a = stack.popLast() else { return .nan }
                    stack.append(MathFunctions.asin(a, unit: angleUnit))
                case .acos:
                    guard let a = stack.popLast() else { return .nan }
                    stack.append(MathFunctions.acos(a, unit: angleUnit))
                case .atan:
                    guard let a = stack.popLast() else { return .nan }
                    stack.append(MathFunctions.atan(a, unit: angleUnit))
                case .sinh:
                    guard let a = stack.popLast() else { return .nan }
                    stack.append(MathFunctions.sinh(a))
                case .cosh:
                    guard let a = stack.popLast() else { return .nan }
                    stack.append(MathFunctions.cosh(a))
                case .tanh:
                    guard let a = stack.popLast() else { return .nan }
                    stack.append(MathFunctions.tanh(a))
                case .asinh:
                    guard let a = stack.popLast() else { return .nan }
                    stack.append(MathFunctions.asinh(a))
                case .acosh:
                    guard let a = stack.popLast() else { return .nan }
                    stack.append(MathFunctions.acosh(a))
                case .atanh:
                    guard let a = stack.popLast() else { return .nan }
                    stack.append(MathFunctions.atanh(a))
                case .log:
                    guard let a = stack.popLast() else { return .nan }
                    stack.append(MathFunctions.log10(a))
                case .ln:
                    guard let a = stack.popLast() else { return .nan }
                    stack.append(MathFunctions.ln(a))
                case .log2:
                    guard let a = stack.popLast() else { return .nan }
                    stack.append(MathFunctions.logBase(2, a))
                case .sqrt:
                    guard let a = stack.popLast() else { return .nan }
                    stack.append(MathFunctions.sqrt(a))
                case .cbrt:
                    guard let a = stack.popLast() else { return .nan }
                    stack.append(MathFunctions.cbrt(a))
                case .abs:
                    guard let a = stack.popLast() else { return .nan }
                    stack.append(MathFunctions.abs(a))
                case .exp:
                    guard let a = stack.popLast() else { return .nan }
                    stack.append(MathFunctions.exp(a))
                case .pow10:
                    guard let a = stack.popLast() else { return .nan }
                    stack.append(MathFunctions.pow10(a))
                case .negate:
                    guard let a = stack.popLast() else { return .nan }
                    stack.append(-a)
                case .logBase:
                    guard stack.count >= 2 else { return .nan }
                    let x = stack.removeLast()
                    let base = stack.removeLast()
                    stack.append(MathFunctions.logBase(base, x))
                case .nthRoot:
                    guard stack.count >= 2 else { return .nan }
                    let x = stack.removeLast()
                    let n = stack.removeLast()
                    stack.append(MathFunctions.nthRoot(n, x))
                case .gcd:
                    guard stack.count >= 2 else { return .nan }
                    let b = Int(stack.removeLast())
                    let a = Int(stack.removeLast())
                    stack.append(Double(MathFunctions.gcd(a, b)))
                case .lcm:
                    guard stack.count >= 2 else { return .nan }
                    let b = Int(stack.removeLast())
                    let a = Int(stack.removeLast())
                    stack.append(Double(MathFunctions.lcm(a, b)))
                case .ranInt:
                    guard stack.count >= 2 else { return .nan }
                    let b = Int(stack.removeLast())
                    let a = Int(stack.removeLast())
                    guard a <= b else { return .nan }
                    stack.append(Double(Int.random(in: a...b)))
                default:
                    return .nan
                }

            default:
                break
            }
        }

        return stack.count == 1 ? stack[0] : .nan
    }

    // MARK: - Complex Evaluation (CMPLX Mode)

    func evaluateComplex(_ expression: String) -> ComplexNumber {
        var tokenizer = Tokenizer(expression, variables: variables, ansMemory: ansMemory)
        let tokens = tokenizer.tokenize()
        let rpn = toRPN(tokens)
        var stack: [ComplexNumber] = []

        for token in rpn {
            switch token {
            case .number(let v):
                stack.append(ComplexNumber(v, 0))
            case .complex(let z):
                stack.append(z)
            case .op(let op):
                guard stack.count >= 2 else { return ComplexNumber(.nan, .nan) }
                let b = stack.removeLast()
                let a = stack.removeLast()
                switch op {
                case .add: stack.append(a + b)
                case .subtract: stack.append(a - b)
                case .multiply: stack.append(a * b)
                case .divide: stack.append(a / b)
                case .power: stack.append(a.pow(b))
                case .polarAngle:
                    guard a.isReal && b.isReal else { return ComplexNumber(.nan, .nan) }
                    stack.append(ComplexNumber(magnitude: a.real, angleRadians: MathFunctions.toRadians(b.real, unit: angleUnit)))
                default:
                    return ComplexNumber(.nan, .nan)
                }
            case .function(let f):
                guard let a = stack.popLast() else { return ComplexNumber(.nan, .nan) }
                switch f {
                case .negate: stack.append(-a)
                case .abs: stack.append(ComplexNumber(a.magnitude, 0))
                case .conj: stack.append(a.conjugate)
                case .arg: stack.append(ComplexNumber(a.argument(unit: angleUnit), 0))
                case .realPart: stack.append(ComplexNumber(a.real, 0))
                case .imagPart: stack.append(ComplexNumber(a.imag, 0))
                case .sqrt: stack.append(a.sqrt())
                case .exp: stack.append(a.exp())
                case .ln: stack.append(a.ln())
                default: return ComplexNumber(.nan, .nan)
                }
            default:
                break
            }
        }
        return stack.count == 1 ? stack[0] : ComplexNumber(.nan, .nan)
    }

    // MARK: - Base-N Evaluation (32-bit signed integers)

    func evaluateBaseN(_ expression: String, base: NumberBase) -> Int32? {
        let tokens = tokenizeBaseN(expression, base: base)
        guard !tokens.isEmpty else { return nil }
        return evalBaseNTokens(tokens)
    }

    private enum BaseNToken {
        case value(Int32)
        case op(String)
        case leftParen
        case rightParen
    }

    private func tokenizeBaseN(_ expr: String, base: NumberBase) -> [BaseNToken] {
        var result: [BaseNToken] = []
        let chars = Array(expr)
        var i = 0
        let validDigits = Set("0123456789ABCDEFabcdef".prefix(base.radix))

        while i < chars.count {
            let ch = chars[i]
            if ch.isWhitespace { i += 1; continue }

            let remaining = String(chars[i...])
            if remaining.hasPrefix("AND") {
                result.append(.op("AND")); i += 3; continue
            } else if remaining.hasPrefix("XOR") {
                result.append(.op("XOR")); i += 3; continue
            } else if remaining.hasPrefix("OR") {
                result.append(.op("OR")); i += 2; continue
            } else if remaining.hasPrefix("NOT") {
                result.append(.op("NOT")); i += 3; continue
            }

            if validDigits.contains(ch) || (base == .hexadecimal && "ABCDEFabcdef".contains(ch)) {
                var numStr = ""
                while i < chars.count {
                    let c = chars[i]
                    if (base == .hexadecimal && "0123456789ABCDEFabcdef".contains(c)) ||
                        (base != .hexadecimal && validDigits.contains(c)) {
                        numStr.append(c)
                        i += 1
                    } else {
                        break
                    }
                }
                if let u = UInt32(numStr, radix: base.radix) {
                    result.append(.value(Int32(bitPattern: u)))
                } else {
                    return []
                }
                continue
            }

            switch ch {
            case "+": result.append(.op("+")); i += 1
            case "−", "-":
                let isUnary = result.isEmpty || {
                    switch result.last! {
                    case .leftParen, .op: return true
                    default: return false
                    }
                }()
                result.append(.op(isUnary ? "neg" : "-")); i += 1
            case "×", "*": result.append(.op("*")); i += 1
            case "÷", "/": result.append(.op("/")); i += 1
            case "(": result.append(.leftParen); i += 1
            case ")": result.append(.rightParen); i += 1
            default: return []
            }
        }
        return result
    }

    private func evalBaseNTokens(_ tokens: [BaseNToken]) -> Int32? {
        func prec(_ op: String) -> Int {
            switch op {
            case "OR", "XOR": return 1
            case "AND": return 2
            case "+", "-": return 3
            case "*", "/": return 4
            case "NOT", "neg": return 5
            default: return 0
            }
        }

        var output: [BaseNToken] = []
        var stack: [BaseNToken] = []

        for tok in tokens {
            switch tok {
            case .value:
                output.append(tok)
            case .leftParen:
                stack.append(tok)
            case .rightParen:
                while let top = stack.last {
                    if case .leftParen = top { break }
                    output.append(stack.removeLast())
                }
                if let top = stack.last, case .leftParen = top { stack.removeLast() }
            case .op(let op):
                while let top = stack.last, case .op(let topOp) = top, prec(op) <= prec(topOp) && op != "NOT" && op != "neg" {
                    output.append(stack.removeLast())
                }
                stack.append(tok)
            }
        }
        while !stack.isEmpty { output.append(stack.removeLast()) }

        var vals: [Int32] = []
        for tok in output {
            switch tok {
            case .value(let v): vals.append(v)
            case .op(let op):
                if op == "NOT" {
                    guard let a = vals.popLast() else { return nil }
                    vals.append(~a)
                } else if op == "neg" {
                    guard let a = vals.popLast() else { return nil }
                    vals.append(0 &- a)
                } else {
                    guard vals.count >= 2 else { return nil }
                    let b = vals.removeLast()
                    let a = vals.removeLast()
                    switch op {
                    case "+": vals.append(a &+ b)
                    case "-": vals.append(a &- b)
                    case "*": vals.append(a &* b)
                    case "/":
                        guard b != 0 else { return nil }
                        vals.append(a / b)
                    case "AND": vals.append(a & b)
                    case "OR": vals.append(a | b)
                    case "XOR": vals.append(a ^ b)
                    default: return nil
                    }
                }
            default: break
            }
        }
        return vals.count == 1 ? vals[0] : nil
    }
}
