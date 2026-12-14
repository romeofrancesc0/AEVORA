import Foundation

/// When each part of the intro happens, in seconds from the start.
///
/// About five seconds: the column is put together from the rubble, the plane flies
/// around it and stops, the picture becomes the app icon, and the view zooms into
/// the column while the app appears behind it.
struct IntroTimeline {
    /// One moment of the intro.
    struct Frame: Equatable {
        /// How far the column has been put together (0...1).
        var assembly: Double
        /// How far the plane has flown (0...1).
        var flight: Double
        /// 0 while the picture fills the screen, 1 once it has the shape of the app icon.
        var iconShape: Double
        /// How much the view has zoomed into the column (1 means no zoom).
        var zoom: Double
        /// 1 while the plain background around the icon hides the app, 0 once it is gone.
        var backdrop: Double
        /// 1 while the icon covers the app, 0 when the app is fully visible.
        var opacity: Double
    }

    /// With Reduce Motion the intro only shows the finished icon and fades out.
    let reduceMotion: Bool

    /// When the app starts to appear behind the intro. Tapping the intro jumps here.
    var revealTime: Double { reduceMotion ? 1.2 : 4.25 }
    /// When the intro has disappeared.
    var duration: Double { reduceMotion ? 1.6 : 5.0 }

    func frame(at time: Double) -> Frame {
        if reduceMotion {
            return Frame(
                assembly: 1,
                flight: 1,
                iconShape: 0,
                zoom: 1,
                backdrop: 1 - Self.progress(time, from: 1.2, to: 1.6),
                opacity: 1 - Self.progress(time, from: 1.2, to: 1.6)
            )
        }
        return Frame(
            assembly: Self.progress(time, from: 0.15, to: 2.35),
            flight: Self.easeOut(Self.progress(time, from: 2.0, to: 3.8)),
            iconShape: Self.easeInOut(Self.progress(time, from: 3.85, to: 4.25)),
            zoom: 1 + 8 * Self.easeIn(Self.progress(time, from: 4.3, to: 5.0)),
            backdrop: 1 - Self.easeOut(Self.progress(time, from: 4.3, to: 4.7)),
            opacity: 1 - Self.easeIn(Self.progress(time, from: 4.55, to: 5.0))
        )
    }

    /// 0 before `start`, 1 after `end`, and a straight line in between.
    private static func progress(_ time: Double, from start: Double, to end: Double) -> Double {
        min(max((time - start) / (end - start), 0), 1)
    }

    private static func easeOut(_ x: Double) -> Double { 1 - pow(1 - x, 3) }
    private static func easeIn(_ x: Double) -> Double { x * x * x }
    private static func easeInOut(_ x: Double) -> Double {
        x < 0.5 ? 4 * x * x * x : 1 - pow(-2 * x + 2, 3) / 2
    }
}
