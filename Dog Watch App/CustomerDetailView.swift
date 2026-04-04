import SwiftUI
import SwiftData

struct CustomerDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.editMode) private var editMode
    @Bindable var customer: Customer

    @State private var showingAddJob = false

    var body: some View {
        Form {
            Section("Info") {
                if isEditing {
                    TextField("Name", text: $customer.name)
                    TextField("Phone", text: $customer.phone)
                    TextField("Address", text: $customer.address)
                } else {
                    LabeledContent("Name", value: customer.name)

                    let phone = customer.phone.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !phone.isEmpty {
                        LabeledContent("Phone", value: phone)
                    }

                    let address = customer.address.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !address.isEmpty {
                        LabeledContent("Address", value: address)
                    }
                }
            }

            Section("Dogs") {
                if customer.dogs.isEmpty {
                    Text("No dogs added")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(customer.dogs) { dog in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(dog.name)
                                .font(.headline)

                            if !dog.breed.isEmpty {
                                Text(dog.breed)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }

            Section {
                if customer.jobs.isEmpty {
                    Text("No jobs added")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(customer.jobs.sorted(by: { $0.date > $1.date })) { job in
                        NavigationLink(destination: JobDetailView(job: job)) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(job.jobType)
                                    .font(.headline)

                                Text(job.date, style: .date)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)

                                if !job.materialsUsed.isEmpty {
                                    if let first = job.materialsUsed.first?.inventoryItem?.name {
                                        Text("Used: \(first)\(job.materialsUsed.count > 1 ? " + more" : "")")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }

                                let trimmedNotes = job.notes.trimmingCharacters(in: .whitespacesAndNewlines)
                                if !trimmedNotes.isEmpty {
                                    Text(trimmedNotes)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(2)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }

                Button {
                    showingAddJob = true
                } label: {
                    Label("Add Job", systemImage: "plus")
                }
            } header: {
                Text("Jobs")
            }

            Section("Notes") {
                if isEditing {
                    TextEditor(text: $customer.notes)
                        .frame(minHeight: 120)
                } else {
                    let notes = customer.notes.trimmingCharacters(in: .whitespacesAndNewlines)
                    Text(notes.isEmpty ? "No notes" : notes)
                        .foregroundStyle(notes.isEmpty ? .secondary : .primary)
                }
            }
        }
        .navigationTitle(customer.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Customer" : customer.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                if isEditing {
                    Button("Save") {
                        saveAndStopEditing()
                    }
                } else {
                    Button("Edit") {
                        startEditing()
                    }
                }
            }
        }
        .sheet(isPresented: $showingAddJob) {
            AddJobView(customer: customer)
        }
    }

    private var isEditing: Bool {
        editMode?.wrappedValue == .active
    }

    private func startEditing() {
        editMode?.wrappedValue = .active
    }

    private func saveAndStopEditing() {
        do {
            try modelContext.save()
        } catch {
            print("Save failed: \(error)")
        }
        editMode?.wrappedValue = .inactive
    }
}
