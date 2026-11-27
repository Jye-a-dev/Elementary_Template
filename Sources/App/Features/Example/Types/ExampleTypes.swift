import Foundation

struct ExampleItem: Codable, Equatable, Identifiable, Sendable {
    let id: String
    let title: String
    let category: String
    var completed: Bool
}

struct CreateExampleRequest: Codable, Sendable {
    let title: String
    let category: String
}
