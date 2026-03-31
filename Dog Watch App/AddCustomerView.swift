import SwiftUI
import SwiftData

struct AddCustomerView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var name = ""
    @State private var phone = ""
    @State private var address = ""
    @State private var notes = ""
    @State private var dogCount: Int = 1
    @State private var dogs: [(name: String, breed: String)] = []

    var body: some View {
        NavigationStack {
            Form {
                Section("Customer") {
                    TextField("Name", text: $name)
                    TextField("Phone", text: $phone)
                    TextField("Address", text: $address)
                }

                Section("Dogs") {
                    Picker("Number of Dogs", selection: $dogCount) {
                        ForEach(0...10, id: \.self) { count in
                            Text("\(count)").tag(count)
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .onChange(of: dogCount) { _, newValue in
                        if newValue > dogs.count {
                            dogs.append(contentsOf: Array(repeating: (name: "", breed: ""), count: newValue - dogs.count))
                        } else if newValue < dogs.count {
                            dogs.removeLast(dogs.count - newValue)
                        }
                    }

                    ForEach(Array(dogs.enumerated()), id: \.offset) { index, _ in
                        Section("Dog #\(index + 1)") {
                            TextField("Dog's Name", text: Binding(
                                get: { dogs[index].name },
                                set: { dogs[index].name = $0 }
                            ))
                            TextField("Dog Breed", text: Binding(
                                get: { dogs[index].breed },
                                set: { dogs[index].breed = $0 }
                            ))
                        }
                    }
                }

                Section("Notes") {
                    TextEditor(text: $notes)
                        .frame(minHeight: 100)
                }
            }
            .onAppear {
                if dogs.isEmpty && dogCount > 0 {
                    dogs = Array(repeating: (name: "", breed: ""), count: dogCount)
                }
            }
            .navigationTitle("Add Customer")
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
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }

    private func save() {
        let customer = Customer(
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            phone: phone.trimmingCharacters(in: .whitespacesAndNewlines),
            address: address.trimmingCharacters(in: .whitespacesAndNewlines),
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines)
        )

        modelContext.insert(customer)

        for pair in dogs {
            let trimmedName = pair.name.trimmingCharacters(in: .whitespacesAndNewlines)
            let trimmedBreed = pair.breed.trimmingCharacters(in: .whitespacesAndNewlines)

            if !trimmedName.isEmpty || !trimmedBreed.isEmpty {
                let dog = Dog(name: trimmedName, breed: trimmedBreed, owner: customer)
                modelContext.insert(dog)
                customer.dogs.append(dog)
            }
        }

        try? modelContext.save()
        dismiss()
    }
}
