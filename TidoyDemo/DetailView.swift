//
//  DetailView.swift
//  TidoyDemo
//
//  Created by yoga arie on 09/06/25.
//

import SwiftUI
import MapKit

// MARK: - Data Models
struct PropertyDetail: Identifiable {
    let id = UUID()
    let name: String
    let location: String
    let address: String
    let rating: Double
    let reviews: Int
    let bedrooms: Int
    let bathrooms: Int
    let size: String
    let description: String
    let images: [String]
    let price: Int
    let priceUnit: String
    let owner: PropertyOwner
    let amenities: [Amenity]
    let nearbyFacilities: [Facility]
    let coordinate: CLLocationCoordinate2D
}

struct PropertyOwner {
    let name: String
    let image: String
    let isVerified: Bool
}

struct Amenity {
    let icon: String
    let name: String
}

struct Facility {
    let type: FacilityType
    let name: String
    let distance: String
}

enum FacilityType {
    case minimarket
    case restaurant
    case train
    case airport
    case playground
    
    var icon: String {
        switch self {
        case .minimarket: return "cart.fill"
        case .restaurant: return "fork.knife"
        case .train: return "tram.fill"
        case .airport: return "airplane"
        case .playground: return "figure.play"
        }
    }
    
    var color: Color {
        switch self {
        case .minimarket: return .green
        case .restaurant: return .red
        case .train: return .orange
        case .airport: return .blue
        case .playground: return .gray
        }
    }
}

struct Review: Identifiable {
    let id = UUID()
    let userName: String
    let userImage: String
    let rating: Int
    let date: String
    let comment: String
    let userLocation: String
}

// MARK: - View Model
class ProductDetailViewModel: ObservableObject {
    @Published var property: PropertyDetail
    @Published var reviews: [Review] = []
    @Published var currentImageIndex = 0
    @Published var isFavorite = false
    @Published var showingShareSheet = false
    @Published var showingAllReviews = false
    
    init() {
        // Sample data
        self.property = PropertyDetail(
            name: "Villa Family Resort Dago Pakar - View Mountain",
            location: "Dago Pakar, Bandung",
            address: "Dago Pakar Villa Px-16, Jl. Dago Pakar Permai IV No.16, Mekarsaluyu, Cimenyan, Bandung Regency, West Java 40198",
            rating: 4.8,
            reviews: 21,
            bedrooms: 4,
            bathrooms: 2,
            size: "42.0 m²",
            description: "Villa Family Resort Dago Pakar offers ideal accommodation for an unforgettable family vacation. Located in the Dago Pakar area, which is famous for its natural beauty and fresh air, this villa provides stunning mountain views directly from your room. This property is designed with a modern minimalist concept that is comfortable and spacious, perfect for families who want to enjoy quality time together.",
            images: ["villa1", "villa2", "villa3"],
            price: 152,
            priceUnit: "/night",
            owner: PropertyOwner(name: "Adaline Alexa", image: "owner1", isVerified: true),
            amenities: [
                Amenity(icon: "mountain.2", name: "Sea View"),
                Amenity(icon: "wind", name: "AC"),
                Amenity(icon: "wifi", name: "Wifi"),
                Amenity(icon: "lock.fill", name: "Security"),
                Amenity(icon: "fork.knife", name: "Breakfast"),
                Amenity(icon: "tv", name: "Netflix"),
                Amenity(icon: "drop.fill", name: "Hot Water"),
                Amenity(icon: "square.grid.3x3.fill", name: "View All")
            ],
            nearbyFacilities: [
                Facility(type: .minimarket, name: "Minimarket", distance: "500m"),
                Facility(type: .restaurant, name: "Restaurant", distance: "1km"),
                Facility(type: .train, name: "Train", distance: "5km"),
                Facility(type: .airport, name: "Airport", distance: "25km"),
                Facility(type: .playground, name: "Playground", distance: "2km")
            ],
            coordinate: CLLocationCoordinate2D(latitude: -6.8569, longitude: 107.6340)
        )
        
        // Sample reviews
        self.reviews = [
            Review(
                userName: "Amanda",
                userImage: "user1",
                rating: 5,
                date: "12 January 2024",
                comment: "Overall, it was much cozier and more comfortable than I thought. I liked that it was private I could use the...",
                userLocation: "Malaysia"
            ),
            Review(
                userName: "Adriano",
                userImage: "user2",
                rating: 5,
                date: "8 January 2024",
                comment: "Overall, it was much cozier and more comfortable than I thought. I liked that it was...",
                userLocation: "Australia"
            )
        ]
    }
}

// MARK: - Main Product Detail View
struct ProductDetailView: View {
    @StateObject private var viewModel = ProductDetailViewModel()
    @Environment(\.dismiss) var dismiss
    @State private var showingReservation = false
    
    var body: some View {
        ZStack {
            Color(UIColor.systemBackground)
                .ignoresSafeArea()
            
            // Main Content
            ScrollView {
                VStack(spacing: 0) {
                    // Image Gallery
                    PropertyImageGallery(
                        images: viewModel.property.images,
                        currentIndex: $viewModel.currentImageIndex,
                        isFavorite: $viewModel.isFavorite,
                        onShare: { viewModel.showingShareSheet = true },
                        onBack: { dismiss() }
                    )
                    
                    // Property Details
                    VStack(alignment: .leading, spacing: 20) {
                        // Title and Location
                        PropertyHeaderInfo(property: viewModel.property)
                        
                        // Owner Info
                        OwnerInfoView(owner: viewModel.property.owner)
                        
                        Divider()
                        
                        // Description
                        DescriptionSection(description: viewModel.property.description)
                        
                        Divider()
                        
                        // Amenities
                        AmenitiesSection(amenities: viewModel.property.amenities)
                        
                        Divider()
                        
                        // Reviews
                        ReviewsSection(
                            reviews: viewModel.reviews,
                            averageRating: viewModel.property.rating,
                            totalReviews: viewModel.property.reviews,
                            onShowAll: { viewModel.showingAllReviews = true }
                        )
                        
                        Divider()
                        
                        // Location
                        LocationSection(
                            property: viewModel.property,
                            nearbyFacilities: viewModel.property.nearbyFacilities
                        )
                    }
                    .padding()
                    .padding(.bottom, 100) // Space for bottom bar
                }
            }
            .ignoresSafeArea(edges: .top)
            
            // Bottom Bar
            VStack {
                Spacer()
                BottomReservationBar(
                    price: viewModel.property.price,
                    priceUnit: viewModel.property.priceUnit,
                    onReserve: { showingReservation = true }
                )
            }
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $viewModel.showingShareSheet) {
            // Share sheet implementation
        }
        .sheet(isPresented: $viewModel.showingAllReviews) {
            // All reviews sheet
        }
        .sheet(isPresented: $showingReservation) {
            // Reservation sheet
        }
    }
}

// MARK: - Image Gallery
struct PropertyImageGallery: View {
    let images: [String]
    @Binding var currentIndex: Int
    @Binding var isFavorite: Bool
    let onShare: () -> Void
    let onBack: () -> Void
    
    var body: some View {
        ZStack(alignment: .topTrailing) {
            // Image
            TabView(selection: $currentIndex) {
                ForEach(0..<images.count, id: \.self) { index in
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
                            Image(systemName: "photo")
                                .font(.system(size: 60))
                                .foregroundColor(.white.opacity(0.3))
                        )
                        .tag(index)
                }
            }
            .tabViewStyle(PageTabViewStyle())
            .frame(height: 300)
            
            // Top Controls
            HStack {
                // Back Button
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 20))
                        .foregroundColor(.white)
                        .padding(12)
                        .background(Color.black.opacity(0.5))
                        .clipShape(Circle())
                }
                
                Spacer()
                
                // Share and Favorite
                HStack(spacing: 12) {
                    Button(action: onShare) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 20))
                            .foregroundColor(.white)
                            .padding(12)
                            .background(Color.black.opacity(0.5))
                            .clipShape(Circle())
                    }
                    
                    Button(action: { isFavorite.toggle() }) {
                        Image(systemName: isFavorite ? "heart.fill" : "heart")
                            .font(.system(size: 20))
                            .foregroundColor(isFavorite ? .red : .white)
                            .padding(12)
                            .background(Color.black.opacity(0.5))
                            .clipShape(Circle())
                    }
                }
            }
            .padding()
            
            // Image Counter
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Text("\(currentIndex + 1)/\(images.count)")
                        .font(.system(size: 14))
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.black.opacity(0.5))
                        .cornerRadius(20)
                        .padding()
                }
            }
        }
    }
}

// MARK: - Property Header Info
struct PropertyHeaderInfo: View {
    let property: PropertyDetail
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(property.name)
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.white)
            
            Text(property.location)
                .font(.system(size: 16))
                .foregroundColor(.gray)
            
            // Property Info
            HStack(spacing: 16) {
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 12))
                        .foregroundColor(.orange)
                    Text("\(property.rating, specifier: "%.1f") (\(property.reviews) Review)")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                }
                
                HStack(spacing: 12) {
                    HStack(spacing: 4) {
                        Image(systemName: "bed.double")
                            .font(.system(size: 12))
                        Text("\(property.bedrooms) room")
                            .font(.system(size: 12))
                    }
                    
                    HStack(spacing: 4) {
                        Image(systemName: "drop.fill")
                            .font(.system(size: 12))
                        Text("\(property.bathrooms) bath")
                            .font(.system(size: 12))
                    }
                    
                    HStack(spacing: 4) {
                        Image(systemName: "square.split.diagonal")
                            .font(.system(size: 12))
                        Text(property.size)
                            .font(.system(size: 12))
                    }
                }
                .foregroundColor(.gray)
            }
        }
    }
}

// MARK: - Owner Info View
struct OwnerInfoView: View {
    let owner: PropertyOwner
    
    var body: some View {
        HStack {
            // Owner Photo
            Circle()
                .fill(Color.gray.opacity(0.3))
                .frame(width: 50, height: 50)
                .overlay(
                    Image(systemName: "person.fill")
                        .foregroundColor(.gray)
                )
            
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 4) {
                    Text(owner.name)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                    
                    if owner.isVerified {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 14))
                            .foregroundColor(.blue)
                    }
                }
                
                Text("Property Owner")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            // Message Button
            Button(action: {}) {
                Image(systemName: "message.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.white)
                    .padding(10)
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(8)
            }
        }
    }
}

// MARK: - Description Section
struct DescriptionSection: View {
    let description: String
    @State private var isExpanded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Description")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            
            Text(description)
                .font(.system(size: 14))
                .foregroundColor(.gray)
                .lineLimit(isExpanded ? nil : 3)
                .animation(.easeInOut, value: isExpanded)
            
            Button(action: { isExpanded.toggle() }) {
                Text(isExpanded ? "Show less" : "Read more")
                    .font(.system(size: 14))
                    .foregroundColor(.blue)
            }
        }
    }
}

// MARK: - Amenities Section
struct AmenitiesSection: View {
    let amenities: [Amenity]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("What this place offers")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                ForEach(amenities, id: \.name) { amenity in
                    VStack(spacing: 8) {
                        Image(systemName: amenity.icon)
                            .font(.system(size: 24))
                            .foregroundColor(.white)
                            .frame(width: 50, height: 50)
                            .background(Color.gray.opacity(0.2))
                            .cornerRadius(12)
                        
                        Text(amenity.name)
                            .font(.system(size: 10))
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                    }
                }
            }
        }
    }
}

// MARK: - Reviews Section
struct ReviewsSection: View {
    let reviews: [Review]
    let averageRating: Double
    let totalReviews: Int
    let onShowAll: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 16))
                        .foregroundColor(.orange)
                    
                    Text("\(averageRating, specifier: "%.1f") (\(totalReviews) Review)")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                }
                
                Spacer()
                
                Button(action: onShowAll) {
                    Text("Show all")
                        .font(.system(size: 14))
                        .foregroundColor(.blue)
                }
            }
            
            // Review Cards
            VStack(spacing: 16) {
                ForEach(reviews.prefix(2)) { review in
                    ReviewCard(review: review)
                }
            }
        }
    }
}

// MARK: - Review Card
struct ReviewCard: View {
    let review: Review
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                // User Photo
                Circle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 40, height: 40)
                    .overlay(
                        Image(systemName: "person.fill")
                            .foregroundColor(.gray)
                    )
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(review.userName)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Text(review.userLocation)
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                Text(review.date)
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
            }
            
            // Rating Stars
            HStack(spacing: 2) {
                ForEach(0..<5) { index in
                    Image(systemName: index < review.rating ? "star.fill" : "star")
                        .font(.system(size: 12))
                        .foregroundColor(.orange)
                }
            }
            
            Text(review.comment)
                .font(.system(size: 14))
                .foregroundColor(.gray)
                .lineLimit(2)
            
            Button(action: {}) {
                Text("Read more")
                    .font(.system(size: 14))
                    .foregroundColor(.blue)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }
}

// MARK: - Location Section
struct LocationSection: View {
    let property: PropertyDetail
    let nearbyFacilities: [Facility]
    @State private var region: MKCoordinateRegion
    
    init(property: PropertyDetail, nearbyFacilities: [Facility]) {
        self.property = property
        self.nearbyFacilities = nearbyFacilities
        self._region = State(initialValue: MKCoordinateRegion(
            center: property.coordinate,
            span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
        ))
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Location")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            
            // Map
            Map(coordinateRegion: $region, annotationItems: [property]) { item in
                MapPin(coordinate: item.coordinate, tint: .orange)
            }
            .frame(height: 200)
            .cornerRadius(12)
            .disabled(true)
            
            // Address
            Text(property.address)
                .font(.system(size: 14))
                .foregroundColor(.gray)
            
            // Go to Maps Button
            Button(action: {}) {
                Text("Go to Maps")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.blue)
                    .frame(maxWidth: .infinity)
            }
            
            // Nearest Facilities
            VStack(alignment: .leading, spacing: 12) {
                Text("Nearest public facilities")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(nearbyFacilities, id: \.name) { facility in
                            FacilityChip(facility: facility)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Facility Chip
struct FacilityChip: View {
    let facility: Facility
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: facility.type.icon)
                .font(.system(size: 24))
                .foregroundColor(.white)
                .frame(width: 50, height: 50)
                .background(facility.type.color)
                .clipShape(Circle())
            
            Text(facility.name)
                .font(.system(size: 12))
                .foregroundColor(.white)
            
            Text(facility.distance)
                .font(.system(size: 10))
                .foregroundColor(.gray)
        }
    }
}

// MARK: - Bottom Reservation Bar
struct BottomReservationBar: View {
    let price: Int
    let priceUnit: String
    let onReserve: () -> Void
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Start From")
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
                
                Text("$\(price)")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                + Text(priceUnit)
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            Button(action: onReserve) {
                Text("Reserve")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 180)
                    .padding(.vertical, 16)
                    .background(Color.orange)
                    .cornerRadius(12)
            }
        }
        .padding()
        .background(Color(UIColor.secondarySystemBackground))
    }
}

// MARK: - Preview
struct ProductDetailView_Previews: PreviewProvider {
    static var previews: some View {
        ProductDetailView()
    }
}

// MARK: - App Entry Point
struct ProductDetailApp: App {
    var body: some Scene {
        WindowGroup {
            ProductDetailView()
        }
    }
}
