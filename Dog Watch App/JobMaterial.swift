import Foundation
import SwiftData

@Model
final class JobMaterial {
    @Attribute(.unique) var id: UUID
    var quantityUsed: Int

    var job: Job?
    var inventoryItem: DWInventoryItem?

    init(
        quantityUsed: Int = 0,
        job: Job? = nil,
        inventoryItem: DWInventoryItem? = nil
    ) {
        self.id = UUID()
        self.quantityUsed = quantityUsed
        self.job = job
        self.inventoryItem = inventoryItem
    }
}
