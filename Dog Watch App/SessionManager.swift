import Foundation
import Combine
import FirebaseAuth

@MainActor
final class SessionManager: ObservableObject {
    @Published var user: User? = nil

    private var handle: AuthStateDidChangeListenerHandle?

    init() {
        listen()
    }

    func listen() {
        handle = Auth.auth().addStateDidChangeListener { _, user in
            self.user = user
        }
    }

    func signOut() throws {
        try Auth.auth().signOut()
    }

    deinit {
        if let handle {
            Auth.auth().removeStateDidChangeListener(handle)
        }
    }
}

