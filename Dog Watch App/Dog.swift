import SwiftData
import Foundation

@Model
final class Dog {
    @Attribute(.unique) var id: UUID
    var name: String
    var breed: String

    var owner: Customer?

    init(name: String = "", breed: String = "", owner: Customer? = nil) {
        self.id = UUID()
        self.name = name
        self.breed = breed
        self.owner = owner
    }
}
