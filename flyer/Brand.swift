import Foundation

struct Brand: Identifiable, Codable, Hashable {
    let id: UUID
    let name: String
    let marketingImageURL: URL
    let logoURL: URL
}

// Optional mock for previews/testing
extension Brand {
    static let mock = Brand(
        id: UUID(),
        name: "Acme",
        marketingImageURL: URL(string: "https://picsum.photos/800/400")!,
        logoURL: URL(string: "https://picsum.photos/seed/logo/120/120")!
    )
    static let mocks: [Brand] = [
        .mock,
        Brand(id: UUID(), name: "Globex", marketingImageURL: URL(string: "https://picsum.photos/seed/2/800/400")!, logoURL: URL(string: "https://picsum.photos/seed/logo2/120/120")!),
        Brand(id: UUID(), name: "Initech", marketingImageURL: URL(string: "https://picsum.photos/seed/3/800/400")!, logoURL: URL(string: "https://picsum.photos/seed/logo3/120/120")!)
    ]
}
