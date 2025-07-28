//
//  RegisterView.swift
//  TidoyDemo
//
//  Created by yoga arie on 09/06/25.
//

import SwiftUI

// MARK: - Country Code Model
struct CountryCode: Identifiable {
    let id = UUID()
    let code: String
    let dialCode: String
    let flag: String
}

// MARK: - View Model
class RegisterViewModel: ObservableObject {
    @Published var username = ""
    @Published var email = ""
    @Published var phoneNumber = ""
    @Published var password = ""
    @Published var confirmPassword = ""
    @Published var selectedCountryCode = CountryCode(code: "ID", dialCode: "+62", flag: "🇮🇩")
    @Published var showPassword = false
    @Published var showConfirmPassword = false
    @Published var showCountryPicker = false
    @Published var isLoading = false
    @Published var showError = false
    @Published var errorMessage = ""
    
    // Available country codes
    let countryCodes = [
        CountryCode(code: "ID", dialCode: "+62", flag: "🇮🇩"),
        CountryCode(code: "US", dialCode: "+1", flag: "🇺🇸"),
        CountryCode(code: "UK", dialCode: "+44", flag: "🇬🇧"),
        CountryCode(code: "SG", dialCode: "+65", flag: "🇸🇬"),
        CountryCode(code: "MY", dialCode: "+60", flag: "🇲🇾"),
        CountryCode(code: "AU", dialCode: "+61", flag: "🇦🇺"),
        CountryCode(code: "JP", dialCode: "+81", flag: "🇯🇵"),
        CountryCode(code: "KR", dialCode: "+82", flag: "🇰🇷"),
        CountryCode(code: "CN", dialCode: "+86", flag: "🇨🇳"),
        CountryCode(code: "IN", dialCode: "+91", flag: "🇮🇳")
    ]
    
    func register() {
        // Validate inputs
        guard !username.isEmpty else {
            showError(message: "Please enter a username")
            return
        }
        
        guard isValidEmail(email) else {
            showError(message: "Please enter a valid email")
            return
        }
        
        guard !phoneNumber.isEmpty else {
            showError(message: "Please enter your phone number")
            return
        }
        
        guard password.count >= 8 else {
            showError(message: "Password must be at least 8 characters")
            return
        }
        
        guard password == confirmPassword else {
            showError(message: "Passwords don't match")
            return
        }
        
        // Perform registration
        isLoading = true
        // In real app, make API call here
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            self.isLoading = false
            // Handle success/failure
        }
    }
    
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPred = NSPredicate(format:"SELF MATCHES %@", emailRegEx)
        return emailPred.evaluate(with: email)
    }
    
    private func showError(message: String) {
        errorMessage = message
        showError = true
    }
}


// MARK: - Updated Register View with Navigation Back to Login
struct RegisterView: View {
    @Binding var isLoggedIn: Bool // Add this binding
    @Binding var showRegister: Bool // Add this binding for navigation
    @StateObject private var viewModel = RegisterViewModel()
    @FocusState private var focusedField: Field?
    @Environment(\.dismiss) var dismiss
    
    enum Field {
        case username, email, phone, password, confirmPassword
    }
    
    var body: some View {
        ZStack {
            // Background
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 24) {
                        // Header with Back Button
                        HStack {
                            Button(action: {
                                withAnimation {
                                    showRegister = false
                                }
                            }) {
                                Image(systemName: "arrow.left")
                                    .font(.system(size: 20))
                                    .foregroundColor(.white)
                            }
                            
                            Spacer()
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 20)
                        
                        // Register Header
                        RegisterHeader()
                            .padding(.top, 20)
                        
                        // Form Fields
                        VStack(spacing: 16) {
                            // Username Field
                            CustomTextField(
                                title: "Username",
                                placeholder: "ex : Johndoe123",
                                text: $viewModel.username,
                                keyboardType: .default
                            )
                            .focused($focusedField, equals: .username)
                            
                            // Email Field
                            CustomTextField(
                                title: "Email",
                                placeholder: "ex : username@gmail.com",
                                text: $viewModel.email,
                                keyboardType: .emailAddress
                            )
                            .focused($focusedField, equals: .email)
                            .autocapitalization(.none)
                            
                            // Phone Number Field
                            PhoneNumberField(
                                title: "Phone Number",
                                placeholder: "ex : 81234567890",
                                phoneNumber: $viewModel.phoneNumber,
                                selectedCountryCode: $viewModel.selectedCountryCode,
                                showCountryPicker: $viewModel.showCountryPicker
                            )
                            .focused($focusedField, equals: .phone)
                            
                            // Password Field
                            PasswordField(
                                title: "Password",
                                text: $viewModel.password,
                                showPassword: $viewModel.showPassword
                            )
                            .focused($focusedField, equals: .password)
                            
                            // Confirm Password Field
                            PasswordField(
                                title: "Confirm Password",
                                text: $viewModel.confirmPassword,
                                showPassword: $viewModel.showConfirmPassword
                            )
                            .focused($focusedField, equals: .confirmPassword)
                        }
                        
                        // Register Button
                        Button(action: {
                            handleRegister()
                        }) {
                            if viewModel.isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Text("Register")
                                    .font(.system(size: 16, weight: .semibold))
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color.orange)
                        .foregroundColor(.white)
                        .cornerRadius(28)
                        .disabled(viewModel.isLoading)
                        .padding(.top, 24)
                        
                        // Login Link - Updated to navigate back to login
                        HStack(spacing: 4) {
                            Text("have a account ?")
                                .font(.system(size: 14))
                                .foregroundColor(.gray)
                            
                            Button(action: {
                                withAnimation {
                                    showRegister = false
                                }
                            }) {
                                Text("Login here")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.orange)
                            }
                        }
                        .padding(.top, 16)
                        
                        // Bottom spacing
                        Color.clear.frame(height: 40)
                    }
                    .padding(.horizontal, 24)
                }
            }
        }
        .preferredColorScheme(.dark)
        .navigationBarHidden(true)
        .onTapGesture {
            focusedField = nil
        }
        .alert("Error", isPresented: $viewModel.showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage)
        }
        .sheet(isPresented: $viewModel.showCountryPicker) {
            CountryPickerViews(
                selectedCountry: $viewModel.selectedCountryCode,
                countries: viewModel.countryCodes
            )
        }
    }
    
    // MARK: - Register Handler
    private func handleRegister() {
        // Add registration logic here
        viewModel.register()
        
        // For demo purposes, complete registration and login
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            withAnimation {
                isLoggedIn = true
            }
        }
    }
}

// MARK: - Updated Register Header
struct RegisterHeader: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Text("Welcome to Tidoy")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                
                Text("👋")
                    .font(.system(size: 28))
            }
            
            Text("Register to access your account and continue your journey")
                .font(.system(size: 16))
                .foregroundColor(.gray)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Custom Text Field
struct CustomTextField: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    var keyboardType: UIKeyboardType = .default
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 14))
                .foregroundColor(.white)
            
            TextField("", text: $text)
                .placeholder(when: text.isEmpty) {
                    Text(placeholder)
                        .foregroundColor(.gray.opacity(0.5))
                }
                .foregroundColor(.white)
                .font(.system(size: 16))
                .keyboardType(keyboardType)
                .padding()
                .background(Color.gray.opacity(0.2))
                .cornerRadius(12)
        }
    }
}

// MARK: - Phone Number Field
struct PhoneNumberField: View {
    let title: String
    let placeholder: String
    @Binding var phoneNumber: String
    @Binding var selectedCountryCode: CountryCode
    @Binding var showCountryPicker: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 14))
                .foregroundColor(.white)
            
            HStack(spacing: 12) {
                // Country Code Picker
                Button(action: { showCountryPicker = true }) {
                    HStack(spacing: 4) {
                        Text(selectedCountryCode.flag)
                            .font(.system(size: 20))
                        
                        Text(selectedCountryCode.dialCode)
                            .font(.system(size: 16))
                            .foregroundColor(.white)
                        
                        Image(systemName: "chevron.down")
                            .font(.system(size: 12))
                            .foregroundColor(.gray)
                    }
                }
                
                // Phone Number Input
                TextField("", text: $phoneNumber)
                    .placeholder(when: phoneNumber.isEmpty) {
                        Text(placeholder)
                            .foregroundColor(.gray.opacity(0.5))
                    }
                    .foregroundColor(.white)
                    .font(.system(size: 16))
                    .keyboardType(.numberPad)
            }
            .padding()
            .background(Color.gray.opacity(0.2))
            .cornerRadius(12)
        }
    }
}

// MARK: - Password Field
struct PasswordField: View {
    let title: String
    @Binding var text: String
    @Binding var showPassword: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 14))
                .foregroundColor(.white)
            
            HStack {
                if showPassword {
                    TextField("", text: $text)
                        .foregroundColor(.white)
                        .font(.system(size: 16))
                } else {
                    SecureField("", text: $text)
                        .foregroundColor(.white)
                        .font(.system(size: 16))
                        .overlay(
                            // Password dots display
                            HStack(spacing: 4) {
                                ForEach(0..<min(text.count, 8), id: \.self) { _ in
                                    Circle()
                                        .fill(Color.gray)
                                        .frame(width: 8, height: 8)
                                }
                                Spacer()
                            }
                            .padding(.horizontal, 2)
                            .allowsHitTesting(false)
                            .opacity(text.isEmpty ? 0 : 1)
                        )
                }
                
                Button(action: { showPassword.toggle() }) {
                    Image(systemName: showPassword ? "eye" : "eye.slash")
                        .font(.system(size: 18))
                        .foregroundColor(.gray)
                }
            }
            .padding()
            .background(Color.gray.opacity(0.2))
            .cornerRadius(12)
        }
    }
}

// MARK: - Country Picker View
struct CountryPickerViews: View {
    @Binding var selectedCountry: CountryCode
    let countries: [CountryCode]
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            List(countries) { country in
                Button(action: {
                    selectedCountry = country
                    dismiss()
                }) {
                    HStack {
                        Text(country.flag)
                            .font(.system(size: 24))
                        
                        Text(country.code)
                            .font(.system(size: 16))
                            .foregroundColor(.primary)
                        
                        Spacer()
                        
                        Text(country.dialCode)
                            .font(.system(size: 16))
                            .foregroundColor(.secondary)
                        
                        if selectedCountry.id == country.id {
                            Image(systemName: "checkmark")
                                .foregroundColor(.blue)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Select Country")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Placeholder Extension
extension View {
    func placeholder<Content: View>(
        when shouldShow: Bool,
        alignment: Alignment = .leading,
        @ViewBuilder placeholder: () -> Content) -> some View {
        
        ZStack(alignment: alignment) {
            placeholder().opacity(shouldShow ? 1 : 0)
            self
        }
    }
}

// MARK: - Preview
struct RegisterView_Previews: PreviewProvider {
    static var previews: some View {
      RegisterView(isLoggedIn: .constant(false), showRegister: .constant(false))
    }
}

// MARK: - App Entry Point
struct RegisterApp: App {
    var body: some Scene {
        WindowGroup {
          RegisterView(isLoggedIn: .constant(false), showRegister: .constant(false))
        }
    }
}
