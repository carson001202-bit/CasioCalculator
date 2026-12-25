import SwiftUI

/// Native macOS Scientific Calculator 10-column capsule keypad + Casio 991EX feature bar
struct KeypadView: View {
    @EnvironmentObject var calculator: CalculatorEngine
    @Binding var showConstants: Bool
    @Binding var showConversions: Bool

    private let colSpacing: CGFloat = 7
    private let rowSpacing: CGFloat = 7

    var body: some View {
        VStack(spacing: rowSpacing) {
            row1
            row2
            row3
            row4
            row5
            casioUtilityRow
        }
        .padding(.horizontal, 14)
        .padding(.bottom, 12)
    }

    // MARK: - Row 1: ( ) mc m+ m- mr | ⌫ AC % ÷
    private var row1: some View {
        HStack(spacing: colSpacing) {
            CalcButton("(", style: .scientific) { calculator.appendToExpression("(") }
            CalcButton(")", style: .scientific) { calculator.appendToExpression(")") }
            CalcButton("mc", style: .scientific) { calculator.clearMemory() }
            CalcButton("m+", style: .scientific) { calculator.addToMemory() }
            CalcButton("m−", style: .scientific) { calculator.subtractFromMemory() }
            CalcButton("mr", style: .scientific) { calculator.recallMemory("M") }

            CalcButton("⌫", style: .utility) { calculator.backspace() }
            CalcButton("AC", style: .utility) { calculator.allClear() }
            CalcButton(calculator.isShiftActive ? "mod" : "%", style: .utility) {
                if calculator.isShiftActive {
                    calculator.appendOperator("mod")
                    calculator.isShiftActive = false
                } else {
                    calculator.appendPostfix("%")
                }
            }
            CalcButton("÷", style: .operator) { calculator.appendOperator("÷") }
        }
    }

    // MARK: - Row 2: 2nd x² x³ xʸ yˣ 2ˣ/10ˣ | 7 8 9 ×
    private var row2: some View {
        HStack(spacing: colSpacing) {
            CalcButton("2ⁿᵈ", style: .scientific, isActive: calculator.isShiftActive) {
                calculator.isShiftActive.toggle()
            }
            CalcButton(calculator.isShiftActive ? "x³" : "x²", style: .scientific) {
                calculator.appendPostfix(calculator.isShiftActive ? "^3" : "^2")
                calculator.isShiftActive = false
            }
            CalcButton(calculator.isShiftActive ? "x⁻¹" : "x³", style: .scientific) {
                calculator.appendPostfix(calculator.isShiftActive ? "^(−1)" : "^3")
                calculator.isShiftActive = false
            }
            CalcButton("xʸ", style: .scientific) {
                calculator.appendOperator("^")
            }
            CalcButton(calculator.isShiftActive ? "2ˣ" : "eˣ", style: .scientific) {
                if calculator.isShiftActive {
                    calculator.appendToExpression("2^(")
                    calculator.isShiftActive = false
                } else {
                    calculator.insertFunction("exp")
                }
            }
            CalcButton(calculator.isShiftActive ? "×10ˣ" : "10ˣ", style: .scientific) {
                if calculator.isShiftActive {
                    calculator.appendToExpression("×10^")
                    calculator.isShiftActive = false
                } else {
                    calculator.insertFunction("pow10")
                }
            }

            CalcButton("7", style: .number) { calculator.appendToExpression("7") }
            CalcButton("8", style: .number) { calculator.appendToExpression("8") }
            CalcButton("9", style: .number) { calculator.appendToExpression("9") }
            CalcButton("×", style: .operator) { calculator.appendOperator("×") }
        }
    }

    // MARK: - Row 3: 1/x ²√x ³√x ʸ√x ln log₁₀ | 4 5 6 −
    private var row3: some View {
        HStack(spacing: colSpacing) {
            CalcButton("¹/ₓ", style: .scientific) {
                calculator.appendPostfix("^(−1)")
            }
            CalcButton("²√x", style: .scientific) {
                calculator.insertFunction("sqrt")
            }
            CalcButton("³√x", style: .scientific) {
                calculator.insertFunction("cbrt")
            }
            CalcButton("ʸ√x", style: .scientific) {
                calculator.insertFunction("nthRoot")
            }
            CalcButton("ln", style: .scientific) {
                calculator.insertFunction("ln")
            }
            CalcButton(calculator.isShiftActive ? "logᵧ" : "log₁₀", style: .scientific) {
                calculator.insertFunction(calculator.isShiftActive ? "logBase" : "log")
                calculator.isShiftActive = false
            }

            CalcButton("4", style: .number) { calculator.appendToExpression("4") }
            CalcButton("5", style: .number) { calculator.appendToExpression("5") }
            CalcButton("6", style: .number) { calculator.appendToExpression("6") }
            CalcButton("−", style: .operator) { calculator.appendOperator("−") }
        }
    }

    // MARK: - Row 4: x! sin cos tan e EE | 1 2 3 +
    private var row4: some View {
        HStack(spacing: colSpacing) {
            CalcButton(calculator.isShiftActive ? "Abs" : "x!", style: .scientific) {
                if calculator.isShiftActive {
                    calculator.insertFunction("abs")
                    calculator.isShiftActive = false
                } else {
                    calculator.appendPostfix("!")
                }
            }
            CalcButton(calculator.isShiftActive ? "sin⁻¹" : "sin", style: .scientific) {
                calculator.insertFunction(calculator.isShiftActive ? "asin" : "sin")
                calculator.isShiftActive = false
            }
            CalcButton(calculator.isShiftActive ? "cos⁻¹" : "cos", style: .scientific) {
                calculator.insertFunction(calculator.isShiftActive ? "acos" : "cos")
                calculator.isShiftActive = false
            }
            CalcButton(calculator.isShiftActive ? "tan⁻¹" : "tan", style: .scientific) {
                calculator.insertFunction(calculator.isShiftActive ? "atan" : "tan")
                calculator.isShiftActive = false
            }
            CalcButton("e", style: .scientific) {
                calculator.appendToExpression("e")
            }
            CalcButton("EE", style: .scientific) {
                calculator.appendToExpression("E")
            }

            CalcButton("1", style: .number) { calculator.appendToExpression("1") }
            CalcButton("2", style: .number) { calculator.appendToExpression("2") }
            CalcButton("3", style: .number) { calculator.appendToExpression("3") }
            CalcButton("+", style: .operator) { calculator.appendOperator("+") }
        }
    }

    // MARK: - Row 5: Rand sinh cosh tanh π Deg/Rad | +/- 0 . =
    private var row5: some View {
        HStack(spacing: colSpacing) {
            CalcButton(calculator.isShiftActive ? "RanInt" : "Rand", style: .scientific) {
                if calculator.isShiftActive {
                    calculator.insertFunction("ranInt")
                    calculator.isShiftActive = false
                } else {
                    calculator.appendToExpression("Ran#")
                }
            }
            CalcButton(calculator.isShiftActive ? "sinh⁻¹" : "sinh", style: .scientific) {
                calculator.insertFunction(calculator.isShiftActive ? "asinh" : "sinh")
                calculator.isShiftActive = false
            }
            CalcButton(calculator.isShiftActive ? "cosh⁻¹" : "cosh", style: .scientific) {
                calculator.insertFunction(calculator.isShiftActive ? "acosh" : "cosh")
                calculator.isShiftActive = false
            }
            CalcButton(calculator.isShiftActive ? "tanh⁻¹" : "tanh", style: .scientific) {
                calculator.insertFunction(calculator.isShiftActive ? "atanh" : "tanh")
                calculator.isShiftActive = false
            }
            CalcButton("π", style: .scientific) {
                calculator.appendToExpression("π")
            }
            CalcButton(calculator.angleUnit.symbol, style: .scientific) {
                switch calculator.angleUnit {
                case .degree: calculator.angleUnit = .radian
                case .radian: calculator.angleUnit = .gradian
                case .gradian: calculator.angleUnit = .degree
                }
            }

            CalcButton("+/−", style: .number) { calculator.negateLastNumber() }
            CalcButton("0", style: .number) { calculator.appendToExpression("0") }
            CalcButton(".", style: .number) { calculator.appendToExpression(".") }
            CalcButton("=", style: .operator) { calculator.evaluate() }
        }
    }

    // MARK: - Row 6: Casio 991EX Signature Feature Bar (compact pills)
    private var casioUtilityRow: some View {
        HStack(spacing: colSpacing) {
            if calculator.currentMode == .complex {
                CalcButton("i", style: .chip, height: 30) { calculator.appendToExpression("i") }
                CalcButton("∠", style: .chip, height: 30) { calculator.appendToExpression("∠") }
                CalcButton("r∠θ", style: .chip, height: 30) { calculator.toggleFractionDisplay() }
                CalcButton("conj", style: .chip, height: 30) { calculator.insertFunction("conj") }
                CalcButton("arg", style: .chip, height: 30) { calculator.insertFunction("arg") }
                CalcButton("|z|", style: .chip, height: 30) { calculator.insertFunction("abs") }
                CalcButton("Re", style: .chip, height: 30) { calculator.insertFunction("Re") }
                CalcButton("Im", style: .chip, height: 30) { calculator.insertFunction("Im") }
                CalcButton("Ans", style: .chip, height: 30) { calculator.appendToExpression("Ans") }
                CalcButton(",", style: .chip, height: 30) { calculator.appendToExpression(",") }
            } else {
                CalcButton(calculator.isShiftActive ? "X" : "S⇔D", style: .chip, height: 30) {
                    if calculator.isShiftActive {
                        calculator.appendToExpression("X")
                        calculator.isShiftActive = false
                    } else {
                        calculator.toggleFractionDisplay()
                    }
                }
                CalcButton(calculator.isShiftActive ? "Ans" : "° ′ ″", style: .chip, height: 30) {
                    if calculator.isShiftActive {
                        calculator.appendToExpression("Ans")
                        calculator.isShiftActive = false
                    } else {
                        calculator.toggleDMSDisplay()
                    }
                }
                CalcButton(calculator.isShiftActive ? "←ENG" : "ENG", style: .chip, height: 30) {
                    calculator.stepEngineeringNotation(reverse: calculator.isShiftActive)
                    calculator.isShiftActive = false
                }
                CalcButton("∫dx", style: .chip, height: 30) { calculator.insertFunction("∫") }
                CalcButton("d/dx", style: .chip, height: 30) { calculator.insertFunction("d/dx") }
                CalcButton(calculator.isShiftActive ? "nCr" : "nPr", style: .chip, height: 30) {
                    calculator.appendOperator(calculator.isShiftActive ? "nCr" : "nPr")
                    calculator.isShiftActive = false
                }
                CalcButton(calculator.isShiftActive ? "LCM" : "GCD", style: .chip, height: 30) {
                    calculator.insertFunction(calculator.isShiftActive ? "lcm" : "gcd")
                    calculator.isShiftActive = false
                }
                CalcButton("CONST", style: .chip, height: 30) { showConstants = true }
                CalcButton("CONV", style: .chip, height: 30) { showConversions = true }
                CalcButton(",", style: .chip, height: 30) { calculator.appendToExpression(",") }
            }
        }
    }
}
