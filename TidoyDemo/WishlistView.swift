import SwiftUI

// MARK: - Data Models
struct Wishlist: Identifiable {
    let id = UUID()
    var name: String
    var savedCount: Int
    var properties: [WishlistProperty]
    var coverImages: [String]
}

struct WishlistProperty: Identifiable {
    let id = UUID()
    let name: String
    let location: String
    let image: String
}

// MARK: - View Model
class WishlistViewModel: ObservableObject {
    @Published var wishlists: [Wishlist] = []
    @Published var showingCreateWishlist = false
    @Published var selectedTab = 1 // Wishlist tab
    
    init() {
        loadSampleData()
    }
    
    private func loadSampleData() {
        wishlists = [
            Wishlist(
                name: "Wishlist 2024",
                savedCount: 2,
                properties: [
                    WishlistProperty(name: "Villa Resort", location: "Bandung", image: "villa1"),
                    WishlistProperty(name: "Modern House", location: "Bandung", image: "house1")
                ],
                coverImages: ["villa1", "house1", "empty", "empty"]
            ),
            Wishlist(
                name: "Asia Favorite",
                savedCount: 3,
                properties: [
                    WishlistProperty(name: "Villa Resort", location: "Bandung", image: "villa1"),
                    WishlistProperty(name: "Modern House", location: "Bandung", image: "house1"),
                    WishlistProperty(name: "Luxury Villa", location: "Bali", image: "villa2")
                ],
                coverImages: ["villa1", "house1", "villa2", "empty"]
            ),
            Wishlist(
                name: "For Next Month",
                savedCount: 4,
                properties: [
                    WishlistProperty(name: "Villa Resort", location: "Bandung", image: "villa1"),
                    WishlistProperty(name: "Modern House", location: "Bandung", image: "house1"),
                    WishlistProperty(name: "Luxury Villa", location: "Bali", image: "villa2"),
                    WishlistProperty(name: "Beach House", location: "Bali", image: "house2")
                ],
                coverImages: ["villa1", "house1", "villa2", "house2"]
            )
        ]
    }
    
    func createWishlist(name: String) {
        let newWishlist = Wishlist(
            name: name,
            savedCount: 0,
            properties: [],
            coverImages: ["empty", "empty", "empty", "empty"]
        )
        wishlists.append(newWishlist)
    }
    
    func deleteWishlist(_ wishlist: Wishlist) {
        wishlists.removeAll { $0.id == wishlist.id }
    }
}

// MARK: - Main Wishlist View
struct WishlistView: View {
    @StateObject private var viewModel = WishlistViewModel()
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                Color(UIColor.systemBackground)
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Status Bar
//                    StatusBar()
                    
                    // Content
                    ScrollView {
                        VStack(spacing: 24) {
                            // Header
                            WishlistHeader()
                            
                            // Wishlists Grid
                            WishlistGrid(
                                wishlists: viewModel.wishlists,
                                onAddNew: { viewModel.showingCreateWishlist = true }
                            )
                        }
                        .padding(.bottom, 100) // Space for tab bar
                    }
                }
                
                // Tab Bar
                VStack {
                    Spacer()
                    WishlistTabBar(selectedTab: $viewModel.selectedTab)
                }
            }
            .navigationBarHidden(true)
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $viewModel.showingCreateWishlist) {
            CreateWishlistView(
                onCreate: { name in
                    viewModel.createWishlist(name: name)
                    viewModel.showingCreateWishlist = false
                },
                onDismiss: {
                    viewModel.showingCreateWishlist = false
                }
            )
            .presentationBackground(.clear)
            .interactiveDismissDisabled()
        }
    }
}

// MARK: - Status Bar
struct StatusBars: View {
    var body: some View {
        HStack {
            Text("9:41")
                .font(.system(size: 15, weight: .semibold))
            
            Spacer()
            
            HStack(spacing: 5) {
                Image(systemName: "wifi")
                Image(systemName: "battery.100")
            }
            .font(.system(size: 15))
        }
        .foregroundColor(.white)
        .padding(.horizontal)
        .padding(.top, 10)
    }
}

// MARK: - Wishlist Header
struct WishlistHeader: View {
    var body: some View {
        HStack {
            Text("Wishlist")
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(.white)
            
            Spacer()
        }
        .padding(.horizontal)
        .padding(.top, 20)
    }
}

// MARK: - Wishlist Grid
struct WishlistGrid: View {
    let wishlists: [Wishlist]
    let onAddNew: () -> Void
    
    var body: some View {
        LazyVGrid(
            columns: [
                GridItem(.flexible(), spacing: 16),
                GridItem(.flexible(), spacing: 16)
            ],
            spacing: 20
        ) {
            // Existing wishlists
            ForEach(wishlists) { wishlist in
                NavigationLink(destination: WishlistDetailView(wishlist: wishlist)) {
                    WishlistCard(wishlist: wishlist)
                }
                .buttonStyle(PlainButtonStyle())
            }
            
            // Add New button
            Button(action: onAddNew) {
                AddNewCard()
            }
        }
        .padding(.horizontal)
    }
}

// MARK: - Wishlist Card
struct WishlistCard: View {
    let wishlist: Wishlist
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // 2x2 Grid of property images
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white)
                    .frame(height: 180)
                
                VStack(spacing: 2) {
                    HStack(spacing: 2) {
                        PropertyImageThumbnail(imageName: wishlist.coverImages[safe: 0] ?? "empty")
                        PropertyImageThumbnail(imageName: wishlist.coverImages[safe: 1] ?? "empty")
                    }
                    HStack(spacing: 2) {
                        PropertyImageThumbnail(imageName: wishlist.coverImages[safe: 2] ?? "empty")
                        PropertyImageThumbnail(imageName: wishlist.coverImages[safe: 3] ?? "empty")
                    }
                }
                .padding(2)
            }
            .frame(height: 180)
            
            // Wishlist info
            VStack(alignment: .leading, spacing: 4) {
                Text(wishlist.name)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Text("\(wishlist.savedCount) Saved")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
            }
        }
    }
}

// MARK: - Property Image Thumbnail
struct PropertyImageThumbnail: View {
    let imageName: String
    
    var body: some View {
        if imageName == "empty" {
            Rectangle()
                .fill(Color.gray.opacity(0.1))
                .aspectRatio(1, contentMode: .fit)
                .cornerRadius(12)
        } else {
            Rectangle()
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            imageName.contains("villa") ? Color.blue.opacity(0.6) : Color.orange.opacity(0.6),
                            imageName.contains("villa") ? Color.purple.opacity(0.8) : Color.pink.opacity(0.8)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .aspectRatio(1, contentMode: .fit)
                .overlay(
                    Image(systemName: imageName.contains("villa") ? "house.lodge.fill" : "house.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.white.opacity(0.7))
                )
                .cornerRadius(12)
        }
    }
}

// MARK: - Add New Card
struct AddNewCard: View {
    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.gray.opacity(0.2))
                    .frame(height: 180)
                
                Image(systemName: "plus")
                    .font(.system(size: 40))
                    .foregroundColor(.white)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Add New")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Text(" ")
                    .font(.system(size: 14))
            }
        }
    }
}

// MARK: - Tab Bar
struct WishlistTabBar: View {
    @Binding var selectedTab: Int
    
    var body: some View {
        HStack(spacing: 0) {
            // Discovery
            TabBarItem(icon: "compass", title: "Discovery", isSelected: selectedTab == 0)
                .onTapGesture { selectedTab = 0 }
            
            // Wishlist - Selected with special styling
            VStack(spacing: 4) {
                ZStack {
                    RoundedRectangle(cornerRadius: 25)
                        .fill(Color.orange)
                        .frame(width: 120, height: 50)
                    
                    Image(systemName: "heart.fill")
                        .font(.system(size: 22))
                        .foregroundColor(.white)
                }
                
                Text("Wishlist")
                    .font(.system(size: 10))
                    .foregroundColor(.orange)
            }
            .frame(maxWidth: .infinity)
            
            // Stay
            TabBarItem(icon: "calendar", title: "Stay", isSelected: selectedTab == 2)
                .onTapGesture { selectedTab = 2 }
            
            // Profile
            TabBarItem(icon: "person", title: "Profile", isSelected: selectedTab == 3)
                .onTapGesture { selectedTab = 3 }
        }
        .padding(.vertical, 8)
        .padding(.bottom, 20) // Account for home indicator
        .background(
            Color(UIColor.systemBackground)
                .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: -5)
        )
    }
}

// MARK: - Tab Bar Item
struct TabBarItem: View {
    let icon: String
    let title: String
    let isSelected: Bool
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 22))
                .foregroundColor(isSelected ? .orange : .gray)
            
            Text(title)
                .font(.system(size: 10))
                .foregroundColor(isSelected ? .orange : .gray)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Wishlist Detail View (Placeholder)
struct WishlistDetailView: View {
    let wishlist: Wishlist
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            Color(UIColor.systemBackground)
                .ignoresSafeArea()
            
            VStack {
                // Header
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20))
                            .foregroundColor(.white)
                    }
                    
                    Spacer()
                    
                    Text(wishlist.name)
                        .font(.system(size: 17, weight: .regular))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Color.clear.frame(width: 20)
                }
                .padding()
                .padding(.top, 50)
                
                // Content
                ScrollView {
                    VStack(spacing: 16) {
                        ForEach(wishlist.properties) { property in
                            // Property card would go here
                            Text(property.name)
                                .foregroundColor(.white)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.gray.opacity(0.2))
                                .cornerRadius(12)
                        }
                    }
                    .padding()
                }
            }
        }
        .navigationBarHidden(true)
        .preferredColorScheme(.dark)
    }
}

// MARK: - Create Wishlist View
struct CreateWishlistView: View {
    let onCreate: (String) -> Void
    let onDismiss: () -> Void
    
    @State private var wishlistName = ""
    @FocusState private var isTextFieldFocused: Bool
    
    var body: some View {
        ZStack {
            // Full dark overlay
            Color.black.opacity(0.9)
                .ignoresSafeArea()
                .onTapGesture {
                    isTextFieldFocused = false
                    if wishlistName.isEmpty {
                        onDismiss()
                    }
                }
            
            VStack {
                Spacer()
                
                VStack(spacing: 0) {
                    // Header
                    HStack {
                        Text("Create Wishlist")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        Button(action: {
                            isTextFieldFocused = false
                            onDismiss()
                        }) {
                            Image(systemName: "xmark")
                                .font(.system(size: 20))
                                .foregroundColor(.white)
                                .frame(width: 30, height: 30)
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 24)
                    .padding(.bottom, 30)
                    
                    // Content
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Name Wishlist")
                            .font(.system(size: 16))
                            .foregroundColor(.white)
                        
                        TextField("", text: $wishlistName)
                            .placeholder(when: wishlistName.isEmpty) {
                                Text("Ex : Wishlist 2024")
                                    .foregroundColor(.gray.opacity(0.6))
                            }
                            .font(.system(size: 18))
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 16)
                            .background(Color.gray.opacity(0.25))
                            .cornerRadius(12)
                            .focused($isTextFieldFocused)
                        
                        Text("\(wishlistName.count)/30 Character")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                            .padding(.horizontal, 4)
                    }
                    .padding(.horizontal, 24)
                    
                    // Create Button
                    Button(action: {
                        if !wishlistName.isEmpty && wishlistName.count <= 30 {
                            isTextFieldFocused = false
                            onCreate(wishlistName)
                        }
                    }) {
                        Text("Create")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Color.orange)
                            .cornerRadius(12)
                    }
                    .disabled(wishlistName.isEmpty || wishlistName.count > 30)
                    .opacity(wishlistName.isEmpty || wishlistName.count > 30 ? 0.6 : 1.0)
                    .padding(.horizontal, 24)
                    .padding(.top, 30)
                    .padding(.bottom, 40)
                }
                .background(Color(UIColor.systemBackground))
                .cornerRadius(20, corners: [.topLeft, .topRight])
                
                Spacer(minLength: 0)
            }
        }
        .ignoresSafeArea(.keyboard)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                isTextFieldFocused = true
            }
        }
    }
}

extension Collection {
    subscript(safe index: Index) -> Element? {
        return indices.contains(index) ? self[index] : nil
    }
}

// MARK: - Preview
struct WishlistView_Previews: PreviewProvider {
    static var previews: some View {
        WishlistView()
    }
}

// MARK: - App Entry Point
struct WishlistApp: App {
    var body: some Scene {
        WindowGroup {
            WishlistView()
        }
    }
}
