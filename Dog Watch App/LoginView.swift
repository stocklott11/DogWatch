import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var session: SessionManager

    @State private var email = ""
    @State private var password = ""

    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var isCreatingAccount = false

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

                VStack(spacing: 16) {
                    Text("Dog Watch")
                        .font(.largeTitle)
                        .bold()

                    VStack(spacing: 12) {
                        TextField("Email", text: $email)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .keyboardType(.emailAddress)
                            .textContentType(.username)
                            .padding()
                            .background(.ultraThinMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 12))

                        SecureField("Password", text: $password)
                            .textContentType(.password)
                            .padding()
                            .background(.ultraThinMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    if let errorMessage {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                            .font(.footnote)
                            .multilineTextAlignment(.center)
                    }

                    Button {
                        Task { await submit() }
                    } label: {
                        if isLoading {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                        } else {
                            Text(isCreatingAccount ? "Create Account" : "Sign In")
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .disabled(isLoading)
                    .buttonStyle(.borderedProminent)

                    Button(isCreatingAccount ? "Already have an account? Sign In" : "Need an account? Create one") {
                        errorMessage = nil
                        isCreatingAccount.toggle()
                    }
                    .font(.footnote)

                    Spacer()
                }
                .padding()
            }
        }
    }

    private func submit() async {
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }

        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedPassword = password.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedEmail.isEmpty, !trimmedPassword.isEmpty else {
            errorMessage = "Enter an email and password."
            return
        }

        do {
            if isCreatingAccount {
                try await AuthService.signUp(email: trimmedEmail, password: trimmedPassword)
            } else {
                try await AuthService.signIn(email: trimmedEmail, password: trimmedPassword)
            }
        } catch {
            errorMessage = friendlyAuthError(error)
        }
    }

    private func friendlyAuthError(_ error: Error) -> String {
        let message = error.localizedDescription.lowercased()

        if message.contains("password") && message.contains("invalid") { return "Incorrect password." }
        if message.contains("no user record") || message.contains("not found") { return "No account found for that email." }
        if message.contains("badly formatted") { return "That email address looks invalid." }
        if message.contains("least 6 characters") { return "Password must be at least 6 characters." }

        return "Login failed. \(error.localizedDescription)"
    }
}
