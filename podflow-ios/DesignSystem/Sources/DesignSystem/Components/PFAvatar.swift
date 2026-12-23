import SwiftUI

/// A user or host avatar. Per the design system, there is no default
/// placeholder gradient or stock silhouette — an unknown user gets a solid
/// Ember-tinted initial instead, which is both more distinctive and avoids
/// the generic-gradient-avatar look this whole system was built against.
public struct PFAvatar: View {
    private let initial: String
    private let imageURL: URL?
    private let size: CGFloat

    public init(name: String, imageURL: URL? = nil, size: CGFloat = 44) {
        self.initial = String(name.trimmingCharacters(in: .whitespaces).prefix(1)).uppercased()
        self.imageURL = imageURL
        self.size = size
    }

    public var body: some View {
        Group {
            if let imageURL {
                AsyncImage(url: imageURL) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFill()
                    default:
                        initialBadge
                    }
                }
            } else {
                initialBadge
            }
        }
        .frame(width: size, height: size)
        .pfCornerRadius(PFRadius.full)
        .accessibilityHidden(true) // decorative when paired with a name label elsewhere
    }

    private var initialBadge: some View {
        ZStack {
            PFColor.ember400
            Text(initial)
                .pfSubhead()
                .foregroundStyle(PFColor.ember600)
        }
    }
}
