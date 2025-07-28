import SwiftUI
import MapKit

// MARK: - Data Models
struct Property: Identifiable {
    let id = UUID()
    let name: String
    let location: String
    let rating: Double
    let reviews: Int
    let distance: String
    let price: Int
    let priceUnit: String
    let image: String
    let bedrooms: Int
    let bathrooms: Int
    let size: String
    var isFavorite: Bool = false
    let propertyType: PropertyType
}

enum PropertyType: String, CaseIterable {
    case all = "All"
    case house = "House"
    case villa = "Villa"
    case apartment = "Apartment"
    case hotels = "Hotels"
    
    var icon: String {
        switch self {
        case .all: return "square.grid.2x2.fill"
        case .house: return "house.fill"
        case .villa: return "building.fill"
        case .apartment: return "building.2.fill"
        case .hotels: return "bed.double.fill"
        }
    }
}

struct Destination: Identifiable {
    let id = UUID()
    let name: String
    let description: String
    let image: String
}

// MARK: - View Model
class HomeViewModel: ObservableObject {
    @Published var searchText = ""
    @Published var selectedPropertyType: PropertyType = .all
    @Published var nearbyProperties: [Property] = []
    @Published var allProperties: [Property] = []
    @Published var destinations: [Destination] = []
    @Published var selectedTab = 0
    @Published var showingAddToWishlist = false
    @Published var selectedPropertyForWishlist: Property?
    @Published var wishlists: [Wishlist] = []
    
    init() {
        loadSampleData()
        loadWishlists()
    }
    
    private func loadSampleData() {
        // Nearby properties
        nearbyProperties = [
            Property(name: "Pasteur Luxury Home", location: "Dago Pakar, Bandung", rating: 4.8, reviews: 29, distance: "29km away", price: 152, priceUnit: "/night", image: "house1", bedrooms: 4, bathrooms: 3, size: "42.0 m²", propertyType: .house),
            Property(name: "Aban Villa with a private pool", location: "Dago Pakar, Bandung", rating: 4.8, reviews: 29, distance: "29km away", price: 152, priceUnit: "/night", image: "villa1", bedrooms: 3, bathrooms: 2, size: "42.0 m²", propertyType: .villa)
        ]
        
        // All properties
        allProperties = [
            Property(name: "Villa Family Resort Dago Pakar", location: "Dago Pakar, Bandung", rating: 4.8, reviews: 29, distance: "29km away", price: 152, priceUnit: "/night", image: "villa2", bedrooms: 4, bathrooms: 2, size: "42.0 m²", isFavorite: true, propertyType: .villa),
            Property(name: "Lembang House", location: "Lembang, Bandung", rating: 4.8, reviews: 29, distance: "29km away", price: 152, priceUnit: "/night", image: "house2", bedrooms: 4, bathrooms: 2, size: "42.0 m²", isFavorite: true, propertyType: .house),
            Property(name: "Setiabudi Villa Family", location: "Setiabudi, Bandung", rating: 4.8, reviews: 31, distance: "31km away", price: 200, priceUnit: "/night", image: "villa3", bedrooms: 4, bathrooms: 2, size: "42.0 m²", propertyType: .villa),
            Property(name: "Cikole Jayagiri Resort", location: "Lembang, Bandung", rating: 4.8, reviews: 21, distance: "21km away", price: 124, priceUnit: "/night", image: "resort1", bedrooms: 3, bathrooms: 2, size: "35.0 m²", propertyType: .hotels)
        ]
        
        // Featured destinations
        destinations = [
            Destination(name: "Bali, Indonesia", description: "167 Recommend Stay", image: "bali"),
            Destination(name: "Yogyakarta, Indonesia", description: "167 Recommend Stay", image: "yogya")
        ]
    }
    
    private func loadWishlists() {
        // Sample wishlists
        wishlists = [
            Wishlist(
                name: "Wishlist 2024",
                savedCount: 2,
                properties: [],
                coverImages: ["villa1", "house1"]
            )
        ]
    }
    
    var filteredProperties: [Property] {
        if selectedPropertyType == .all {
            return allProperties
        }
        return allProperties.filter { $0.propertyType == selectedPropertyType }
    }
    
    func toggleFavorite(for property: Property) {
        selectedPropertyForWishlist = property
        showingAddToWishlist = true
    }
    
    func addPropertyToWishlist(_ property: Property, to wishlist: Wishlist) {
        if let index = wishlists.firstIndex(where: { $0.id == wishlist.id }) {
            // In real app, this would save to backend
            print("Adding \(property.name) to \(wishlist.name)")
        }
    }
    
    func createNewWishlist(name: String) {
        let newWishlist = Wishlist(
            name: name,
            savedCount: 0,
            properties: [],
            coverImages: []
        )
        wishlists.append(newWishlist)
    }
}

// MARK: - Wishlist Model
struct Wishlists: Identifiable {
    let id = UUID()
    var name: String
    var savedCount: Int
    var properties: [Property]
    var coverImages: [String]
}

// MARK: - Main Home View
struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    @State private var showingNotifications = false
    @State private var showingCreateWishlist = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                Color(UIColor.systemBackground)
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Custom Header
                    HomeHeader(showingNotifications: $showingNotifications)
                    
                    // Search Bar
                    HomeSearchBar(searchText: $viewModel.searchText)
                        .padding(.horizontal)
                        .padding(.vertical, 8)
                    
                    // Main Content
                    ScrollView {
                        VStack(spacing: 0) {
                            // Top sections with spacing
                            VStack(spacing: 24) {
                                // Nearby Section
                                NearbySection(properties: viewModel.nearbyProperties, onFavoriteToggle: { property in
                                    viewModel.toggleFavorite(for: property)
                                })
                                
                                // Featured Destinations
                                FeaturedDestinationSection(destinations: viewModel.destinations)
                            }
                            
                            // Property Type Tabs - No spacing above, connects to sections
                            PropertyTypeTabs(selectedType: $viewModel.selectedPropertyType)
                                .padding(.horizontal)
                                .padding(.top, 20)
                                .padding(.bottom, 16)
                            
                            // Properties List
                            PropertiesListSection(
                                properties: viewModel.filteredProperties,
                                onFavoriteToggle: viewModel.toggleFavorite
                            )
                          Color.clear.frame(height: 100)
                        }
                        
                    }
                    .scrollIndicators(.hidden)
                }
                
                // Bottom Tab Bar
              
            }
            .navigationBarHidden(true)
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $viewModel.showingAddToWishlist) {
            if let property = viewModel.selectedPropertyForWishlist {
                AddToWishlistViews(
                    property: property,
                    wishlists: viewModel.wishlists,
                    onAddToWishlist: { wishlist in
                        viewModel.addPropertyToWishlist(property, to: wishlist)
                        viewModel.showingAddToWishlist = false
                    },
                    onCreateNew: {
                        viewModel.showingAddToWishlist = false
                        showingCreateWishlist = true
                    },
                    onDismiss: {
                        viewModel.showingAddToWishlist = false
                    }
                )
                .presentationDetents([.medium])
                .presentationBackground(.clear)
                .presentationCornerRadius(20)
            }
        }
        .sheet(isPresented: $showingCreateWishlist) {
            CreateWishlistViews(
                onCreate: { name in
                    viewModel.createNewWishlist(name: name)
                    showingCreateWishlist = false
                    // Optionally, show the add to wishlist sheet again
                    if viewModel.selectedPropertyForWishlist != nil {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            viewModel.showingAddToWishlist = true
                        }
                    }
                },
                onDismiss: {
                    showingCreateWishlist = false
                }
            )
            .presentationBackground(.clear)
            .interactiveDismissDisabled()
        }
    }
}

// MARK: - Home Header
struct HomeHeader: View {
    @Binding var showingNotifications: Bool
    
    var body: some View {
        VStack(spacing: 8) {
          
            // Location Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Find your place in")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                    
                    HStack(spacing: 4) {
                        Image(systemName: "location.fill")
                            .foregroundColor(.orange)
                            .font(.system(size: 14))
                        
                        Text("Bandung, Indonesia")
                            .font(.system(size: 16, weight: .semibold))
                        
                        Image(systemName: "chevron.down")
                            .font(.system(size: 12))
                            .foregroundColor(.gray)
                    }
                }
                
                Spacer()
                
                // Icons
                HStack(spacing: 20) {
                    Button(action: {}) {
                        Image(systemName: "message")
                            .font(.system(size: 20))
                            .foregroundColor(.white)
                    }
                    
                    Button(action: { showingNotifications.toggle() }) {
                        Image(systemName: "bell")
                            .font(.system(size: 20))
                            .foregroundColor(.white)
                    }
                }
            }
            .padding(.horizontal)
        }
        .padding(.top, 50) // Account for notch
        .padding(.bottom, 10)
        .background(Color(UIColor.systemBackground))
    }
}

// MARK: - Search Bar
struct HomeSearchBar: View {
    @Binding var searchText: String
    
    var body: some View {
        HStack {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.gray)
                
                TextField("Where are you going?", text: $searchText)
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color(UIColor.secondarySystemBackground))
            .cornerRadius(25)
            
            // Profile Button
            Button(action: {}) {
                Circle()
                    .fill(Color.orange)
                    .frame(width: 44, height: 44)
                    .overlay(
                        Image(systemName: "person.fill")
                            .foregroundColor(.white)
                    )
            }
        }
    }
}

// MARK: - Nearby Section
struct NearbySection: View {
    let properties: [Property]
    let onFavoriteToggle: (Property) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Nearby")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
                
                Spacer()
                
                Button("Show all") {
                    // Show all action
                }
                .font(.system(size: 14))
                .foregroundColor(.blue)
            }
            .padding(.horizontal)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(properties) { property in
                        NearbyPropertyCard(property: property, onFavoriteToggle: {
                            onFavoriteToggle(property)
                        })
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}

// MARK: - Nearby Property Card
struct NearbyPropertyCard: View {
    let property: Property
    let onFavoriteToggle: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Image with favorite button
            ZStack(alignment: .topTrailing) {
                Rectangle()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                property.propertyType == .villa ? Color.blue.opacity(0.6) : Color.gray.opacity(0.4),
                                property.propertyType == .villa ? Color.blue.opacity(0.8) : Color.gray.opacity(0.6)
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 180, height: 140)
                    .cornerRadius(12)
                    .overlay(
                        Image(systemName: property.propertyType.icon)
                            .font(.system(size: 40))
                            .foregroundColor(.white.opacity(0.3))
                    )
                
                Button(action: onFavoriteToggle) {
                    Image(systemName: property.isFavorite ? "heart.fill" : "heart")
                        .foregroundColor(property.isFavorite ? .red : .white)
                        .padding(8)
                        .background(Color.black.opacity(0.3))
                        .clipShape(Circle())
                }
                .padding(8)
            }
            
            // Property details
            VStack(alignment: .leading, spacing: 4) {
                Text(property.name)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                    .lineLimit(2)
                    .frame(width: 180, alignment: .leading)
                
                Text(property.location)
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
                
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 10))
                        .foregroundColor(.orange)
                    
                    Text("\(property.rating, specifier: "%.1f")")
                        .font(.system(size: 12))
                        .foregroundColor(.white)
                    
                    Text("• \(property.distance)")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                }
                
                Text("$\(property.price)")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                + Text(property.priceUnit)
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
            }
        }
        .frame(width: 180)
    }
}

// MARK: - Featured Destinations Section
struct FeaturedDestinationSection: View {
    let destinations: [Destination]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Featured Destination")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
                
                Spacer()
                
                Button("Show all") {
                    // Show all action
                }
                .font(.system(size: 14))
                .foregroundColor(.blue)
            }
            .padding(.horizontal)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(destinations) { destination in
                        DestinationCard(destination: destination)
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}

// MARK: - Destination Card
struct DestinationCard: View {
    let destination: Destination
    
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            // Background image placeholder
            Rectangle()
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.gray.opacity(0.5),
                            Color.gray.opacity(0.7)
                        ]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 160, height: 200)
                .overlay(
                    Image(systemName: destination.name.contains("Bali") ? "leaf.fill" : "building.columns.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.white.opacity(0.3))
                )
            
            // Gradient overlay
            LinearGradient(
                gradient: Gradient(colors: [Color.black.opacity(0.8), Color.clear]),
                startPoint: .bottom,
                endPoint: .center
            )
            
            // Text content
            VStack(alignment: .leading, spacing: 4) {
                Text(destination.name)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                
                Text(destination.description)
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.8))
            }
            .padding()
        }
        .frame(width: 160, height: 200)
        .cornerRadius(16)
    }
}

// MARK: - Property Type Tabs
struct PropertyTypeTabs: View {
    @Binding var selectedType: PropertyType
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 0) {
                ForEach(PropertyType.allCases, id: \.self) { type in
                    PropertyTypeTab(
                        type: type,
                        isSelected: selectedType == type,
                        action: { selectedType = type }
                    )
                }
            }
        }
    }
}

// MARK: - Property Type Tab
struct PropertyTypeTab: View {
    let type: PropertyType
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: type.icon)
                    .font(.system(size: 24))
                    .foregroundColor(isSelected ? .white : .gray)
                    .frame(width: 50, height: 50)
                    .background(isSelected ? Color.gray.opacity(0.2) : Color.clear)
                    .cornerRadius(12)
                
                Text(type.rawValue)
                    .font(.system(size: 12))
                    .foregroundColor(isSelected ? .white : .gray)
            }
            .frame(width: 80)
        }
    }
}

// MARK: - Properties List Section
struct PropertiesListSection: View {
    let properties: [Property]
    let onFavoriteToggle: (Property) -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            ForEach(properties) { property in
                PropertyListCard(
                    property: property,
                    onFavoriteToggle: { onFavoriteToggle(property) }
                )
            }
        }
        .padding(.horizontal)
    }
}

// MARK: - Property List Card
struct PropertyListCard: View {
    let property: Property
    let onFavoriteToggle: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            // Property Image
            ZStack(alignment: .topTrailing) {
                Rectangle()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color.blue.opacity(0.4),
                                Color.purple.opacity(0.6)
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(height: 200)
                    .overlay(
                        Image(systemName: property.propertyType.icon)
                            .font(.system(size: 60))
                            .foregroundColor(.white.opacity(0.3))
                    )
                
                // Favorite button
                Button(action: onFavoriteToggle) {
                    Image(systemName: property.isFavorite ? "heart.fill" : "heart")
                        .font(.system(size: 20))
                        .foregroundColor(property.isFavorite ? .red : .white)
                        .padding(12)
                        .background(Color.black.opacity(0.3))
                        .clipShape(Circle())
                }
                .padding()
            }
            
            // Property Details
            VStack(alignment: .leading, spacing: 8) {
                Text(property.name)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Text(property.location)
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 12))
                        .foregroundColor(.orange)
                    
                    Text("\(property.rating, specifier: "%.1f") (\(property.reviews) Review)")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                }
                
                HStack(spacing: 16) {
                    HStack(spacing: 4) {
                        Image(systemName: "bed.double")
                            .font(.system(size: 12))
                            .foregroundColor(.gray)
                        Text("\(property.bedrooms) room")
                            .font(.system(size: 12))
                            .foregroundColor(.gray)
                    }
                    
                    HStack(spacing: 4) {
                        Image(systemName: "drop.fill")
                            .font(.system(size: 12))
                            .foregroundColor(.gray)
                        Text("\(property.bathrooms) bath")
                            .font(.system(size: 12))
                            .foregroundColor(.gray)
                    }
                    
                    HStack(spacing: 4) {
                        Image(systemName: "square.split.diagonal")
                            .font(.system(size: 12))
                            .foregroundColor(.gray)
                        Text(property.size)
                            .font(.system(size: 12))
                            .foregroundColor(.gray)
                    }
                }
                
                Text("$\(property.price)")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
                + Text(property.priceUnit)
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
            }
            .padding()
        }
        .background(Color(UIColor.secondarySystemBackground))
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.2), radius: 10, x: 0, y: 5)
    }
}



// MARK: - Tab Item
struct TabItem: View {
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
struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView()
    }
}

// MARK: - App Entry Point
struct HomeApp: App {
    var body: some Scene {
        WindowGroup {
            HomeView()
        }
    }
}

// MARK: - Add to Wishlist View
struct AddToWishlistViews: View {
    let property: Property
    let wishlists: [Wishlist]
    let onAddToWishlist: (Wishlist) -> Void
    let onCreateNew: () -> Void
    let onDismiss: () -> Void
    
    var body: some View {
        ZStack {
            // Blurred background
            Color.black.opacity(0.5)
                .ignoresSafeArea()
                .background(.ultraThinMaterial)
                .onTapGesture {
                    onDismiss()
                }
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Text("Add Wishlist")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Button(action: onDismiss) {
                        Image(systemName: "xmark")
                            .font(.system(size: 20))
                            .foregroundColor(.white)
                    }
                }
                .padding()
                
                // Wishlists Grid
                ScrollView {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                        // Existing wishlists
                        ForEach(wishlists) { wishlist in
                            Button(action: {
                                onAddToWishlist(wishlist)
                            }) {
                                WishlistGridItem(wishlist: wishlist)
                            }
                        }
                        
                        // Add New Option
                        Button(action: onCreateNew) {
                            AddNewWishlistItem()
                        }
                    }
                    .padding()
                }
                
                // Home Indicator
                Capsule()
                    .fill(Color.white)
                    .frame(width: 134, height: 5)
                    .padding(.bottom, 8)
            }
            .frame(maxWidth: .infinity, maxHeight: 500)
            .background(Color(UIColor.systemBackground))
            .cornerRadius(20)
            .padding()
        }
    }
}

// MARK: - Wishlist Grid Item
struct WishlistGridItem: View {
    let wishlist: Wishlist
    
    var body: some View {
        VStack(spacing: 8) {
            // Cover Images
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white)
                    .frame(height: 140)
                
                // Show property images if available
                if wishlist.coverImages.count >= 2 {
                    HStack(spacing: 1) {
                        // First property image
                        Rectangle()
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color.blue.opacity(0.6),
                                        Color.purple.opacity(0.8)
                                    ]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .overlay(
                                Image(systemName: "house.lodge.fill")
                                    .font(.system(size: 30))
                                    .foregroundColor(.white.opacity(0.5))
                            )
                        
                        // Second property image
                        Rectangle()
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color.cyan.opacity(0.6),
                                        Color.teal.opacity(0.8)
                                    ]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .overlay(
                                Image(systemName: "house.fill")
                                    .font(.system(size: 30))
                                    .foregroundColor(.white.opacity(0.5))
                            )
                    }
                } else {
                    // Empty state
                    Color.gray.opacity(0.1)
                }
            }
            .cornerRadius(12)
            
            // Wishlist Info
            VStack(alignment: .leading, spacing: 4) {
                Text(wishlist.name)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                Text("\(wishlist.savedCount) Saved")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}

// MARK: - Add New Wishlist Item
struct AddNewWishlistItem: View {
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.gray.opacity(0.3))
                    .frame(height: 140)
                
                Image(systemName: "plus")
                    .font(.system(size: 40))
                    .foregroundColor(.white)
            }
            
            VStack(alignment: .center, spacing: 4) {
                Text("Add New")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                
                Text(" ")
                    .font(.system(size: 14))
                    .frame(maxWidth: .infinity)
            }
        }
    }
}

// MARK: - Create Wishlist View
struct CreateWishlistViews: View {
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
                        // Name Input Label
                        Text("Name Wishlist")
                            .font(.system(size: 16))
                            .foregroundColor(.white)
                        
                        // Text Field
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
                            .onSubmit {
                                if !wishlistName.isEmpty && wishlistName.count <= 30 {
                                    onCreate(wishlistName)
                                }
                            }
                        
                        // Character Count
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
                
                // This spacer will be compressed when keyboard appears
                Spacer(minLength: 0)
            }
        }
        .ignoresSafeArea(.keyboard) // Allow content to move with keyboard
        .onAppear {
            // Automatically show keyboard
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                isTextFieldFocused = true
            }
        }
    }
}



struct RoundedCorners: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(roundedRect: rect, byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius))
        return Path(path.cgPath)
    }
}
