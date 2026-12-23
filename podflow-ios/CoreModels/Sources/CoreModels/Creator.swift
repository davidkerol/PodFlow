/// A host or creator. Pulled out of `Show` (which previously just carried a
/// `hostName: String`) now that a real Creator Profile screen needs a bio
/// and an identity worth navigating to — a bare string can't be tapped.
public struct Creator: Identifiable, Hashable {
    public let id: String
    public let name: String
    public let bio: String

    public init(id: String, name: String, bio: String) {
        self.id = id
        self.name = name
        self.bio = bio
    }
}
