import SwiftUI
import Supabase

struct ForgotPasswordView: View {
    @State private var email = ""
    @State private var otp = Array(repeating: "", count: 6)
    @FocusState private var focusedField: Int?
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var navigateToMain = false
    @State private var isOTPSent = false
    @State private var isLoading = false

    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Image("petlogo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 150, height: 150)
                    .padding(.top, 40)

                Text("Forgot Password")
                    .font(.title2)
                    .fontWeight(.bold)
                    .padding(.bottom, 20)

                VStack(alignment: .leading) {
                    Text("E-mail")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                    TextField("Enter your email", text: $email)
                        .padding()
                        .background(RoundedRectangle(cornerRadius: 10).strokeBorder(Color.gray, lineWidth: 1))
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                        .disabled(isOTPSent)
                }
                .padding(.horizontal, 30)

                if isOTPSent {
                    VStack(alignment: .leading) {
                        Text("Enter the OTP sent")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)

                        HStack(spacing: 10) {
                            ForEach(0..<6, id: \.self) { index in
                                TextField("", text: $otp[index])
                                    .frame(width: 40, height: 40)
                                    .background(RoundedRectangle(cornerRadius: 5).stroke(Color.gray))
                                    .multilineTextAlignment(.center)
                                    .keyboardType(.numberPad)
                                    .focused($focusedField, equals: index)
                                    .onChange(of: otp[index]) { newValue in
                                        handleOTPChange(index: index, value: newValue)
                                    }
                            }
                        }
                    }
                    .padding(.horizontal, 30)
                }

                HStack {
                    Spacer()
                    Button(isOTPSent ? "Resend OTP" : "Send OTP") {
                        sendOTP(email: email)
                    }
                    .font(.system(size: 14))
                    .foregroundColor(.blue)
                    .disabled(email.isEmpty || !isValidEmail(email))
                }
                .padding(.horizontal, 30)

                if isOTPSent {
                    Button("Verify OTP") {
                        verifyOTP(email: email, otp: getOTP())
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                    .padding(.horizontal, 30)
                    .disabled(getOTP().count != 6)
                }

                if showError {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .font(.system(size: 14))
                        .padding(.top, 5)
                }

                if isLoading {
                    ProgressView()
                        .padding(.top, 10)
                }

                Spacer()
            }
            .padding()
            .fullScreenCover(isPresented: $navigateToMain) {
                MainView()
                    .navigationBarBackButtonHidden(true)
            }
        }
    }

    // Handle OTP Input
    func handleOTPChange(index: Int, value: String) {
        let filteredValue = value.filter { $0.isNumber }
        
        if !filteredValue.isEmpty {
            otp[index] = String(filteredValue.prefix(1))
            
            if index < 5 {
                DispatchQueue.main.async {
                    focusedField = index + 1
                }
            }
        } else {
            otp[index] = ""

            if index > 0 {
                DispatchQueue.main.async {
                    focusedField = index - 1
                }
            }
        }
    }

    // Send OTP only if email exists in Supabase
    func sendOTP(email: String) {
        guard isValidEmail(email) else {
            showError = true
            errorMessage = "Please enter a valid email address."
            return
        }

        isLoading = true
        showError = false

        Task {
            do {
                // Ensure clean state
                try await supabase.auth.signOut()
                
                // Attempt to send OTP
                try await supabase.auth.signInWithOTP(email: email)

                DispatchQueue.main.async {
                    isOTPSent = true
                    isLoading = false
                    showError = false
                }
            } catch let error as AuthError {
                DispatchQueue.main.async {
                    isLoading = false
                    showError = true

                    // You can check for specific auth error codes if needed
                    if error.message.contains("User not found") || error.message.contains("Invalid login credentials") {
                        errorMessage = "This email is not registered. Please sign up first."
                    } else {
                        errorMessage = error.message
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    isLoading = false
                    showError = true
                    errorMessage = "Something went wrong. Please try again."
                }
            }
        }
    }


    // Verify OTP before navigating
    func verifyOTP(email: String, otp: String) {
        guard !otp.isEmpty else {
            showError = true
            errorMessage = "Please enter the OTP."
            return
        }

        isLoading = true
        showError = false

        Task {
            do {
                // Verify the OTP with Supabase
                try await supabase.auth.verifyOTP(
                    email: email,
                    token: otp,
                    type: .email
                )
                
                DispatchQueue.main.async {
                    isLoading = false
                    navigateToMain = true
                }
            } catch {
                DispatchQueue.main.async {
                    isLoading = false
                    showError = true
                    errorMessage = "Invalid OTP. Please try again."
                }
            }
        }
    }

    func getOTP() -> String {
        return otp.joined()
    }

    func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}$"
        return NSPredicate(format: "SELF MATCHES %@", emailRegex).evaluate(with: email)
    }
}

struct ForgotPasswordView_Previews: PreviewProvider {
    static var previews: some View {
        ForgotPasswordView()
    }
}
