//
//  LoginView.swift
//  TidoyDemo
//
//  Created by yoga arie on 08/06/25.
//

import SwiftUI

// MARK: - Login Type Enum
enum LoginType: String, CaseIterable {
    case username = "Username"
    case phoneNumber = "Phone Number"
    
    var icon: String {
        switch self {
        case .username: return "person.fill"
        case .phoneNumber: return "phone.fill"
        }
    }
}

// MARK: - Country Model
struct Country: Identifiable {
    let id = UUID()
    let name: String
    let code: String
    let dialCode: String
    let flag: String
}


struct LoginView: View {
    @Binding var isLoggedIn: Bool
    @Binding var showRegister: Bool // Add this binding
    @State private var selectedLoginType: LoginType = .username
    @State private var username: String = ""
    @State private var password: String = ""
    @State private var phoneNumber: String = ""
    @State private var isPasswordVisible: Bool = false
    @State private var showCountryPicker: Bool = false
    @State private var selectedCountry: Country = Country(
        name: "Indonesia",
        code: "ID",
        dialCode: "+62",
        flag: "🇮🇩"
    )
    
    // Sample countries
    let countries = [
        Country(name: "Indonesia", code: "ID", dialCode: "+62", flag: "🇮🇩"),
        Country(name: "Iraq", code: "IQ", dialCode: "+964", flag: "🇮🇶"),
        Country(name: "Ireland", code: "IE", dialCode: "+353", flag: "🇮🇪"),
        Country(name: "United States", code: "US", dialCode: "+1", flag: "🇺🇸"),
        Country(name: "United Kingdom", code: "GB", dialCode: "+44", flag: "🇬🇧"),
        Country(name: "Japan", code: "JP", dialCode: "+81", flag: "🇯🇵"),
        Country(name: "Singapore", code: "SG", dialCode: "+65", flag: "🇸🇬"),
        Country(name: "Malaysia", code: "MY", dialCode: "+60", flag: "🇲🇾"),
    ]
    
    var body: some View {
        ZStack {
            // Dark background
            Color.black.edgesIgnoringSafeArea(.all)
            
            VStack(spacing: 25) {
                // Header Section
                VStack(spacing: 15) {
                    HStack {
                        Text("Welcome to Tidoy")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("👋")
                            .font(.system(size: 32))
                    }
                    
                    Text("Login to access your account and continue your journey")
                        .font(.system(size: 16))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 60)
                .padding(.horizontal, 30)
                
                // Login Type Toggle
                HStack(spacing: 0) {
                    ForEach(LoginType.allCases, id: \.self) { type in
                        Button(action: {
                            withAnimation(.spring()) {
                                selectedLoginType = type
                            }
                        }) {
                            Text(type.rawValue)
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(selectedLoginType == type ? .black : .gray)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 15)
                                .background(
                                    selectedLoginType == type ?
                                    Color.white : Color.gray.opacity(0.2)
                                )
                        }
                    }
                }
                .cornerRadius(25)
                .padding(.horizontal, 30)
                .padding(.top, 20)
                
                // Input Fields
                VStack(spacing: 20) {
                    if selectedLoginType == .username {
                        // Username Input
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Username")
                                .font(.system(size: 16))
                                .foregroundColor(.white)
                            
                            TextField("", text: $username, prompt: Text("ex : Johndoe").foregroundColor(.gray.opacity(0.6)))
                                .font(.system(size: 16))
                                .foregroundColor(.white)
                                .padding()
                                .background(Color.gray.opacity(0.2))
                                .cornerRadius(15)
                                .autocapitalization(.none)
                                .disableAutocorrection(true)
                        }
                        
                        // Password Input
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Password")
                                .font(.system(size: 16))
                                .foregroundColor(.white)
                            
                            HStack {
                                if isPasswordVisible {
                                    TextField("", text: $password)
                                        .font(.system(size: 16))
                                        .foregroundColor(.white)
                                        .autocapitalization(.none)
                                        .disableAutocorrection(true)
                                } else {
                                    SecureField("", text: $password, prompt: Text("••••••••").foregroundColor(.gray.opacity(0.6)))
                                        .font(.system(size: 16))
                                        .foregroundColor(.white)
                                }
                                
                                Button(action: {
                                    isPasswordVisible.toggle()
                                }) {
                                    Image(systemName: isPasswordVisible ? "eye.fill" : "eye.slash.fill")
                                        .foregroundColor(.gray)
                                }
                            }
                            .padding()
                            .background(Color.gray.opacity(0.2))
                            .cornerRadius(15)
                        }
                        
                        // Help Links
                        HStack {
                            Button(action: {
                                // Handle need help
                            }) {
                                Text("Need a help?")
                                    .font(.system(size: 14))
                                    .foregroundColor(.gray)
                            }
                            
                            Spacer()
                            
                            Button(action: {
                                // Handle forgot password
                            }) {
                                Text("Forgot Password")
                                    .font(.system(size: 14))
                                    .foregroundColor(.gray)
                                    .underline()
                            }
                        }
                        .padding(.top, 5)
                        
                    } else {
                        // Phone Number Input
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Phone Number")
                                .font(.system(size: 16))
                                .foregroundColor(.white)
                            
                            HStack(spacing: 0) {
                                // Country Code Button
                                Button(action: {
                                    showCountryPicker = true
                                }) {
                                    HStack(spacing: 8) {
                                        Text(selectedCountry.flag)
                                            .font(.system(size: 24))
                                        Text(selectedCountry.dialCode)
                                            .font(.system(size: 16))
                                            .foregroundColor(.white)
                                        Image(systemName: "chevron.down")
                                            .font(.system(size: 12))
                                            .foregroundColor(.gray)
                                    }
                                    .padding(.horizontal, 15)
                                }
                                
                                Divider()
                                    .frame(height: 30)
                                    .background(Color.gray.opacity(0.3))
                                
                                // Phone Number Field
                                TextField("", text: $phoneNumber, prompt: Text("ex : 812345678910").foregroundColor(.gray.opacity(0.6)))
                                    .font(.system(size: 16))
                                    .foregroundColor(.white)
                                    .keyboardType(.phonePad)
                                    .padding(.horizontal, 15)
                            }
                            .padding(.vertical, 15)
                            .background(Color.gray.opacity(0.2))
                            .cornerRadius(15)
                        }
                        
                        Text("We'll call or text you to confirm your number. Standard message and data rates apply")
                            .font(.system(size: 13))
                            .foregroundColor(.gray.opacity(0.8))
                            .multilineTextAlignment(.leading)
                            .padding(.top, 5)
                        
                        Spacer()
                            .frame(height: 40)
                    }
                }
                .padding(.horizontal, 30)
                .padding(.top, 10)
                
                // Login Button
                Button(action: {
                    handleLogin()
                }) {
                    Text("Login")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(Color.orange)
                        .cornerRadius(25)
                }
                .padding(.horizontal, 30)
                .padding(.top, selectedLoginType == .username ? 0 : 20)
                
                if selectedLoginType == .phoneNumber {
                    HStack {
                        Spacer()
                        Button(action: {
                            // Handle need help
                        }) {
                            Text("Need a help?")
                                .font(.system(size: 14))
                                .foregroundColor(.gray)
                                .underline()
                        }
                    }
                    .padding(.horizontal, 30)
                    .padding(.top, -10)
                }
                
                // OR Divider
                HStack {
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(height: 1)
                    
                    Text("OR")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.gray)
                        .padding(.horizontal, 20)
                        .background(Color.black)
                    
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(height: 1)
                }
                .padding(.horizontal, 30)
                .padding(.vertical, 10)
                
                // Social Login Buttons
                HStack(spacing: 15) {
                    // Google Login
                    Button(action: {
                        handleSocialLogin(provider: "Google")
                    }) {
                        Image(systemName: "globe")
                            .font(.system(size: 24))
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(Color.white)
                            .cornerRadius(15)
                    }
                    
                    // Facebook Login
                    Button(action: {
                        handleSocialLogin(provider: "Facebook")
                    }) {
                        Image(systemName: "f.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(Color.blue)
                            .cornerRadius(15)
                    }
                    
                    // Apple Login
                    Button(action: {
                        handleSocialLogin(provider: "Apple")
                    }) {
                        Image(systemName: "apple.logo")
                            .font(.system(size: 24))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(Color.gray.opacity(0.3))
                            .cornerRadius(15)
                    }
                }
                .padding(.horizontal, 30)
                
                // Register Link - Updated to navigate to register
                HStack {
                    Text("Don't have an account ?")
                        .font(.system(size: 16))
                        .foregroundColor(.gray)
                    
                    Button(action: {
                        withAnimation {
                            showRegister = true
                        }
                    }) {
                        Text("Register here")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.orange)
                    }
                }
                .padding(.top, 20)
                
                Spacer()
            }
        }
        .sheet(isPresented: $showCountryPicker) {
            CountryPickerView(
                countries: countries,
                selectedCountry: $selectedCountry,
                isPresented: $showCountryPicker
            )
        }
    }
    
    // MARK: - Login Handler Functions
    private func handleLogin() {
        if selectedLoginType == .username {
            if !username.isEmpty && !password.isEmpty {
                performLogin()
            } else {
                print("Please fill in all fields")
            }
        } else {
            if !phoneNumber.isEmpty {
                performLogin()
            } else {
                print("Please enter phone number")
            }
        }
    }
    
    private func handleSocialLogin(provider: String) {
        print("Logging in with \(provider)")
        performLogin()
    }
    
    private func performLogin() {
        withAnimation {
            isLoggedIn = true
        }
    }
}

// MARK: - Country Picker View
struct CountryPickerView: View {
    let countries: [Country]
    @Binding var selectedCountry: Country
    @Binding var isPresented: Bool
    @State private var searchText: String = ""
    
    var filteredCountries: [Country] {
        if searchText.isEmpty {
            return countries
        } else {
            return countries.filter { country in
                country.name.lowercased().contains(searchText.lowercased()) ||
                country.dialCode.contains(searchText)
            }
        }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black.edgesIgnoringSafeArea(.all)
                
                VStack(spacing: 0) {
                    // Search Bar
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.gray)
                        
                        TextField("Search", text: $searchText)
                            .foregroundColor(.white)
                            .autocapitalization(.none)
                            .disableAutocorrection(true)
                    }
                    .padding()
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(20)
                    .padding(.horizontal)
                    .padding(.top, 10)
                    
                    // Country List
                    ScrollView {
                        VStack(spacing: 0) {
                            ForEach(filteredCountries) { country in
                                Button(action: {
                                    selectedCountry = country
                                    isPresented = false
                                }) {
                                    HStack {
                                        Text(country.flag)
                                            .font(.system(size: 24))
                                        
                                        Text("\(country.dialCode) \(country.name)")
                                            .font(.system(size: 16))
                                            .foregroundColor(.white)
                                        
                                        Spacer()
                                        
                                        if country.id == selectedCountry.id {
                                            Image(systemName: "checkmark.circle.fill")
                                                .foregroundColor(.blue)
                                        } else {
                                            Circle()
                                                .stroke(Color.gray.opacity(0.3), lineWidth: 2)
                                                .frame(width: 20, height: 20)
                                        }
                                    }
                                    .padding(.horizontal)
                                    .padding(.vertical, 15)
                                }
                                
                                Divider()
                                    .background(Color.gray.opacity(0.2))
                                    .padding(.leading, 60)
                            }
                        }
                        .padding(.top, 20)
                    }
                }
            }
            .navigationTitle("Country")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        isPresented = false
                    }) {
                        Image(systemName: "xmark")
                            .foregroundColor(.white)
                            .font(.system(size: 16, weight: .medium))
                    }
                }
            }
        }
    }
}

// MARK: - Social Login Button Style
struct SocialLoginButtonStyle: ViewModifier {
    let backgroundColor: Color
    
    func body(content: Content) -> some View {
        content
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(backgroundColor)
            .cornerRadius(15)
    }
}

// MARK: - Preview
struct LoginView_Previews: PreviewProvider {
    static var previews: some View {
      LoginView(isLoggedIn: .constant(false), showRegister: .constant(false))
            .preferredColorScheme(.dark)
    }
}
