import SwiftUI

struct RootView: View {
    @StateObject private var session = SessionManager()

    var body: some View {
        Group {
            if session.user == nil {
                LoginView()
                    .environmentObject(session)
            } else {
                HomeView()
                    .environmentObject(session)
            }
        }
    }
}
