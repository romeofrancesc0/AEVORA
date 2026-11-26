import SwiftUI

extension View {
    /// Puts the view on a glass surface (Liquid Glass on iOS 26 and later,
    /// a blurred material with a soft edge on older versions).
    ///
    /// - Parameters:
    ///   - tint: Color the glass is tinted with, for prominent buttons.
    ///   - interactive: Whether the glass reacts to touch (buttons only).
    @ViewBuilder
    func appGlass<S: InsettableShape>(in shape: S, tint: Color? = nil, interactive: Bool = false) -> some View {
        if #available(iOS 26, *) {
            glassEffect(.regular.tint(tint).interactive(interactive), in: shape)
        } else {
            background {
                shape.fill(.regularMaterial)
                if let tint {
                    shape.fill(tint.opacity(0.85))
                }
            }
            .overlay {
                shape.strokeBorder(.white.opacity(0.25), lineWidth: 0.5)
            }
        }
    }
}
