import SwiftUI

/// The intro shown when the app opens. It builds the app icon, then zooms into
/// the column while the app appears, so opening AEVORA continues from its icon.
/// Its colors follow the theme chosen by the user. A tap skips straight to the end.
struct IntroView: View {
    /// Called when the app should start to appear behind the intro.
    let onReveal: () -> Void
    /// Called when the intro has disappeared.
    let onFinish: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.themePalette) private var palette
    @State private var start = Date.now

    private var timeline: IntroTimeline {
        IntroTimeline(reduceMotion: reduceMotion)
    }

    var body: some View {
        TimelineView(.animation) { context in
            IntroStage(
                style: palette.theme.iconStyle,
                frame: timeline.frame(at: context.date.timeIntervalSince(start))
            )
        }
        .ignoresSafeArea()
        .statusBarHidden()
        .contentShape(Rectangle())
        .onTapGesture(perform: skip)
        .accessibilityElement()
        .accessibilityLabel(Text(verbatim: "AEVORA"))
        .accessibilityAddTraits(.isImage)
        .task(id: start) { await play() }
    }

    /// Jumps to the moment the app starts to appear.
    private func skip() {
        guard Date.now.timeIntervalSince(start) < timeline.revealTime else { return }
        start = Date.now.addingTimeInterval(-timeline.revealTime)
    }

    private func play() async {
        let untilReveal = timeline.revealTime - Date.now.timeIntervalSince(start)
        if untilReveal > 0 {
            try? await Task.sleep(for: .seconds(untilReveal))
            guard !Task.isCancelled else { return }
        }
        onReveal()

        let untilEnd = timeline.duration - Date.now.timeIntervalSince(start)
        if untilEnd > 0 {
            try? await Task.sleep(for: .seconds(untilEnd))
            guard !Task.isCancelled else { return }
        }
        onFinish()
    }
}

/// One frame of the intro, laid out on the screen.
private struct IntroStage: View {
    let style: IconStyle
    let frame: IntroTimeline.Frame

    /// How big the icon is at the end, compared with the width of the screen.
    private static let iconScale = 0.65

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let side = size.width
            let iconCenter = CGPoint(x: size.width / 2, y: size.height * 0.47)
            let shape = frame.iconShape

            ZStack {
                Color(.systemBackground)
                    .opacity(frame.backdrop)

                ZStack {
                    // The sky goes on above and below the square picture.
                    VStack(spacing: 0) {
                        style.skyTop
                        style.skyBottom
                    }
                    IconArtwork(style: style, assembly: frame.assembly, flight: frame.flight)
                        .frame(width: side, height: side)
                        .position(iconCenter)
                }
                .mask {
                    RoundedRectangle(cornerRadius: side * 0.2237 * shape, style: .continuous)
                        .frame(
                            width: size.width + (side - size.width) * shape,
                            height: size.height + (side - size.height) * shape
                        )
                        .position(
                            x: size.width / 2,
                            y: size.height / 2 + (iconCenter.y - size.height / 2) * shape
                        )
                }
                .scaleEffect(
                    (1 - (1 - Self.iconScale) * shape) * frame.zoom,
                    anchor: UnitPoint(x: 0.5, y: iconCenter.y / size.height)
                )
                .opacity(frame.opacity)
            }
        }
    }
}

extension AppTheme {
    /// The colors of the intro for this theme.
    var iconStyle: IconStyle {
        switch self {
        case .ocean: .ocean
        case .volcano: .volcano
        case .laurelForest: .laurelForest
        }
    }
}

#Preview {
    IntroView(onReveal: {}, onFinish: {})
}

#Preview("Ocean theme") {
    IntroView(onReveal: {}, onFinish: {})
        .environment(\.themePalette, .ocean)
}

#Preview("Icon formed") {
    IntroStage(style: .volcano, frame: IntroTimeline(reduceMotion: false).frame(at: 4.28))
        .ignoresSafeArea()
}
