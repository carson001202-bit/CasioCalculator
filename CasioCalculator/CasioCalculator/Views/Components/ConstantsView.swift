import SwiftUI

/// Constants browser and unit conversion panel (works both in sidebar and modal)
struct ConstantsView: View {
    @EnvironmentObject var calculator: CalculatorEngine
    @Binding var isPresented: Bool
    var showHeader: Bool = true
    @State private var selectedCategory: ScientificConstant.Category = .universal
    @State private var searchText = ""

    private var lang: AppLanguage { calculator.language }

    var filteredConstants: [ScientificConstant] {
        ScientificConstant.all.filter { constant in
            constant.category == selectedCategory &&
            (searchText.isEmpty || constant.name.localizedCaseInsensitiveContains(searchText) ||
             constant.symbol.localizedCaseInsensitiveContains(searchText))
        }
    }

    var body: some View {
        VStack(spacing: 8) {
            if showHeader {
                HStack {
                    Text(L10n.text("Scientific Constants", "科学常数", lang: lang))
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                    Spacer()
                    Button(L10n.text("Done", "完成", lang: lang)) { isPresented = false }
                        .foregroundColor(CasioTheme.operatorOrange)
                        .buttonStyle(.plain)
                }
                .padding(.horizontal, 12)
            }

            TextField(L10n.text("Search...", "搜索...", lang: lang), text: $searchText)
                .textFieldStyle(.plain)
                .font(.system(size: 12))
                .foregroundColor(.white)
                .padding(7)
                .background(RoundedRectangle(cornerRadius: 7).fill(Color.black.opacity(0.35)))
                .padding(.horizontal, 10)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 5) {
                    ForEach(ScientificConstant.Category.allCases, id: \.self) { cat in
                        Button(cat.rawValue) {
                            selectedCategory = cat
                        }
                        .font(.system(size: 10, weight: selectedCategory == cat ? .semibold : .regular))
                        .foregroundColor(selectedCategory == cat ? .white : .white.opacity(0.65))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(selectedCategory == cat ? CasioTheme.operatorOrange : Color.white.opacity(0.08))
                        )
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 10)
            }

            ScrollView {
                VStack(spacing: 4) {
                    ForEach(filteredConstants) { constant in
                        Button {
                            calculator.appendToExpression(String(constant.value))
                            if showHeader { isPresented = false }
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    HStack(spacing: 4) {
                                        Text(constant.symbol)
                                            .font(.system(size: 13, weight: .bold))
                                            .foregroundColor(CasioTheme.operatorOrange)
                                        Text(constant.name)
                                            .font(.system(size: 11))
                                            .foregroundColor(.white.opacity(0.85))
                                            .lineLimit(1)
                                    }
                                    Text("\(constant.value) \(constant.unit)")
                                        .font(.system(size: 10, design: .monospaced))
                                        .foregroundColor(.white.opacity(0.5))
                                }
                                Spacer()
                            }
                            .padding(7)
                            .background(RoundedRectangle(cornerRadius: 6).fill(Color.white.opacity(0.05)))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 10)
            }
        }
        .padding(.vertical, showHeader ? 12 : 4)
        .background(
            Group {
                if showHeader {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(red: 0.16, green: 0.16, blue: 0.18))
                        .shadow(color: .black.opacity(0.5), radius: 12)
                }
            }
        )
    }
}

/// Unit conversion panel (works both in sidebar and modal)
struct UnitConversionView: View {
    @EnvironmentObject var calculator: CalculatorEngine
    @Binding var isPresented: Bool
    var showHeader: Bool = true
    @State private var selectedCategory: UnitConversion.Category = .length
    @State private var inputValue = ""
    @State private var selectedConversion: UnitConversion?
    @State private var result = ""
    @State private var rawResult: Double? = nil
    @State private var isReverse = false

    private var lang: AppLanguage { calculator.language }

    var conversions: [UnitConversion] {
        UnitConversion.all.filter { $0.category == selectedCategory }
    }

    var body: some View {
        VStack(spacing: 8) {
            if showHeader {
                HStack {
                    Text(L10n.text("Unit Conversion", "单位换算", lang: lang))
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                    Spacer()
                    Button(L10n.text("Done", "完成", lang: lang)) { isPresented = false }
                        .foregroundColor(CasioTheme.operatorOrange)
                        .buttonStyle(.plain)
                }
                .padding(.horizontal, 12)
            }

            // Category chips
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 5) {
                    ForEach(UnitConversion.Category.allCases, id: \.self) { cat in
                        Button(cat.rawValue) {
                            selectedCategory = cat
                            selectedConversion = conversions.first
                            performConversion()
                        }
                        .font(.system(size: 10, weight: selectedCategory == cat ? .semibold : .regular))
                        .foregroundColor(selectedCategory == cat ? .white : .white.opacity(0.65))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(selectedCategory == cat ? CasioTheme.operatorOrange : Color.white.opacity(0.08))
                        )
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 10)
            }

            // Conversion pair grid (wraps cleanly inside narrow sidebar)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 5) {
                ForEach(conversions) { conv in
                    let isSelected = selectedConversion?.id == conv.id
                    Button {
                        selectedConversion = conv
                        performConversion()
                    } label: {
                        Text(isReverse ? "\(conv.to) → \(conv.from)" : "\(conv.from) → \(conv.to)")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(isSelected ? .white : .white.opacity(0.75))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 5)
                            .background(
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(isSelected ? CasioTheme.operatorOrange.opacity(0.85) : Color.white.opacity(0.08))
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 10)

            // Input, swap direction, and result
            HStack(spacing: 6) {
                TextField(L10n.text("Value", "数值", lang: lang), text: $inputValue)
                    .textFieldStyle(.plain)
                    .font(.system(size: 13, design: .monospaced))
                    .foregroundColor(.white)
                    .padding(7)
                    .background(RoundedRectangle(cornerRadius: 6).fill(Color.black.opacity(0.35)))
                    .onChange(of: inputValue) { performConversion() }

                Button {
                    isReverse.toggle()
                    performConversion()
                } label: {
                    Image(systemName: "arrow.left.arrow.right")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(7)
                        .background(RoundedRectangle(cornerRadius: 6).fill(Color.white.opacity(0.12)))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 10)

            if !result.isEmpty {
                HStack {
                    Text("= \(result)")
                        .font(.system(size: 13, weight: .semibold, design: .monospaced))
                        .foregroundColor(.white)
                        .lineLimit(1)
                    Spacer()
                    Button(L10n.text("Insert", "插入", lang: lang)) {
                        if let val = rawResult {
                            calculator.appendToExpression(String(format: "%.10g", val))
                        }
                        if showHeader { isPresented = false }
                    }
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(CasioTheme.operatorOrange))
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 10)
            }
        }
        .onAppear {
            if selectedConversion == nil {
                selectedConversion = conversions.first
            }
        }
        .padding(.vertical, showHeader ? 12 : 4)
        .background(
            Group {
                if showHeader {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(red: 0.16, green: 0.16, blue: 0.18))
                        .shadow(color: .black.opacity(0.5), radius: 12)
                }
            }
        )
    }

    private func performConversion() {
        guard let conv = selectedConversion, let value = Double(inputValue) else {
            result = ""
            rawResult = nil
            return
        }
        let converted = isReverse ? conv.inverse(value) : conv.convert(value)
        rawResult = converted
        result = CalcFormatter.format(converted, displayFormat: .normal)
    }
}
