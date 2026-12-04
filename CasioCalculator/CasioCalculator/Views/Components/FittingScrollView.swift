import SwiftUI

private struct ContentHeightKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

private struct FrameHeightKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

/// Vertical ScrollView that keeps its scroller hidden while the content fits,
/// so Macs set to always show scroll bars don't get an idle scroller track
/// next to a short list
struct FittingScrollView<Content: View>: View {
    @ViewBuilder let content: () -> Content
    @State private var contentHeight: CGFloat = 0
    @State private var frameHeight: CGFloat = 0

    var body: some View {
        ScrollView {
            content()
                .background {
                    GeometryReader { proxy in
                        Color.clear.preference(key: ContentHeightKey.self, value: proxy.size.height)
                    }
                }
        }
        .background {
            GeometryReader { proxy in
                Color.clear.preference(key: FrameHeightKey.self, value: proxy.size.height)
            }
        }
        .scrollIndicators(contentHeight > frameHeight ? .visible : .hidden)
        .onPreferenceChange(ContentHeightKey.self) { contentHeight = $0 }
        .onPreferenceChange(FrameHeightKey.self) { frameHeight = $0 }
    }
}
