import SwiftUI
import SwiftData

struct DWInventoryDetailView: View {
    let item: DWInventoryItem
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var name: String
    @State private var category: String
    @State private var quantity: Int
    @State private var unit: String
    @State private var notes: String

    private let categories = [
        "Wire",
        "Caulk",
        "Receivers",
        "Collars",
        "Flags",
        "Lightning Protection",
        "In Unit Systems",
        "Other"
    ]

    private let units = [
        "each",
        "ft",
        "tube",
        "box"
    ]

    init(item: DWInventoryItem) {
        self.item = item
        _name = State(initialValue: item.name)
        _category = State(initialValue: item.category)
        _quantity = State(initialValue: item.quantity)
        _unit = State(initialValue: item.unit)
        _notes = State(initialValue: item.notes)
    }

    var body: some View {
        Form {
            Section("Item Info") {
                TextField("Name", text: $name)

                Picker("Category", selection: $category) {
                    ForEach(categories, id: \.self) { value in
                        Text(value).tag(value)
                    }
                }

                Picker("Unit", selection: $unit) {
                    ForEach(units, id: \.self) { value in
                        Text(value).tag(value)
                    }
                }
            }

            Section("Quantity") {
                Stepper(value: $quantity, in: 0...1000) {
                    Text("\(quantity)")
                }
            }

            Section("Notes") {
                TextEditor(text: $notes)
                    .frame(minHeight: 100)
            }

            Section {
                Button(role: .destructive) {
                    context.delete(item)
                    try? context.save()
                    dismiss()
                } label: {
                    Text("Delete")
                }
            }
        }
        .navigationTitle("Inventory Item")
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    item.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
                    item.category = category
                    item.quantity = quantity
                    item.unit = unit
                    item.notes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
                    try? context.save()
                    dismiss()
                }
            }
        }
    }
}

#Preview {
    let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: DWInventoryItem.self, configurations: configuration)
    let context = container.mainContext
    let sample = DWInventoryItem(name: "Sample Item", category: "Wire", quantity: 5, unit: "ft", notes: "Sample notes")
    context.insert(sample)

    return NavigationStack {
        DWInventoryDetailView(item: sample)
    }
    .modelContainer(container)
}
