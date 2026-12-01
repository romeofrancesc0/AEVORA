import SwiftUI

/// Soft background in the colors of the current theme, drifting slowly.
/// Static when Reduce Motion is on.
struct AppBackground: View {
    @Environment(\.themePalette) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Group {
            if #available(iOS 18, *) {
                if reduceMotion {
                    mesh(at: 0)
                } else {
                    TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { context in
                        mesh(at: context.date.timeIntervalSinceReferenceDate)
                    }
                }
            } else {
                LinearGradient(
                    colors: [theme.background.top, theme.background.bottom],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
        }
        .ignoresSafeArea()
    }

    @available(iOS 18, *)
    private func mesh(at time: Double) -> some View {
        let s = Float(sin(time * 0.35))
        let c = Float(cos(time * 0.28))
        let colors = theme.background
        return MeshGradient(
            width: 3,
            height: 3,
            points: [
                SIMD2(0, 0), SIMD2(0.5 + 0.08 * s, 0), SIMD2(1, 0),
                SIMD2(0, 0.5 + 0.08 * c), SIMD2(0.5 + 0.12 * c, 0.5 + 0.12 * s), SIMD2(1, 0.5 - 0.08 * c),
                SIMD2(0, 1), SIMD2(0.5 - 0.08 * s, 1), SIMD2(1, 1)
            ],
            colors: [
                colors.top, colors.topSoft, colors.top,
                colors.topSoft, colors.middle, colors.middleWarm,
                colors.bottom, colors.bottomGlow, colors.bottomEnd
            ]
        )
    }
}

#Preview("Themes") {
    HStack(spacing: 0) {
        ForEach(AppTheme.allCases) { theme in
            AppBackground()
                .environment(\.themePalette, theme.palette)
        }
    }
}

#Preview("Themes, dark") {
    HStack(spacing: 0) {
        ForEach(AppTheme.allCases) { theme in
            AppBackground()
                .environment(\.themePalette, theme.palette)
        }
    }
    .preferredColorScheme(.dark)
}
