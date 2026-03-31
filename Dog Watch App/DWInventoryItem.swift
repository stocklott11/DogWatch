import Foundation
import SwiftData

@Model
final class DWInventoryItem {
    @Attribute(.unique) var id: UUID
    var name: String
    var category: String
    var quantity: Int
    var unit: String
    var notes: String
    var createdAt: Date

    init(
        name: String,
        category: String = "Other",
        quantity: Int = 0,
        unit: String = "each",
        notes: String = ""
    ) {
        self.id = UUID()
        self.name = name
        self.category = category
        self.quantity = quantity
        self.unit = unit
        self.notes = notes
        self.createdAt = Date()
    }
}
