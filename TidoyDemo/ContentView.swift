//
//  ContentView.swift
//  TidoyDemo
//
//  Created by yoga arie on 08/06/25.
//

import SwiftUI

// MARK: - Data Model
// This struct represents each onboarding page
struct OnboardingPage {
    let imageName: String
    let title: String
    let description: String
    let imageType: ImageType
    
    enum ImageType {
        case system  // For SF Symbols
        case asset   // For images in Assets catalog
    }
}

// MARK: - Main Onboarding View
struct OnboardingView: View {
    // Track which page we're on
    @State private var currentPage = 0
    
    // This binding lets parent views know when onboarding is complete
    @Binding var isOnboardingComplete: Bool
    
    // Define your onboarding pages here
    let pages: [OnboardingPage] = [
        OnboardingPage(
            imageName: "house.fill",
            title: "Gateway to Your Adventure",
            description: "Enjoy various housing options, from budget to luxury, in Tidoy.",
            imageType: .system
        ),
        OnboardingPage(
            imageName: "map.fill",
            title: "Explore New Places",
            description: "Discover hidden gems and popular destinations with our interactive guides.",
            imageType: .system
        ),
        OnboardingPage(
            imageName: "person.3.fill",
            title: "Connect with Locals",
            description: "Meet friendly locals and fellow travelers to enhance your journey.",
            imageType: .system
        )
    ]
    
    var body: some View {
        VStack(spacing: 0) {
            // Tab view for swiping between pages
            TabView(selection: $currentPage) {
                ForEach(0..<pages.count, id: \.self) { index in
                    OnboardingPageView(page: pages[index])
                        .tag(index)
                }
            }
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
            .animation(.easeInOut, value: currentPage)
            
            // Custom page indicators and buttons
            VStack(spacing: 30) {
                // Page indicators (dots)
                HStack(spacing: 8) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        Circle()
                            .fill(currentPage == index ? Color.orange : Color.gray.opacity(0.3))
                            .frame(width: 8, height: 8)
                            .scaleEffect(currentPage == index ? 1.2 : 1.0)
                            .animation(.spring(response: 0.5), value: currentPage)
                    }
                }
                .padding(.top, 20)
                
                // Navigation buttons
                HStack(spacing: 20) {
                    // Skip button
                    Button(action: {
                        withAnimation {
                            isOnboardingComplete = true
                        }
                    }) {
                        Text("Skip")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.gray)
                            .frame(width: 100, height: 50)
                            .background(
                                RoundedRectangle(cornerRadius: 25)
                                    .stroke(Color.gray.opacity(0.5), lineWidth: 1)
                            )
                    }
                    
                    // Next/Get Started button
                    Button(action: {
                        withAnimation {
                            if currentPage < pages.count - 1 {
                                currentPage += 1
                            } else {
                                isOnboardingComplete = true
                            }
                        }
                    }) {
                        HStack {
                            Text(currentPage == pages.count - 1 ? "Get Started" : "Next")
                                .font(.system(size: 16, weight: .semibold))
                            
                            if currentPage < pages.count - 1 {
                                Image(systemName: "arrow.right")
                                    .font(.system(size: 14, weight: .semibold))
                            }
                        }
                        .foregroundColor(.white)
                        .frame(width: 200, height: 50)
                        .background(Color.orange)
                        .cornerRadius(25)
                    }
                }
                .padding(.bottom, 50)
            }
            .padding(.horizontal, 40)
        }
        .background(Color.black.edgesIgnoringSafeArea(.all))
    }
}

// MARK: - Individual Page View
struct OnboardingPageView: View {
    let page: OnboardingPage
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            // Image section with custom styling
            ZStack {
                // Background circle effect
                Circle()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color.orange.opacity(0.2),
                                Color.orange.opacity(0.05)
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 300, height: 300)
                    .blur(radius: 10)
                
                // Main image
                if page.imageType == .system {
                    Image(systemName: page.imageName)
                        .font(.system(size: 120))
                        .foregroundColor(.orange)
                } else {
                    // For custom images from Assets
                    Image(page.imageName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 250, height: 250)
                        .cornerRadius(20)
                }
            }
            .frame(height: 350)
            
            // Text content
            VStack(spacing: 20) {
                Text(page.title)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                
                Text(page.description)
                    .font(.system(size: 16))
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .lineSpacing(5)
                    .padding(.horizontal, 30)
            }
            
            Spacer()
            Spacer()
        }
        .padding(.horizontal, 20)
    }
}

// MARK: - Custom Image Onboarding (Like Your Screenshot)
struct CustomImageOnboardingView: View {
    @State private var currentPage = 0
    @Binding var isOnboardingComplete: Bool
    
    // Define your pages data
    let pages = [
        ("door.left.hand.open", "Gateway to Your Adventure", "Enjoy various housing options, from budget to luxury, in Tidoy."),
        ("map.fill", "Explore New Places", "Discover hidden gems and popular destinations with our interactive guides."),
        ("person.3.fill", "Connect with Locals", "Meet friendly locals and fellow travelers to enhance your journey.")
    ]
    
    var body: some View {
        ZStack {
            Color.black.edgesIgnoringSafeArea(.all)
            
            VStack(spacing: 0) {
                // TabView for swipeable content
                TabView(selection: $currentPage) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        CustomOnboardingPageView(
                            imageName: pages[index].0,
                            title: pages[index].1,
                            description: pages[index].2
                        )
                        .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .animation(.easeInOut, value: currentPage)
                
                // Bottom section with indicators and buttons
                VStack(spacing: 30) {
                    // Page indicators
                    HStack(spacing: 8) {
                        ForEach(0..<pages.count, id: \.self) { index in
                            Capsule()
                                .fill(currentPage == index ? Color.orange : Color.gray.opacity(0.3))
                                .frame(width: currentPage == index ? 20 : 8, height: 8)
                                .animation(.spring(), value: currentPage)
                        }
                    }
                    
                    // Navigation buttons
                    HStack(spacing: 20) {
                        Button(action: {
                            withAnimation {
                                isOnboardingComplete = true
                            }
                        }) {
                            Text("Skip")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(.gray)
                                .frame(width: 120, height: 55)
                                .background(
                                    RoundedRectangle(cornerRadius: 28)
                                        .stroke(Color.gray.opacity(0.5), lineWidth: 1.5)
                                )
                        }
                        
                        Button(action: {
                            withAnimation(.spring()) {
                                if currentPage < pages.count - 1 {
                                    currentPage += 1
                                } else {
                                    isOnboardingComplete = true
                                }
                            }
                        }) {
                            HStack(spacing: 10) {
                                Text(currentPage == pages.count - 1 ? "Get Started" : "Next")
                                    .font(.system(size: 18, weight: .semibold))
                                if currentPage < pages.count - 1 {
                                    Image(systemName: "arrow.right")
                                        .font(.system(size: 16, weight: .semibold))
                                }
                            }
                            .foregroundColor(.black)
                            .frame(width: 200, height: 55)
                            .background(Color.orange)
                            .cornerRadius(28)
                        }
                    }
                    .padding(.bottom, 50)
                }
                .padding(.horizontal, 40)
            }
        }
    }
}

// **MARK: - Individual Custom Page View**
struct CustomOnboardingPageView: View {
    let imageName: String
    let title: String
    let description: String
    
    var body: some View {
        VStack(spacing: 40) {
            // Custom image container
            ZStack {
                RoundedRectangle(cornerRadius: 30)
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color.gray.opacity(0.3),
                                Color.gray.opacity(0.1)
                            ]),
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(height: 450)
                    .overlay(
                        VStack(spacing: 20) {
                            Image(systemName: imageName)
                                .font(.system(size: 100))
                                .foregroundColor(.orange)
                            
                            // You can replace this with actual images
                            // Image("your-image-name")
                            //     .resizable()
                            //     .scaledToFit()
                            //     .frame(width: 200, height: 200)
                        }
                    )
            }
            .padding(.horizontal, 30)
            .padding(.top, 50)
            
            // Title and description
            VStack(spacing: 20) {
                Text(title)
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                
                Text(description)
                    .font(.system(size: 18))
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .lineSpacing(5)
            }
            .padding(.horizontal, 40)
            
            Spacer()
        }
    }
}

// MARK: - App Entry Point
struct ContentView: View {
    // UserDefaults to remember user state
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @AppStorage("isUserLoggedIn") private var isUserLoggedIn = false
    
    var body: some View {
        if !hasCompletedOnboarding {
            // Show onboarding first
            CustomImageOnboardingView(isOnboardingComplete: $hasCompletedOnboarding)
        } else if !isUserLoggedIn {
            // Show authentication flow (login/register) after onboarding
            AuthenticationView(isLoggedIn: $isUserLoggedIn)
        } else {
            // Show main app after user is logged in
            MainAppView()
        }
    }
}


struct AuthenticationView: View {
    @Binding var isLoggedIn: Bool
    @State private var showRegister = false
    
    var body: some View {
        NavigationStack {
            LoginView(
                isLoggedIn: $isLoggedIn,
                showRegister: $showRegister
            )
            .navigationDestination(isPresented: $showRegister) {
                RegisterView(
                    isLoggedIn: $isLoggedIn,
                    showRegister: $showRegister
                )
            }
        }
    }
}

// MARK: - Placeholder Main App
struct MainAppView: View {
    @AppStorage("isUserLoggedIn") private var isUserLoggedIn = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                Text("🎉")
                    .font(.system(size: 80))
                
                Text("Welcome to Tidoy!")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.primary)
                
                Text("You've successfully completed onboarding and logged in!")
                    .font(.system(size: 16))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                
                // Demo logout button
                Button(action: {
                    withAnimation {
                        isUserLoggedIn = false
                    }
                }) {
                    Text("Logout (Demo)")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white)
                        .padding(.horizontal, 30)
                        .padding(.vertical, 12)
                        .background(Color.red)
                        .cornerRadius(20)
                }
                .padding(.top, 20)
            }
            .navigationTitle("Home")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}


// MARK: - Preview
struct OnboardingView_Previews: PreviewProvider {
    static var previews: some View {
      CustomImageOnboardingView(isOnboardingComplete: .constant(false))
            .preferredColorScheme(.dark)
    }
}

