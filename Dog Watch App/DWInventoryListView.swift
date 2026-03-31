import SwiftUI
import SwiftData

struct DWInventoryListView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: [SortDescriptor(\DWInventoryItem.category), SortDescriptor(\DWInventoryItem.name)])
    private var items: [DWInventoryItem]
    @State private var showingAdd = false

    var body: some View {
        List {
            ForEach(items) { item in
                NavigationLink {
                    DWInventoryDetailView(item: item)
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.name)

                            Text("\(item.category) • \(item.unit)")
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            if !item.notes.isEmpty {
                                Text(item.notes)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }

                        Spacer()

                        Text("Qty: \(item.quantity)")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .onDelete(perform: delete)
        }
        .navigationTitle("Inventory")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showingAdd = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAdd) {
            AddDWInventoryItemView()
        }
    }

    private func delete(at offsets: IndexSet) {
        for i in offsets {
            context.delete(items[i])
        }
        try? context.save()
    }
}

private struct AddDWInventoryItemView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    @State private var name = ""
    @State private var category = "Wire"
    @State private var quantity: Int = 0
    @State private var unit = "each"
    @State private var notes = ""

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

    var body: some View {
        NavigationStack {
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

                    HStack(alignment: .center) {
                        Text("Quantity")
                        Spacer()
                        Picker("Quantity", selection: $quantity) {
                            ForEach(0...999, id: \.self) { value in
                                Text("\(value)").tag(value)
                            }
                        }
                        .pickerStyle(.wheel)
                        .frame(maxWidth: 150)
                    }
                }

                Section("Notes") {
                    TextField("Notes", text: $notes, axis: .vertical)
                }
            }
            .navigationTitle("New Item")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }

    private func save() {
        let item = DWInventoryItem(
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            category: category,
            quantity: quantity,
            unit: unit,
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines)
        )

        context.insert(item)
        try? context.save()
        dismiss()
    }
}
