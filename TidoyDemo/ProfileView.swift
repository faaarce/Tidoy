import SwiftUI

// MARK: - Data Models
struct User {
    let name: String
    let email: String
    let profileImage: String
    let tierLevel: TierLevel
    let points: Int
}

enum TierLevel {
    case bronze
    case silver
    case gold
    case platinum
    
    var name: String {
        switch self {
        case .bronze: return "Tier Bronze"
        case .silver: return "Tier Silver"
        case .gold: return "Tier Gold"
        case .platinum: return "Tier Platinum"
        }
    }
    
    var color: Color {
        switch self {
        case .bronze: return Color.brown
        case .silver: return Color.gray
        case .gold: return Color.yellow
        case .platinum: return Color.purple
        }
    }
}

// MARK: - View Model
class ProfileViewModel: ObservableObject {
    @Published var user: User
    @Published var isDarkModeOn = true
    @Published var selectedLanguage = "English"
    @Published var showingLogoutAlert = false
    
    init() {
        // Initialize with sample user data
        self.user = User(
            name: "John Doe",
            email: "johndoe@gmail.com",
            profileImage: "person.circle.fill",
            tierLevel: .gold,
            points: 500
        )
    }
}

// MARK: - Main Profile View
struct ProfileView: View {
    @StateObject private var viewModel = ProfileViewModel()
    @State private var selectedTab = 3 // Profile tab is selected
    
    var body: some View {
        ZStack {
            // Dark background
            Color(UIColor.systemBackground)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Scrollable content
                ScrollView {
                    VStack(spacing: 0) {
                        // Header with background image
                        ProfileHeader(user: viewModel.user)
                        
                        // Settings sections
                        VStack(spacing: 30) {
                            // General Section
                            SettingsSection(title: "General") {
                                // Language Setting
                                SettingsRow(
                                    icon: "globe",
                                    title: "Language",
                                    value: viewModel.selectedLanguage,
                                    hasChevron: true
                                ) {
                                    // Handle language selection
                                }
                                
                                // Dark Mode Toggle
                                SettingsToggleRow(
                                    icon: "moon.fill",
                                    title: "Dark Mode",
                                    isOn: $viewModel.isDarkModeOn
                                )
                            }
                            
                            // Preferences Section
                            SettingsSection(title: "Preferences") {
                                // Legal & Policies
                                SettingsRow(
                                    icon: "shield",
                                    title: "Legal & Policies",
                                    hasChevron: true
                                ) {
                                    // Navigate to legal page
                                }
                                
                                // Help & Support
                                SettingsRow(
                                    icon: "questionmark.circle",
                                    title: "Help & Support",
                                    hasChevron: true
                                ) {
                                    // Navigate to help page
                                }
                            }
                            
                            // Logout Button
                            LogoutButton(showingAlert: $viewModel.showingLogoutAlert)
                        }
                        .padding(.horizontal)
                        .padding(.top, 20) // Small positive padding instead of negative
                        .padding(.bottom, 100) // Space for tab bar
                    }
                }
                .ignoresSafeArea(edges: .top)
            }
            
            // Tab Bar
            VStack {
                Spacer()
                ProfileTabBar(selectedTab: $selectedTab)
            }
        }
        .preferredColorScheme(.dark) // Force dark mode
        .alert("Logout", isPresented: $viewModel.showingLogoutAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Logout", role: .destructive) {
                // Handle logout
            }
        } message: {
            Text("Are you sure you want to logout?")
        }
    }
}

// MARK: - Profile Header
struct ProfileHeader: View {
    let user: User
    
    var body: some View {
        VStack(spacing: 0) {
            // Background Image Container
            ZStack(alignment: .bottom) {
                // Nature/Mountain background
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.gray.opacity(0.4),
                        Color.gray.opacity(0.6),
                        Color.black.opacity(0.8)
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .overlay(
                    // Simulate mountain/nature scene
                    Image(systemName: "mountain.2.fill")
                        .font(.system(size: 100))
                        .foregroundColor(.white.opacity(0.2))
                        .offset(y: -20)
                )
                .frame(height: 300)
                
                // Profile Card
                VStack(spacing: 16) {
                    HStack {
                        // Profile Picture
                        Image(systemName: user.profileImage)
                            .font(.system(size: 60))
                            .foregroundColor(.white)
                            .background(
                                Circle()
                                    .fill(Color.gray.opacity(0.3))
                                    .frame(width: 80, height: 80)
                            )
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(user.name)
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.white)
                            
                            Text(user.email)
                                .font(.system(size: 16))
                                .foregroundColor(.gray)
                        }
                        
                        Spacer()
                        
                        // Edit Button
                        Button(action: {}) {
                            Image(systemName: "pencil")
                                .font(.system(size: 20))
                                .foregroundColor(.white)
                                .padding(12)
                                .background(Color.gray.opacity(0.3))
                                .clipShape(Circle())
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 24)
                    
                    // Tier Status
                    HStack {
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark.seal.fill")
                                .font(.system(size: 20))
                                .foregroundColor(user.tierLevel.color)
                            
                            Text(user.tierLevel.name)
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.white)
                        }
                        
                        Spacer()
                        
                        Text("\(user.points) Points")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(user.tierLevel.color)
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(12)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 24)
                }
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color(UIColor.secondarySystemBackground))
                )
                .padding(.horizontal)
                .offset(y: 50)
            }
            
            // This invisible spacer accounts for the offset card
            Color.clear
                .frame(height: 50) // Same as the offset amount
        }
    }
}

// MARK: - Settings Section
struct SettingsSection<Content: View>: View {
    let title: String
    let content: Content
    
    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.white)
            
            VStack(spacing: 0) {
                content
            }
        }
    }
}

// MARK: - Settings Row
struct SettingsRow: View {
    let icon: String
    let title: String
    var value: String? = nil
    var hasChevron: Bool = false
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                // Icon
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(.white)
                    .frame(width: 24)
                
                // Title
                Text(title)
                    .font(.system(size: 16))
                    .foregroundColor(.white)
                
                Spacer()
                
                // Value (if any)
                if let value = value {
                    Text(value)
                        .font(.system(size: 16))
                        .foregroundColor(.gray)
                }
                
                // Chevron
                if hasChevron {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                }
            }
            .padding(.vertical, 16)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Settings Toggle Row
struct SettingsToggleRow: View {
    let icon: String
    let title: String
    @Binding var isOn: Bool
    
    var body: some View {
        HStack(spacing: 16) {
            // Icon
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(.white)
                .frame(width: 24)
            
            // Title
            Text(title)
                .font(.system(size: 16))
                .foregroundColor(.white)
            
            Spacer()
            
            // Toggle
            Toggle("", isOn: $isOn)
                .toggleStyle(SwitchToggleStyle(tint: .green))
                .labelsHidden()
        }
        .padding(.vertical, 16)
    }
}

// MARK: - Logout Button
struct LogoutButton: View {
    @Binding var showingAlert: Bool
    
    var body: some View {
        Button(action: { showingAlert = true }) {
            HStack(spacing: 16) {
                Image(systemName: "arrow.right.square")
                    .font(.system(size: 20))
                    .foregroundColor(.white)
                    .frame(width: 24)
                
                Text("Logout")
                    .font(.system(size: 16))
                    .foregroundColor(.white)
                
                Spacer()
            }
            .padding(.vertical, 16)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Tab Bar
struct ProfileTabBar: View {
    @Binding var selectedTab: Int
    
    var body: some View {
        HStack(spacing: 0) {
            TabBarButton(icon: "compass", title: "Discovery", isSelected: selectedTab == 0)
                .onTapGesture { selectedTab = 0 }
            
            TabBarButton(icon: "heart", title: "Wishlist", isSelected: selectedTab == 1)
                .onTapGesture { selectedTab = 1 }
            
            TabBarButton(icon: "calendar", title: "Stay", isSelected: selectedTab == 2)
                .onTapGesture { selectedTab = 2 }
            
            // Profile tab with special styling
            VStack(spacing: 4) {
                ZStack {
                    Circle()
                        .fill(Color.orange)
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: "person.fill")
                        .font(.system(size: 22))
                        .foregroundColor(.white)
                }
                
                Text("Profile")
                    .font(.system(size: 10))
                    .foregroundColor(.orange)
            }
            .frame(maxWidth: .infinity)
        }
        .padding(.vertical, 8)
        .padding(.bottom, 20) // Account for home indicator
        .background(
            Color(UIColor.systemBackground)
                .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: -5)
        )
    }
}

// MARK: - Tab Bar Button
struct TabBarButton: View {
    let icon: String
    let title: String
    let isSelected: Bool
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: isSelected ? "\(icon).fill" : icon)
                .font(.system(size: 22))
                .foregroundColor(isSelected ? .orange : .gray)
            
            Text(title)
                .font(.system(size: 10))
                .foregroundColor(isSelected ? .orange : .gray)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Preview
struct ProfileView_Previews: PreviewProvider {
    static var previews: some View {
        ProfileView()
    }
}

// MARK: - App Entry Point
struct ProfileApp: App {
    var body: some Scene {
        WindowGroup {
            ProfileView()
        }
    }
}
