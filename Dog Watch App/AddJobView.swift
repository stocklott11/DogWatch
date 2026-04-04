import SwiftUI
import SwiftData

struct AddJobView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @Query(sort: [SortDescriptor(\DWInventoryItem.category, order: .forward), SortDescriptor(\DWInventoryItem.name, order: .forward)])
    private var inventoryItems: [DWInventoryItem]

    let customer: Customer

    @State private var date = Date()
    @State private var jobType = "Installation"
    @State private var notes = ""

    @State private var selectedMaterials: [SelectedMaterial] = []
    @State private var errorMessage = ""

    private let jobTypes = ["Installation", "Follow Up / Service"]

    var body: some View {
        NavigationStack {
            Form {
                Section("Job Info") {
                    DatePicker("Date", selection: $date, displayedComponents: .date)

                    Picker("Type", selection: $jobType) {
                        ForEach(jobTypes, id: \.self) { type in
                            Text(type).tag(type)
                        }
                    }
                }

                Section("Materials Used") {
                    if inventoryItems.isEmpty {
                        Text("No inventory items available yet.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach($selectedMaterials) { $entry in
                            VStack(alignment: .leading, spacing: 8) {
                                Picker("Material", selection: $entry.inventoryItemID) {
                                    ForEach(inventoryItems) { item in
                                        Text("\(item.name) (\(item.category))").tag(Optional(item.id))
                                    }
                                }

                                HStack {
                                    Text("Quantity Used")
                                    Spacer()
                                    Stepper("\(entry.quantityUsed)", value: $entry.quantityUsed, in: 0...999)
                                }

                                if let inventoryItem = inventoryItems.first(where: { $0.id == entry.inventoryItemID }) {
                                    Text("Available: \(inventoryItem.quantity) \(inventoryItem.unit)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                        .onDelete(perform: deleteMaterial)

                        Button {
                            if let firstItem = inventoryItems.first {
                                selectedMaterials.append(
                                    SelectedMaterial(inventoryItemID: firstItem.id, quantityUsed: 0)
                                )
                            }
                        } label: {
                            Label("Add Material", systemImage: "plus")
                        }
                    }
                }

                Section("Notes") {
                    TextEditor(text: $notes)
                        .frame(minHeight: 120)
                }

                if !errorMessage.isEmpty {
                    Section {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("Add Job")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        save()
                    }
                }
            }
        }
    }

    private func deleteMaterial(at offsets: IndexSet) {
        selectedMaterials.remove(atOffsets: offsets)
    }

    private func save() {
        errorMessage = ""

        for entry in selectedMaterials {
            guard entry.quantityUsed > 0 else { continue }

            guard let itemID = entry.inventoryItemID,
                  let inventoryItem = inventoryItems.first(where: { $0.id == itemID }) else {
                errorMessage = "One of the selected materials is invalid."
                return
            }

            if entry.quantityUsed > inventoryItem.quantity {
                errorMessage = "Not enough inventory for \(inventoryItem.name)."
                return
            }
        }

        let job = Job(
            date: date,
            jobType: jobType,
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines),
            customer: customer
        )

        modelContext.insert(job)
        customer.jobs.append(job)

        for entry in selectedMaterials {
            guard entry.quantityUsed > 0 else { continue }

            guard let itemID = entry.inventoryItemID,
                  let inventoryItem = inventoryItems.first(where: { $0.id == itemID }) else {
                continue
            }

            let jobMaterial = JobMaterial(
                quantityUsed: entry.quantityUsed,
                job: job,
                inventoryItem: inventoryItem
            )

            modelContext.insert(jobMaterial)
            job.materialsUsed.append(jobMaterial)

            inventoryItem.quantity -= entry.quantityUsed
        }

        do {
            try modelContext.save()
            dismiss()
        } catch {
            errorMessage = "Failed to save job."
            print("Failed to save job: \(error)")
        }
    }
}

private struct SelectedMaterial: Identifiable {
    let id = UUID()
    var inventoryItemID: UUID?
    var quantityUsed: Int
}
