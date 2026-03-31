import SwiftUI
import SwiftData

struct CustomerListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: [SortDescriptor(\Customer.name, order: .forward)]) private var customers: [Customer]

    @State private var searchText = ""
    @State private var showAddCustomer = false

    private var filteredCustomers: [Customer] {
        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return customers }
        return customers.filter { $0.name.localizedCaseInsensitiveContains(trimmed) }
    }

    var body: some View {
        List {
            ForEach(filteredCustomers) { customer in
                NavigationLink {
                    CustomerDetailView(customer: customer)
                } label: {
                    VStack(alignment: .leading) {
                        Text(customer.name)
                            .font(.headline)

                        if !customer.phone.isEmpty {
                            Text(customer.phone)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .onDelete(perform: deleteCustomers)
        }
        .navigationTitle("Customers")
        .searchable(text: $searchText)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button { showAddCustomer = true } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showAddCustomer) {
            AddCustomerView()
        }
    }

    private func deleteCustomers(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(filteredCustomers[index])
        }
        try? modelContext.save()
    }
}
