import Foundation
import SwiftData

@Model
final class Job {
    @Attribute(.unique) var id: UUID
    var date: Date
    var jobType: String
    var notes: String
    var createdAt: Date

    var customer: Customer?

    @Relationship(deleteRule: .cascade)
    var materialsUsed: [JobMaterial]

    init(
        date: Date = Date(),
        jobType: String = "Installation",
        notes: String = "",
        customer: Customer? = nil,
        materialsUsed: [JobMaterial] = []
    ) {
        self.id = UUID()
        self.date = date
        self.jobType = jobType
        self.notes = notes
        self.customer = customer
        self.materialsUsed = materialsUsed
        self.createdAt = Date()
    }
}
