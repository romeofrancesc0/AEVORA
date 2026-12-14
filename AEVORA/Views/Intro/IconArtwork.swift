import SwiftUI

/// The picture of the app icon: a Greek column, for history, with a plane flying
/// around it, for travel.
///
/// The intro builds the same picture piece by piece, so the last frame of the
/// intro is the icon itself. With the default values the picture is complete.
/// It uses SwiftUI only, without UIKit, so the icon image can also be rendered on a Mac.
struct IconArtwork: View {
    /// The colors of the sky behind the column.
    var style: IconStyle = .volcano
    /// How far the column has been put together, from 0 (all rubble) to 1 (complete).
    var assembly: Double = 1
    /// How far the plane has flown, from 0 (outside the picture, on the right) to 1 (in place).
    var flight: Double = 1

    var body: some View {
        ZStack {
            IconBackground(style: style)
            Canvas { context, size in
                IconPainter(side: min(size.width, size.height), assembly: assembly, flight: flight)
                    .paint(in: &context)
            }
        }
        .aspectRatio(1, contentMode: .fit)
    }
}

/// The sky behind the column, from the top to the bottom of the picture.
struct IconBackground: View {
    let style: IconStyle

    var body: some View {
        ZStack {
            LinearGradient(
                stops: [
                    .init(color: style.skyTop, location: 0),
                    .init(color: style.skyMiddle, location: 0.5),
                    .init(color: style.skyBottom, location: 1),
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            GeometryReader { proxy in
                let side = min(proxy.size.width, proxy.size.height)
                RadialGradient(
                    colors: [style.glow.opacity(0.55), style.glow.opacity(0)],
                    center: UnitPoint(x: 0.5, y: 0.6),
                    startRadius: 0,
                    // Fades out before the edges, so the intro can extend the sky around it.
                    endRadius: side * 0.4
                )
            }
        }
    }
}

/// The colors of the sky in the picture. The intro uses the ones of the theme
/// chosen by the user; the app icon uses the default theme, Volcano.
struct IconStyle: Equatable {
    let skyTop: Color
    let skyMiddle: Color
    let skyBottom: Color
    /// The soft light behind the column.
    let glow: Color

    /// "Oceano e tramonto": deep Atlantic blue fading into a warm sunset.
    static let ocean = IconStyle(
        skyTop: Color(artworkHex: 0x0A2C4E),
        skyMiddle: Color(artworkHex: 0x0E7C8E),
        skyBottom: Color(artworkHex: 0xF4936A),
        glow: Color(artworkHex: 0xFFD79E)
    )

    /// "Volcán y Calima": a basalt night over glowing lava and the golden calima haze.
    static let volcano = IconStyle(
        skyTop: Color(artworkHex: 0x22091F),
        skyMiddle: Color(artworkHex: 0xB8301C),
        skyBottom: Color(artworkHex: 0xF6A33A),
        glow: Color(artworkHex: 0xFFD9A0)
    )

    /// "Laurisilva y Buganvilla": the dark laurel forest in its mist, with bougainvillea pink.
    static let laurelForest = IconStyle(
        skyTop: Color(artworkHex: 0x06231B),
        skyMiddle: Color(artworkHex: 0x0E7A55),
        skyBottom: Color(artworkHex: 0xE56BA3),
        glow: Color(artworkHex: 0xEAF7D9)
    )
}

/// The colors of the icon that are the same in every theme.
enum IconColors {
    static let marbleLight = Color(artworkHex: 0xFFFBF3)
    static let marbleMiddle = Color(artworkHex: 0xF1E6D2)
    static let marbleDark = Color(artworkHex: 0xC9B596)
    static let marbleLine = Color(artworkHex: 0x8F7A57)

    static let trail = Color.white
    static let plane = Color.white
}

// MARK: - Geometry

/// Where things are in the icon, in a square of side 1 with the origin at the top left.
enum IconGeometry {
    /// Center, radii and tilt of the plane's orbit around the column.
    static let orbitCenter = CGPoint(x: 0.5, y: 0.5)
    static let orbitRadiusX = 0.41
    static let orbitRadiusY = 0.105
    static let orbitTilt = -12.0 * .pi / 180

    /// The plane's path is measured by `u`. From -1 to 0 it flies in a straight line from
    /// outside the picture on the right to the back of the orbit; after 0 it follows the orbit.
    static let entryLength = 0.95
    /// Angle on the orbit where the straight line joins it: the top, behind the column.
    static let entryAngle = 1.5 * .pi
    /// Angle where the plane stops: in front of the column, on the right.
    static let finalAngle = 0.2 * .pi
    /// Value of `u` where the plane stops.
    static let finalU = entryAngle - finalAngle
    /// How much of the path the trail covers behind the plane.
    static let trailLength = 4.0

    /// The value of `u` for a flight progress from 0 to 1.
    static func u(forFlight flight: Double) -> Double {
        -1 + min(max(flight, 0), 1) * (finalU + 1)
    }

    /// The plane's position for `u`.
    static func point(at u: Double) -> CGPoint {
        let local: CGPoint
        if u < 0 {
            local = CGPoint(x: -u * entryLength, y: -orbitRadiusY)
        } else {
            let angle = entryAngle - u
            local = CGPoint(x: orbitRadiusX * cos(angle), y: orbitRadiusY * sin(angle))
        }
        return rotated(local, offsetBy: orbitCenter)
    }

    /// The direction the plane flies at `u`, as an angle in radians (0 points right).
    static func heading(at u: Double) -> Double {
        let local: CGPoint
        if u < 0 {
            local = CGPoint(x: -1, y: 0)
        } else {
            let angle = entryAngle - u
            local = CGPoint(x: orbitRadiusX * sin(angle), y: -orbitRadiusY * cos(angle))
        }
        let direction = rotated(local, offsetBy: .zero)
        return atan2(direction.y, direction.x)
    }

    /// From -1 (behind the column) to 1 (in front of it).
    static func depth(at u: Double) -> Double {
        u < 0 ? -1 : sin(entryAngle - u)
    }

    private static func rotated(_ point: CGPoint, offsetBy origin: CGPoint) -> CGPoint {
        CGPoint(
            x: origin.x + point.x * cos(orbitTilt) - point.y * sin(orbitTilt),
            y: origin.y + point.x * sin(orbitTilt) + point.y * cos(orbitTilt)
        )
    }
}

// MARK: - The column

/// One block of the column. The intro moves each one from the rubble into place.
enum ColumnPiece: Int, CaseIterable {
    case lowerStep, upperStep, base, drum1, drum2, drum3, drum4, echinus, abacus

    /// Center and size of the block in its place.
    var frame: (center: CGPoint, width: Double, height: Double) {
        switch self {
        case .lowerStep: return (CGPoint(x: 0.5, y: 0.795), 0.50, 0.040)
        case .upperStep: return (CGPoint(x: 0.5, y: 0.7575), 0.42, 0.035)
        case .base: return (CGPoint(x: 0.5, y: 0.726), 0.27, 0.028)
        case .drum1, .drum2, .drum3, .drum4:
            let index = Double(rawValue - ColumnPiece.drum1.rawValue)
            let bottom = Self.shaftBottom - index * Self.drumHeight
            return (CGPoint(x: 0.5, y: bottom - Self.drumHeight / 2), Self.shaftWidth(at: index), Self.drumHeight)
        case .echinus: return (CGPoint(x: 0.5, y: 0.284), 0.25, 0.032)
        case .abacus: return (CGPoint(x: 0.5, y: 0.2695), 0.38, 0.075)
        }
    }

    /// Where the block lies on the ground before the column is built, and how it is turned.
    var rubble: (center: CGPoint, degrees: Double) {
        switch self {
        case .lowerStep: (CGPoint(x: 0.50, y: 0.95), 0)
        case .upperStep: (CGPoint(x: 0.28, y: 0.92), -12)
        case .base: (CGPoint(x: 0.73, y: 0.92), 14)
        case .drum1: (CGPoint(x: 0.17, y: 0.87), -78)
        case .drum2: (CGPoint(x: 0.83, y: 0.86), 82)
        case .drum3: (CGPoint(x: 0.36, y: 0.90), 96)
        case .drum4: (CGPoint(x: 0.64, y: 0.89), -88)
        case .echinus: (CGPoint(x: 0.12, y: 0.93), 160)
        case .abacus: (CGPoint(x: 0.88, y: 0.92), -150)
        }
    }

    /// The part of `assembly` (0...1) during which this block moves into place.
    var assemblyWindow: ClosedRange<Double> {
        let start = Double(rawValue) * 0.075
        return start...(start + 0.25)
    }

    static let shaftBottom = 0.712
    static let drumHeight = 0.103
    static let shaftWidthBottom = 0.205
    static let shaftWidthTop = 0.175

    /// Width of the shaft at the bottom of drum `index`, and at its top with `index + 1`.
    static func shaftWidth(at index: Double) -> Double {
        shaftWidthBottom + (shaftWidthTop - shaftWidthBottom) * index / 4
    }
}

// MARK: - Drawing

/// Draws the column, the trail and the plane into a canvas.
private struct IconPainter {
    let side: Double
    let assembly: Double
    let flight: Double

    func paint(in context: inout GraphicsContext) {
        let u = IconGeometry.u(forFlight: flight)
        // The parts of the orbit behind the column are drawn first, so the column hides them.
        drawTrail(in: &context, planeU: u, inFront: false)
        drawPlane(in: &context, u: u, inFront: false)
        for piece in ColumnPiece.allCases {
            drawPiece(piece, in: &context)
        }
        drawTrail(in: &context, planeU: u, inFront: true)
        drawPlane(in: &context, u: u, inFront: true)
    }

    private func scaled(_ point: CGPoint) -> CGPoint {
        CGPoint(x: point.x * side, y: point.y * side)
    }

    // MARK: Plane and trail

    private func drawPlane(in context: inout GraphicsContext, u: Double, inFront: Bool) {
        guard flight > 0, (IconGeometry.depth(at: u) >= 0) == inFront else { return }
        var image = context.resolve(Image(systemName: "airplane"))
        image.shading = .color(IconColors.plane)
        let perspective = 1 + 0.18 * IconGeometry.depth(at: u)
        let height = side * 0.12 * perspective
        let width = height * image.size.width / max(image.size.height, 1)

        context.drawLayer { layer in
            let position = scaled(IconGeometry.point(at: u))
            layer.translateBy(x: position.x, y: position.y)
            layer.rotate(by: .radians(IconGeometry.heading(at: u)))
            layer.addFilter(.shadow(color: .black.opacity(0.28), radius: side * 0.012, x: 0, y: side * 0.008))
            layer.draw(image, in: CGRect(x: -width / 2, y: -height / 2, width: width, height: height))
        }
    }

    private func drawTrail(in context: inout GraphicsContext, planeU: Double, inFront: Bool) {
        let end = planeU - 0.13
        let start = max(-1, planeU - IconGeometry.trailLength)
        guard flight > 0, end > start else { return }
        let step = 0.012
        var u = start
        while u < end {
            let next = min(u + step, end)
            let middle = (u + next) / 2
            if (IconGeometry.depth(at: middle) >= 0) == inFront {
                // 0 at the tail of the trail, 1 next to the plane.
                let position = (middle - (planeU - IconGeometry.trailLength)) / IconGeometry.trailLength
                let perspective = 1 + 0.18 * IconGeometry.depth(at: middle)
                var segment = Path()
                segment.move(to: scaled(IconGeometry.point(at: u)))
                segment.addLine(to: scaled(IconGeometry.point(at: next)))
                context.stroke(
                    segment,
                    with: .color(IconColors.trail.opacity(0.9 * pow(position, 1.4))),
                    style: StrokeStyle(lineWidth: side * (0.004 + 0.02 * position) * perspective, lineCap: .butt)
                )
            }
            u = next
        }
    }

    // MARK: Column

    private func drawPiece(_ piece: ColumnPiece, in context: inout GraphicsContext) {
        let window = piece.assemblyWindow
        let progress = (assembly - window.lowerBound) / (window.upperBound - window.lowerBound)
        guard progress > 0 else { return }
        let clamped = min(progress, 1)
        let eased = Self.easeOutBack(clamped)

        let target = piece.frame
        let rubble = piece.rubble
        // The block rises in an arc from the ground to its place.
        let lift = sin(.pi * clamped) * 0.10
        let center = CGPoint(
            x: rubble.center.x + (target.center.x - rubble.center.x) * eased,
            y: rubble.center.y + (target.center.y - rubble.center.y) * eased - lift
        )
        let degrees = rubble.degrees * (1 - min(eased, 1))
        let scale = 0.85 + 0.15 * min(eased, 1)

        context.drawLayer { layer in
            layer.opacity = min(clamped / 0.35, 1)
            let position = scaled(center)
            layer.translateBy(x: position.x, y: position.y)
            layer.rotate(by: .degrees(degrees))
            layer.scaleBy(x: scale, y: scale)
            drawShape(of: piece, width: target.width * side, height: target.height * side, in: &layer)
        }

        if progress > 1 && progress < 1.6 {
            drawDust(around: scaled(target.center), width: target.width * side, progress: (progress - 1) / 0.6, in: &context)
        }
    }

    /// A small puff of dust when a block lands in its place.
    private func drawDust(around center: CGPoint, width: Double, progress: Double, in context: inout GraphicsContext) {
        for index in 0..<8 {
            let direction = index < 4 ? -1.0 : 1.0
            let spread = Double(index % 4) / 3
            let x = center.x + direction * (width / 2 + side * (0.01 + 0.05 * progress) * (0.5 + spread))
            let y = center.y - side * (0.005 + 0.03 * progress * (0.4 + spread))
            let radius = side * (0.004 + 0.006 * spread) * (1 - 0.4 * progress)
            context.fill(
                Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)),
                with: .color(IconColors.marbleMiddle.opacity(0.7 * (1 - progress)))
            )
        }
    }

    private func drawShape(of piece: ColumnPiece, width: Double, height: Double, in context: inout GraphicsContext) {
        let marble = GraphicsContext.Shading.linearGradient(
            Gradient(stops: [
                .init(color: IconColors.marbleLight, location: 0),
                .init(color: IconColors.marbleMiddle, location: 0.55),
                .init(color: IconColors.marbleDark, location: 1),
            ]),
            startPoint: CGPoint(x: -width / 2, y: 0),
            endPoint: CGPoint(x: width / 2, y: 0)
        )
        let line = GraphicsContext.Shading.color(IconColors.marbleLine.opacity(0.45))
        let lineWidth = side * 0.004

        switch piece {
        case .lowerStep, .upperStep:
            let block = Path(CGRect(x: -width / 2, y: -height / 2, width: width, height: height))
            context.fill(block, with: marble)
            context.stroke(block, with: line, lineWidth: lineWidth)

        case .base:
            let block = Path(roundedRect: CGRect(x: -width / 2, y: -height / 2, width: width, height: height), cornerRadius: height / 2)
            context.fill(block, with: marble)
            context.stroke(block, with: line, lineWidth: lineWidth)

        case .drum1, .drum2, .drum3, .drum4:
            let index = Double(piece.rawValue - ColumnPiece.drum1.rawValue)
            let bottomWidth = ColumnPiece.shaftWidth(at: index) * side
            let topWidth = ColumnPiece.shaftWidth(at: index + 1) * side
            let drum = trapezoid(top: topWidth, bottom: bottomWidth, height: height)
            context.fill(drum, with: marble)
            // Flutes: the vertical grooves of a Greek column.
            var flutes = Path()
            for fraction in [-0.62, -0.31, 0, 0.31, 0.62] {
                flutes.move(to: CGPoint(x: fraction * topWidth / 2, y: -height / 2))
                flutes.addLine(to: CGPoint(x: fraction * bottomWidth / 2, y: height / 2))
            }
            context.stroke(flutes, with: line, lineWidth: lineWidth)
            context.stroke(drum, with: line, lineWidth: lineWidth)

        case .echinus:
            let block = trapezoid(top: width, bottom: width * 0.72, height: height)
            context.fill(block, with: marble)
            context.stroke(block, with: line, lineWidth: lineWidth)

        case .abacus:
            // The slab on top, with the two spirals (volutes) of an Ionic capital under its ends.
            let slabWidth = width * 0.86
            let slabHeight = height * 0.40
            let slab = Path(CGRect(x: -slabWidth / 2, y: -height / 2, width: slabWidth, height: slabHeight))
            let radius = height * 0.40
            let volutesY = -height / 2 + slabHeight + radius * 0.55
            let volutesX = width / 2 - radius
            let band = Path(CGRect(x: -volutesX, y: -height / 2 + slabHeight, width: volutesX * 2, height: radius * 1.2))
            context.fill(band, with: marble)
            context.stroke(band, with: line, lineWidth: lineWidth)
            context.fill(slab, with: marble)
            context.stroke(slab, with: line, lineWidth: lineWidth)
            for direction in [-1.0, 1.0] {
                let center = CGPoint(x: direction * volutesX, y: volutesY)
                for (ring, filled) in [(1.0, false), (0.58, false), (0.2, true)] {
                    let r = radius * ring
                    let circle = Path(ellipseIn: CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2))
                    if filled {
                        context.fill(circle, with: line)
                    } else {
                        context.fill(circle, with: marble)
                        context.stroke(circle, with: line, lineWidth: lineWidth)
                    }
                }
            }
        }
    }

    private func trapezoid(top: Double, bottom: Double, height: Double) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: -top / 2, y: -height / 2))
        path.addLine(to: CGPoint(x: top / 2, y: -height / 2))
        path.addLine(to: CGPoint(x: bottom / 2, y: height / 2))
        path.addLine(to: CGPoint(x: -bottom / 2, y: height / 2))
        path.closeSubpath()
        return path
    }

    /// Ease out with a small overshoot, so each block settles into place.
    private static func easeOutBack(_ x: Double) -> Double {
        let c1 = 1.3
        let c3 = c1 + 1
        return 1 + c3 * pow(x - 1, 3) + c1 * pow(x - 1, 2)
    }
}

private extension Color {
    /// A color from a hex value such as 0xFF8800, without UIKit.
    init(artworkHex hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}

#Preview("Icon") {
    IconArtwork()
        .frame(width: 300, height: 300)
        .clipShape(RoundedRectangle(cornerRadius: 300 * 0.2237, style: .continuous))
}

#Preview("Themes") {
    VStack {
        ForEach([IconStyle.ocean, .volcano, .laurelForest], id: \.skyMiddle) { style in
            IconArtwork(style: style)
                .frame(width: 180, height: 180)
                .clipShape(RoundedRectangle(cornerRadius: 180 * 0.2237, style: .continuous))
        }
    }
}

#Preview("Half built") {
    IconArtwork(assembly: 0.5, flight: 0)
        .frame(width: 300, height: 300)
}
