import SwiftUI
import SwiftData

struct JobDetailView: View {
    let job: Job

    var body: some View {
        Form {
            Section("Job Info") {
                HStack {
                    Text("Type")
                    Spacer()
                    Text(job.jobType)
                        .foregroundStyle(.secondary)
                }

                HStack {
                    Text("Date")
                    Spacer()
                    Text(job.date.formatted(date: .abbreviated, time: .omitted))
                        .foregroundStyle(.secondary)
                }
            }

            Section("Materials Used") {
                if job.materialsUsed.isEmpty {
                    Text("No materials recorded")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(job.materialsUsed) { material in
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(material.inventoryItem?.name ?? "Unknown Item")
                                    .font(.headline)

                                if let category = material.inventoryItem?.category,
                                   !category.isEmpty {
                                    Text(category)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }

                            Spacer()

                            Text("\(material.quantityUsed)")
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }

            Section("Notes") {
                let trimmedNotes = job.notes.trimmingCharacters(in: .whitespacesAndNewlines)

                Text(trimmedNotes.isEmpty ? "No notes" : trimmedNotes)
                    .foregroundStyle(trimmedNotes.isEmpty ? .secondary : .primary)
            }
        }
        .navigationTitle("Job Details")
        .navigationBarTitleDisplayMode(.inline)
    }
}
