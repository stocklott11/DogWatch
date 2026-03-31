import SwiftUI
import SwiftData

struct HomeView: View {
    @EnvironmentObject private var session: SessionManager

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
                
                Image("dogwatchLogo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 300)
                    .opacity(0.7)
                    .offset(y: 80)
                
                List {
                    Section {
                        NavigationLink(destination: CustomerListView()) {
                            Label("Customers", systemImage: "person.3")
                        }
                        
                        NavigationLink(destination: DWInventoryListView()) {
                            Label("Inventory", systemImage: "shippingbox")
                        }
                    } header: {
                        Text("Home")
                    }
                }
                .scrollContentBackground(.hidden)
                .background(Color.clear)
                .navigationTitle("Dog Watch")
                .toolbar {
                    Button("Sign Out") {
                        do {
                            try session.signOut()
                        } catch {
                            print("Sign out error: \(error)")
                        }
                    }
                }
            }
        }
    }
}
