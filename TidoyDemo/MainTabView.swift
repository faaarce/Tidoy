import SwiftUI

// MARK: - Main App with Custom Navigation
struct MainTabView: View {
    @StateObject private var homeViewModel = HomeViewModel()
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // Discovery Tab
            CustomNavigationView {
                DiscoveryView(viewModel: homeViewModel)
            }
            .tabItem {
                Image(systemName: selectedTab == 0 ? "safari.fill" : "safari")
                Text("Discovery")
            }
            .tag(0)
            
            // Wishlist Tab
            CustomNavigationView {
                WishlistView()
                    .customNavigationTitle("Wishlist")
            }
            .tabItem {
                Image(systemName: selectedTab == 1 ? "heart.fill" : "heart")
                Text("Wishlist")
            }
            .tag(1)
            
            // Stay Tab
            CustomNavigationView {
                StayView()
                    .customNavigationTitle("Stay")
            }
            .tabItem {
                Image(systemName: selectedTab == 2 ? "calendar" : "calendar")
                Text("Stay")
            }
            .tag(2)
            
            // Profile Tab
            CustomNavigationView {
                ProfileView()
                    .customNavigationTitle("Profile")
            }
            .tabItem {
                Image(systemName: selectedTab == 3 ? "person.fill" : "person")
                Text("Profile")
            }
            .tag(3)
        }
        .accentColor(.orange)
        .preferredColorScheme(.dark)
    }
}

// MARK: - Custom Navigation View
struct CustomNavigationView<Content: View>: View {
    @ViewBuilder let content: Content
    @StateObject private var navigationState = NavigationState()
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(UIColor.systemBackground)
                    .ignoresSafeArea()
                
                content
                    .environmentObject(navigationState)
            }
            .navigationBarHidden(true)
        }
    }
}

// MARK: - Navigation State
class NavigationState: ObservableObject {
    @Published var title: String = ""
    @Published var searchText: String = ""
    @Published var showingNotifications = false
    @Published var showingMessages = false
}

// MARK: - Custom Navigation Modifier
extension View {
    func customNavigationTitle(_ title: String) -> some View {
        self.modifier(CustomNavigationTitle(title: title))
    }
}

struct CustomNavigationTitle: ViewModifier {
    let title: String
    @EnvironmentObject var navigationState: NavigationState
    
    func body(content: Content) -> some View {
        VStack(spacing: 0) {
            // Simple Navigation Bar
            SimpleNavigationBar(title: title)
            
            content
        }
        .onAppear {
            navigationState.title = title
        }
    }
}

// MARK: - Simple Navigation Bar
struct SimpleNavigationBar: View {
    let title: String
    @EnvironmentObject var navigationState: NavigationState
    
    var body: some View {
        HStack {
            Text(title)
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            Spacer()
            
            // Actions
            HStack(spacing: 16) {
                Button(action: { navigationState.showingMessages.toggle() }) {
                    Image(systemName: "message")
                        .font(.title3)
                        .foregroundColor(.white)
                }
                
                Button(action: { navigationState.showingNotifications.toggle() }) {
                    Image(systemName: "bell")
                        .font(.title3)
                        .foregroundColor(.white)
                }
            }
        }
        .padding(.horizontal)
        .padding(.top, 60) // Safe area padding
        .padding(.bottom, 16)
        .background(Color(UIColor.systemBackground))
    }
}

// MARK: - Discovery View with Custom Navigation
struct DiscoveryView: View {
  @ObservedObject var viewModel: HomeViewModel
     @EnvironmentObject var navigationState: NavigationState
     @State private var showingCreateWishlist = false
     @State private var navigateToNotifications = false
  
    var body: some View {
        VStack(spacing: 0) {
            // Custom Navigation Header
            DiscoveryNavigationHeader(searchText: $navigationState.searchText)
            
            // Main Content
            ScrollView {
                VStack(spacing: 24) {
                    // Nearby Section
                    NearbySection(properties: viewModel.nearbyProperties) { property in
                        viewModel.toggleFavorite(for: property)
                    }
                    
                    // Featured Destinations
                    FeaturedDestinationSection(destinations: viewModel.destinations)
                    
                    // Property Type Tabs
                    PropertyTypeTabs(selectedType: $viewModel.selectedPropertyType)
                        .padding(.horizontal)
                        .padding(.vertical, 16)
                    
                    // Properties List
                    PropertiesListSection(
                        properties: viewModel.filteredProperties,
                        onFavoriteToggle: viewModel.toggleFavorite
                    )
                    
                    // Bottom spacing
                    Color.clear.frame(height: 20)
                }
            }
            .scrollIndicators(.hidden)
        }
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
            CreateWishlistView(
                onCreate: { name in
                    viewModel.createNewWishlist(name: name)
                    showingCreateWishlist = false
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

// MARK: - Discovery Navigation Header
struct DiscoveryNavigationHeader: View {
    @Binding var searchText: String
    @EnvironmentObject var navigationState: NavigationState
    @FocusState private var isSearchFocused: Bool
    @State private var showMapView = false
    
    var body: some View {
        VStack(spacing: 12) {
            // Top section with location and actions
            HStack {
                // Location
                VStack(alignment: .leading, spacing: 4) {
                    Text("Find your place in")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Button(action: {
                        // Location picker action
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: "location.fill")
                                .foregroundColor(.orange)
                                .font(.system(size: 14))
                            
                            Text("Bandung, Indonesia")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                            
                            Image(systemName: "chevron.down")
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                Spacer()
                
                // Action buttons
                HStack(spacing: 16) {
                    Button(action: { navigationState.showingMessages.toggle() }) {
                        Image(systemName: "message")
                            .font(.system(size: 20))
                            .foregroundColor(.white)
                    }
                    
                    Button(action: { navigationState.showingNotifications.toggle() }) {
                        Image(systemName: "bell")
                            .font(.system(size: 20))
                            .foregroundColor(.white)
                    }
                }
            }
            .padding(.horizontal)
            
            // Search bar with map toggle
            HStack(spacing: 12) {
                // Search field
                HStack(spacing: 12) {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)
                        .font(.system(size: 16))
                    
                    TextField("Where are you going?", text: $searchText)
                        .foregroundColor(.white)
                        .font(.system(size: 16))
                        .focused($isSearchFocused)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color(UIColor.secondarySystemBackground))
                .cornerRadius(25)
                
                // Map/List toggle button
                Button(action: { showMapView.toggle() }) {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color.blue.opacity(0.8),
                                        Color.purple.opacity(0.6)
                                    ]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 44, height: 44)
                        
                        Image(systemName: showMapView ? "list.bullet" : "map.fill")
                            .foregroundColor(.white)
                            .font(.system(size: 18))
                    }
                }
                .animation(.easeInOut(duration: 0.2), value: showMapView)
            }
            .padding(.horizontal)
        }
        .padding(.top, 50) // Safe area padding
        .padding(.bottom, 12)
        .background(
            Color(UIColor.systemBackground)
                .ignoresSafeArea(edges: .top)
        )
    }
}



#Preview {
    MainTabView()
}
