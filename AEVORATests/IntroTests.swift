import Foundation
import Testing
@testable import AEVORA

struct IntroTimelineTests {
    private let timeline = IntroTimeline(reduceMotion: false)

    @Test func lastsAboutFiveSeconds() {
        #expect((4.5...5.5).contains(timeline.duration))
        #expect(timeline.revealTime < timeline.duration)
    }

    @Test func startsFromRubbleWithoutThePlane() {
        let frame = timeline.frame(at: 0)
        #expect(frame.assembly == 0)
        #expect(frame.flight == 0)
        #expect(frame.iconShape == 0)
        #expect(frame.zoom == 1)
        #expect(frame.backdrop == 1)
        #expect(frame.opacity == 1)
    }

    @Test func theIconIsCompleteWhenTheAppStartsToAppear() {
        let frame = timeline.frame(at: timeline.revealTime)
        #expect(frame.assembly == 1)
        #expect(frame.flight == 1)
        #expect(frame.iconShape == 1)
        #expect(frame.zoom == 1)
        #expect(frame.opacity == 1)
    }

    @Test func thePlaneArrivesAfterTheColumnStartsToRise() {
        let frame = timeline.frame(at: 1.0)
        #expect(frame.assembly > 0)
        #expect(frame.flight == 0)
    }

    @Test func endsZoomedInAndInvisible() {
        let frame = timeline.frame(at: timeline.duration)
        #expect(frame.zoom > 5)
        #expect(frame.backdrop == 0)
        #expect(frame.opacity == 0)
    }

    @Test func reduceMotionShowsTheFinishedIconWithoutZooming() {
        let reduced = IntroTimeline(reduceMotion: true)
        #expect(reduced.duration < timeline.duration)
        for time in stride(from: 0.0, through: reduced.duration, by: 0.1) {
            let frame = reduced.frame(at: time)
            #expect(frame.assembly == 1)
            #expect(frame.flight == 1)
            #expect(frame.zoom == 1)
        }
        #expect(reduced.frame(at: reduced.duration).opacity == 0)
    }
}

struct IntroThemeTests {
    @Test func eachThemeHasItsOwnColors() {
        let styles = AppTheme.allCases.map(\.iconStyle)
        for (index, style) in styles.enumerated() {
            #expect(!styles[(index + 1)...].contains(style))
        }
    }

    @Test func theAppIconUsesTheDefaultTheme() {
        #expect(IconArtwork().style == UserDefaultsSettingsStore.defaultTheme.iconStyle)
    }
}

struct IconGeometryTests {
    @Test func thePlaneStartsOutsideThePictureOnTheRight() {
        let start = IconGeometry.point(at: IconGeometry.u(forFlight: 0))
        #expect(start.x > 1)
    }

    @Test func thePlaneStopsInsideThePictureInFrontOfTheColumn() {
        let end = IconGeometry.u(forFlight: 1)
        let point = IconGeometry.point(at: end)
        #expect(end == IconGeometry.finalU)
        #expect((0...1).contains(point.x) && (0...1).contains(point.y))
        #expect(IconGeometry.depth(at: end) > 0)
    }

    @Test func thePlaneGoesBehindTheColumnOnItsWay() {
        let back = IconGeometry.u(forFlight: 0.45)
        #expect(IconGeometry.depth(at: back) < 0)
    }

    @Test func flightOutsideTheRangeIsClamped() {
        #expect(IconGeometry.u(forFlight: -1) == IconGeometry.u(forFlight: 0))
        #expect(IconGeometry.u(forFlight: 2) == IconGeometry.u(forFlight: 1))
    }

    @Test func columnBlocksMoveInOrderFromTheBottom() {
        let starts = ColumnPiece.allCases.map(\.assemblyWindow.lowerBound)
        #expect(starts == starts.sorted())
        #expect(ColumnPiece.allCases.allSatisfy { $0.assemblyWindow.upperBound < 1 })
    }
}
