import SwiftUI

struct LoginView: View {
    @State private var username: String = ""
    @State private var password: String = ""
    @State private var errorMessage: String = ""
    @State private var isLoading = false
    @FocusState private var focusedField: Field?

    @EnvironmentObject var authManager: AuthManager
    private let apiService = ApiService()

    enum Field {
        case username, password
    }

    var body: some View {
        VStack(spacing: 15) {
            Text("Login")
                .font(.largeTitle)
                .fontWeight(.bold)
                .padding(.bottom, 60)

            TextField("Username", text: $username)
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(focusedField == .username ? Color.blue : Color.gray.opacity(0.4), lineWidth: 1.5)
                )
                .focused($focusedField, equals: .username)

            SecureField("Passwort", text: $password)
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(focusedField == .password ? Color.blue : Color.gray.opacity(0.4), lineWidth: 1.5)
                )
                .focused($focusedField, equals: .password)

            if !errorMessage.isEmpty {
                Text(errorMessage)
                    .foregroundColor(.red)
                    .font(.footnote)
            }

            Button(action: {
                Task {
                    await login()
                }
            }) {
                if isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                        .padding()
                } else {
                    Text("Submit")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding()
                }
            }
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(12)
            .disabled(isLoading)

            Text(authManager.isLoggedIn ? "true" : "false")
        }
        .padding(.horizontal, 20)
    }

    func login() async {
        errorMessage = ""
        isLoading = true

        do {
            let response = try await apiService.login(username: username, password: password)

            if response.success {
                authManager.token       = response.token
                authManager.isLoggedIn = true
                authManager.username = response.username
                authManager.displayName = response.displayName ?? response.username
                authManager.mail        = response.mail ?? ""
            } else {
                errorMessage = "Login fehlgeschlagen"
            }
        } catch {
            errorMessage = error.localizedDescription
            print("LOGIN FEHLER: \(error)")
        }

        isLoading = false
    }
}

#Preview {
    LoginView()
        .environmentObject(AuthManager())
}
