import SwiftUI
import Supabase

struct ChangePasswordView: View {
    @State private var currentPassword: String = ""
    @State private var newPassword: String = ""
    @State private var confirmPassword: String = ""
    @State private var isPasswordVisible: [Bool] = [false, false, false]
    
    @State private var showAlert = false
    @State private var alertTitle = ""
    @State private var alertMessage = ""
    @State private var shouldDismissAfterAlert = false

    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            VStack(spacing: 16) {
                PasswordField(label: "Current Password", text: $currentPassword, isVisible: $isPasswordVisible[0])
                PasswordField(label: "New Password", text: $newPassword, isVisible: $isPasswordVisible[1])
                PasswordField(label: "Confirm New Password", text: $confirmPassword, isVisible: $isPasswordVisible[2])
                
                Text("Your new password should be at least 8 characters long, contain a mix of uppercase and lowercase letters, numbers, and special symbols.")
                    .font(.footnote)
                    .foregroundColor(.gray)
                    .padding(.horizontal)
                
                Spacer()
            }
            .padding()
            .navigationBarItems(
                trailing: Button("Done") {
                    handleChangePassword()
                }
            )
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Change Password")
                        .font(.headline)
                        .foregroundColor(.primary)
                }
            }
            .alert(isPresented: $showAlert) {
                Alert(
                    title: Text(alertTitle),
                    message: Text(alertMessage),
                    dismissButton: .default(Text("OK")) {
                        if shouldDismissAfterAlert {
                            presentationMode.wrappedValue.dismiss()
                        }
                    }
                )
            }
        }
    }
    
    private func handleChangePassword() {
        guard !newPassword.isEmpty else {
            showAlert(title: "Error", message: "Please enter a new password.")
            return
        }

        guard newPassword == confirmPassword else {
            showAlert(title: "Mismatch", message: "New password and confirmation do not match.")
            return
        }

        Task {
            do {
                let session = try await supabase.auth.session
                let accessToken = session.accessToken
                try await changePasswordRequest(token: accessToken, newPassword: newPassword)
                showAlert(title: "Success", message: "Your password has been changed successfully.")
                shouldDismissAfterAlert = true
            } catch {
                showAlert(title: "Error", message: "Failed to change password: \(error.localizedDescription)")
                shouldDismissAfterAlert = false
            }
        }
    }
    
    private func showAlert(title: String, message: String) {
        self.alertTitle = title
        self.alertMessage = message
        self.showAlert = true
    }

    private func changePasswordRequest(token: String, newPassword: String) async throws {
        guard let url = URL(string: "https://elpjjlepzicgafslgzrz.supabase.co/auth/v1/user") else {
            throw URLError(.badURL)
        }

        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVscGpqbGVwemljZ2Fmc2xnenJ6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDM2NTMyNTAsImV4cCI6MjA1OTIyOTI1MH0.mdx2xc_bDlrf1SFYiOTi3jiBsXX_1t4n2A1hMjXXeNo", forHTTPHeaderField: "apikey")

        let body: [String: Any] = ["password": newPassword]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
            let errorResponse = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw NSError(domain: "ChangePassword", code: 1, userInfo: [NSLocalizedDescriptionKey: errorResponse])
        }
    }
}

struct PasswordField: View {
    let label: String
    @Binding var text: String
    @Binding var isVisible: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label)
                .font(.headline)
                .foregroundColor(.gray)
            
            HStack {
                if isVisible {
                    TextField("", text: $text)
                } else {
                    SecureField("", text: $text)
                }
                
                Button(action: { isVisible.toggle() }) {
                    Image(systemName: isVisible ? "eye" : "eye.slash")
                        .foregroundColor(.gray)
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(8)
        }
    }
}

