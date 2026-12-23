public struct Show: Identifiable, Hashable {
    public let id: String
    public let name: String
    public let host: Creator
    public let description: String

    public init(id: String, name: String, host: Creator, description: String = "") {
        self.id = id
        self.name = name
        self.host = host
        self.description = description
    }
}
