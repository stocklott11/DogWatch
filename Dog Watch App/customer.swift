import Foundation
import SwiftData

@Model
final class Customer {
    @Attribute(.unique) var id: UUID
    var name: String
    var phone: String
    var address: String
    var notes: String
    var createdAt: Date

    @Relationship(deleteRule: .cascade)
    var dogs: [Dog]

    @Relationship(deleteRule: .cascade)
    var jobs: [Job]

    init(
        name: String,
        phone: String = "",
        address: String = "",
        notes: String = "",
        dogs: [Dog] = [],
        jobs: [Job] = []
    ) {
        self.id = UUID()
        self.name = name
        self.phone = phone
        self.address = address
        self.notes = notes
        self.dogs = dogs
        self.jobs = jobs
        self.createdAt = Date()
    }
}
