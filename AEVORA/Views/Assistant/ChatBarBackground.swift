import SwiftUI

extension View {
    /// Frosted background for a bar at the top or bottom of the chat. It fades out
    /// towards the messages, so they slide softly under the bar instead of being cut.
    func chatBarBackground(edge: VerticalEdge) -> some View {
        background {
            Rectangle()
                .fill(.regularMaterial)
                .mask {
                    LinearGradient(
                        stops: [
                            .init(color: .black, location: 0),
                            .init(color: .black, location: 0.55),
                            .init(color: .clear, location: 1),
                        ],
                        startPoint: edge == .top ? .top : .bottom,
                        endPoint: edge == .top ? .bottom : .top
                    )
                }
                .ignoresSafeArea(edges: edge == .top ? .top : .bottom)
        }
    }
}
