import SwiftUI

/// Main content view matching native macOS Calculator aesthetic and layout
struct ContentView: View {
    @EnvironmentObject var calculator: CalculatorEngine
    @State private var showModeMenu = false
    @State private var showSidebar = false
    @State private var sidebarTab = 0 // 0: History, 1: Constants, 2: Conversions
    @State private var showConstants = false
    @State private var showConversions = false

    private var lang: AppLanguage { calculator.language }

    var body: some View {
        ZStack(alignment: .top) {
            CasioTheme.bodyColor
                .ignoresSafeArea()

            HStack(spacing: 0) {
                // Left collapsible sidebar with bottom-aligned tool panel
                if showSidebar {
                    sidebarPanel
                        .frame(width: 248)
                        .transition(.move(edge: .leading).combined(with: .opacity))
                    Rectangle()
                        .fill(Color.white.opacity(0.08))
                        .frame(width: 1)
                }

                // Main calculator content
                VStack(spacing: 0) {
                    Spacer().frame(height: 38)

                    if isFullWorkspaceMode {
                        modeWorkspaceView
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        Spacer(minLength: 4)

                        DisplayView()

                        if calculator.currentMode == .baseN {
                            BaseNModeView()
                                .padding(.bottom, 4)
                        }

                        KeypadView(showConstants: $showConstants,
                                   showConversions: $showConversions)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }

            // Titlebar-aligned top controls (always pinned left/right next to traffic lights)
            headerOverlay

            // Right-top Mode Switcher Popover
            if showModeMenu {
                Color.black.opacity(0.25)
                    .ignoresSafeArea()
                    .onTapGesture { showModeMenu = false }
                HStack {
                    Spacer()
                    VStack {
                        ModeMenuView(isPresented: $showModeMenu)
                            .padding(.top, 42)
                            .padding(.trailing, 12)
                        Spacer()
                    }
                }
                .transition(.opacity.combined(with: .scale(scale: 0.96, anchor: .topTrailing)))
            }

            // Constants / Conversions quick sheets from keypad chips
            if showConstants {
                modalOverlay {
                    ConstantsView(isPresented: $showConstants, showHeader: true)
                        .frame(width: 420, height: 390)
                }
            }
            if showConversions {
                modalOverlay {
                    UnitConversionView(isPresented: $showConversions, showHeader: true)
                        .frame(width: 420, height: 330)
                }
            }
        }
        .animation(.easeInOut(duration: 0.18), value: showSidebar)
        .animation(.easeInOut(duration: 0.16), value: showModeMenu)
        .animation(.easeInOut(duration: 0.16), value: showConstants)
        .animation(.easeInOut(duration: 0.16), value: showConversions)
        .frame(minWidth: 740, minHeight: 470)
        .background(KeyboardShortcutHandler(
            onCharacter: { ch in
                guard !isFullWorkspaceMode else { return }
                if "+−×÷^".contains(ch) {
                    calculator.appendOperator(ch)
                } else {
                    calculator.appendToExpression(ch)
                }
            },
            onReturn: {
                if !isFullWorkspaceMode { calculator.evaluate() }
            },
            onDelete: {
                if !isFullWorkspaceMode { calculator.backspace() }
            },
            onEscape: {
                if showModeMenu { showModeMenu = false }
                else if !isFullWorkspaceMode { calculator.allClear() }
            }
        ))
    }

    private var isFullWorkspaceMode: Bool {
        switch calculator.currentMode {
        case .equation, .statistics, .matrix, .vector, .table:
            return true
        case .compute, .complex, .baseN:
            return false
        }
    }

    @ViewBuilder
    private var modeWorkspaceView: some View {
        switch calculator.currentMode {
        case .equation:
            EquationModeView()
        case .statistics:
            StatisticsModeView()
        case .matrix:
            MatrixModeView()
        case .vector:
            VectorModeView()
        case .table:
            TableModeView()
        default:
            EmptyView()
        }
    }

    // MARK: - Titlebar Header Overlay (Aligned with macOS traffic lights)

    private var headerOverlay: some View {
        HStack(spacing: 10) {
            // Left: flush next to red/yellow/green traffic lights
            MacToolbarCircleButton("sidebar.left", isActive: showSidebar) {
                showSidebar.toggle()
            }
            .padding(.leading, 76)

            Spacer()

            if calculator.currentMode != .compute {
                HStack(spacing: 6) {
                    Text(calculator.currentMode.displayName(lang: lang))
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.white.opacity(0.9))

                    if isFullWorkspaceMode {
                        Button(L10n.text("Calculator", "返回计算", lang: lang)) {
                            calculator.setMode(.compute)
                        }
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(CasioTheme.operatorOrange)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(CasioTheme.operatorOrange.opacity(0.15)))
                        .buttonStyle(.plain)
                    }
                }
            }

            Spacer()

            // Right: flush to right edge with valid SF Symbol icon
            MacToolbarCircleButton("plus.forwardslash.minus", isActive: showModeMenu) {
                showModeMenu.toggle()
            }
            .padding(.trailing, 12)
        }
        .frame(height: 36)
        .padding(.top, 4)
        .ignoresSafeArea(.container, edges: .top)
    }

    // MARK: - Left Sidebar (Bottom-aligned functional panel)

    private var sidebarPanel: some View {
        VStack(spacing: 8) {
            Spacer(minLength: 40)

            VStack(spacing: 8) {
                Picker("", selection: $sidebarTab) {
                    Text(L10n.text("History", "历史", lang: lang)).tag(0)
                    Text(L10n.text("Const", "常数", lang: lang)).tag(1)
                    Text(L10n.text("Convert", "换算", lang: lang)).tag(2)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 10)

                Group {
                    if sidebarTab == 0 {
                        sidebarHistoryList
                    } else if sidebarTab == 1 {
                        ConstantsView(isPresented: $showSidebar, showHeader: false)
                    } else {
                        UnitConversionView(isPresented: $showSidebar, showHeader: false)
                    }
                }
                .frame(maxHeight: 350)
            }
            .padding(.bottom, 12)
        }
        .frame(maxHeight: .infinity, alignment: .bottom)
        .background(Color.black.opacity(0.24))
    }

    private var sidebarHistoryList: some View {
        VStack(spacing: 6) {
            if calculator.history.isEmpty {
                Spacer()
                Text(L10n.text("No calculations yet", "暂无计算记录", lang: lang))
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.4))
                Spacer()
            } else {
                ScrollView {
                    VStack(spacing: 4) {
                        ForEach(calculator.history.indices.reversed(), id: \.self) { i in
                            let item = calculator.history[i]
                            Button {
                                calculator.expression = item.expression
                                calculator.displayResult = item.result
                            } label: {
                                VStack(alignment: .trailing, spacing: 2) {
                                    Text(item.expression)
                                        .font(.system(size: 11, design: .monospaced))
                                        .foregroundColor(.white.opacity(0.55))
                                        .frame(maxWidth: .infinity, alignment: .trailing)
                                    Text(item.result)
                                        .font(.system(size: 15, weight: .medium, design: .monospaced))
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity, alignment: .trailing)
                                }
                                .padding(8)
                                .background(RoundedRectangle(cornerRadius: 8).fill(Color.white.opacity(0.06)))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 10)
                }
            }
        }
    }

    private func modalOverlay<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        ZStack {
            Color.black.opacity(0.45)
                .ignoresSafeArea()
                .onTapGesture {
                    showConstants = false
                    showConversions = false
                }
            content()
        }
    }
}
