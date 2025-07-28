//
//  DestinationView.swift
//  TidoyDemo
//
//  Created by yoga arie on 09/06/25.
//

import SwiftUI

// MARK: - Data Models
struct DestinationDetail {
    let city: String
    let country: String
    let recommendedStays: Int
  var properties: [DestinationProperty]
}

struct DestinationProperty: Identifiable {
    let id = UUID()
    let name: String
    let location: String
    let rating: Double
    let reviews: Int
    let bedrooms: Int
    let bathrooms: Int
    let size: String
    let price: Int
    let priceUnit: String
    let image: String
    var isFavorite: Bool = false
}

enum DestinationSortOption: String, CaseIterable {
    case all = "All"
    case recommended = "Recommended"
    case popular = "Popular"
    case bestPrice = "Best Price"
}

// MARK: - View Model
class DestinationDetailViewModel: ObservableObject {
    @Published var destination: DestinationDetail
    @Published var selectedSort: DestinationSortOption = .all
    @Published var filterCount = 99
    @Published var showingFilter = false
    @Published var showingLocationChange = false
    
    init(city: String) {
        // In real app, this would fetch data based on the city
        self.destination = DestinationDetail(
            city: city,
            country: "Indonesia",
            recommendedStays: 167,
            properties: [
                DestinationProperty(
                    name: "Villa Family Resort Dago Pakar",
                    location: "Dago Pakar, Bandung",
                    rating: 4.8,
                    reviews: 21,
                    bedrooms: 4,
                    bathrooms: 2,
                    size: "42.0 m²",
                    price: 152,
                    priceUnit: "/night",
                    image: "villa1",
                    isFavorite: true
                ),
                DestinationProperty(
                    name: "Lembang House",
                    location: "Lembang, Bandung",
                    rating: 4.8,
                    reviews: 21,
                    bedrooms: 4,
                    bathrooms: 2,
                    size: "42.0 m²",
                    price: 152,
                    priceUnit: "/night",
                    image: "house1",
                    isFavorite: true
                ),
                DestinationProperty(
                    name: "Setiabudi Villa Family",
                    location: "Setiabudi, Bandung",
                    rating: 4.8,
                    reviews: 21,
                    bedrooms: 4,
                    bathrooms: 2,
                    size: "42.0 m²",
                    price: 200,
                    priceUnit: "/night",
                    image: "villa2",
                    isFavorite: false
                ),
                DestinationProperty(
                    name: "Cikole Jayagiri Resort",
                    location: "Cikole, Bandung",
                    rating: 4.8,
                    reviews: 21,
                    bedrooms: 3,
                    bathrooms: 2,
                    size: "38.0 m²",
                    price: 180,
                    priceUnit: "/night",
                    image: "resort1",
                    isFavorite: false
                )
            ]
        )
    }
    
    func toggleFavorite(for property: DestinationProperty) {
        if let index = destination.properties.firstIndex(where: { $0.id == property.id }) {
            destination.properties[index].isFavorite.toggle()
        }
    }
    
    var sortedProperties: [DestinationProperty] {
        switch selectedSort {
        case .all:
            return destination.properties
        case .recommended:
            return destination.properties.sorted { $0.rating > $1.rating }
        case .popular:
            return destination.properties.sorted { $0.isFavorite && !$1.isFavorite }
        case .bestPrice:
            return destination.properties.sorted { $0.price < $1.price }
        }
    }
}

// MARK: - Main Destination Detail View
struct DestinationDetailView: View {
    let city: String
    @StateObject private var viewModel: DestinationDetailViewModel
    @Environment(\.dismiss) var dismiss
    
    init(city: String) {
        self.city = city
        self._viewModel = StateObject(wrappedValue: DestinationDetailViewModel(city: city))
    }
    
    var body: some View {
        ZStack {
            // Background
            Color(UIColor.systemBackground)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                DestinationDetailHeader(
                    destination: viewModel.destination,
                    onBack: { dismiss() },
                    onChangeLocation: { viewModel.showingLocationChange = true }
                )
                
                // Sort Options
                DestinationSortBar(
                    selectedSort: $viewModel.selectedSort,
                    filterCount: viewModel.filterCount,
                    onFilterTap: { viewModel.showingFilter = true }
                )
                .padding(.horizontal)
                .padding(.vertical, 12)
                
                // Properties List
                ScrollView {
                    VStack(spacing: 16) {
                        ForEach(viewModel.sortedProperties) { property in
                            DestinationPropertyCard(
                                property: property,
                                onFavoriteToggle: {
                                    viewModel.toggleFavorite(for: property)
                                }
                            )
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 40)
                }
            }
            
            // Bottom Home Indicator
            VStack {
                Spacer()
                
                Capsule()
                    .fill(Color.white)
                    .frame(width: 134, height: 5)
                    .padding(.bottom, 8)
            }
        }
        .navigationBarHidden(true)
        .preferredColorScheme(.dark)
        .sheet(isPresented: $viewModel.showingFilter) {
            FilterView()
        }
        .sheet(isPresented: $viewModel.showingLocationChange) {
            // Location change sheet would go here
        }
    }
}

// MARK: - Header
struct DestinationDetailHeader: View {
    let destination: DestinationDetail
    let onBack: () -> Void
    let onChangeLocation: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            // Status Bar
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
            .padding(.horizontal)
            .foregroundColor(.white)
            .padding(.top, 10)
            
            // Navigation Header
          HStack(alignment: .center) {
                // Back Button
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 20))
                        .foregroundColor(.white)
                }
                
                Spacer()
                
                // Location Info
                VStack(spacing: 4) {
                    Text("\(destination.city), \(destination.country)")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Text("\(destination.recommendedStays) Recommend Stay")
                        .font(.system(size: 14))
                        .foregroundColor(.blue)
                }
                
                Spacer()
                
                // Change Button
                Button(action: onChangeLocation) {
                    Text("Change")
                        .font(.system(size: 14))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.gray.opacity(0.3))
                        .cornerRadius(20)
                }
            }
            .padding(.horizontal)
            .padding(.top, 20)
            .padding(.bottom, 12)
        }
    }
}

// MARK: - Sort Bar
struct DestinationSortBar: View {
    @Binding var selectedSort: DestinationSortOption
    let filterCount: Int
    let onFilterTap: () -> Void
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                // Sort option chips
                ForEach(DestinationSortOption.allCases, id: \.self) { option in
                    SortOptionChip(
                        title: option.rawValue,
                        isSelected: selectedSort == option,
                        action: { selectedSort = option }
                    )
                }
                
                // Filter button
                Button(action: onFilterTap) {
                    HStack(spacing: 6) {
                        Image(systemName: "slider.horizontal.3")
                            .font(.system(size: 14))
                        
                        Text("Filter")
                            .font(.system(size: 14))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color.gray.opacity(0.2))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                    )
                    .cornerRadius(20)
                    .overlay(
                        // Badge
                        Text("\(filterCount)")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.red)
                            .clipShape(Circle())
                            .offset(x: 25, y: -12),
                        alignment: .topTrailing
                    )
                }
            }
        }
    }
}

// MARK: - Sort Option Chip
struct SortOptionChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14))
                .foregroundColor(isSelected ? .black : .white)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(isSelected ? Color.white : Color.gray.opacity(0.2))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(isSelected ? Color.clear : Color.gray.opacity(0.3), lineWidth: 1)
                )
                .cornerRadius(20)
        }
    }
}

// MARK: - Property Card
struct DestinationPropertyCard: View {
    let property: DestinationProperty
    let onFavoriteToggle: () -> Void
    
    var body: some View {
        HStack(spacing: 0) {
            // Property Image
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
                .frame(width: 140, height: 140)
                .overlay(
                    Image(systemName: property.name.contains("Villa") ? "house.lodge.fill" :
                                   property.name.contains("Resort") ? "building.2.fill" : "house.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.white.opacity(0.3))
                )
                .cornerRadius(12, corners: [.topLeft, .bottomLeft])
            
            // Property Details
            VStack(alignment: .leading, spacing: 8) {
                // Name
                Text(property.name)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                    .lineLimit(2)
                
                // Location
                Text(property.location)
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                
                // Rating
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 12))
                        .foregroundColor(.orange)
                    
                    Text("\(property.rating, specifier: "%.1f") (\(property.reviews) Review)")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                }
                
                // Specs
                HStack(spacing: 16) {
                    HStack(spacing: 4) {
                        Image(systemName: "bed.double")
                            .font(.system(size: 12))
                        Text("\(property.bedrooms) room")
                            .font(.system(size: 12))
                    }
                    
                    HStack(spacing: 4) {
                        Image(systemName: "drop.fill")
                            .font(.system(size: 12))
                        Text("\(property.bathrooms)bath")
                            .font(.system(size: 12))
                    }
                    
                    HStack(spacing: 4) {
                        Image(systemName: "house")
                            .font(.system(size: 12))
                        Text(property.size)
                            .font(.system(size: 12))
                    }
                }
                .foregroundColor(.gray)
                
                // Price
                HStack {
                    Text("$\(property.price)")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                    + Text(property.priceUnit)
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                    
                    Spacer()
                    
                    // Favorite Button
                    Button(action: onFavoriteToggle) {
                        Image(systemName: property.isFavorite ? "heart.fill" : "heart")
                            .font(.system(size: 20))
                            .foregroundColor(property.isFavorite ? .red : .gray)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Color.gray.opacity(0.15))
        .cornerRadius(12)
    }
}

// MARK: - Corner Radius Extensio

// MARK: - Preview
struct DestinationDetailView_Previews: PreviewProvider {
    static var previews: some View {
        DestinationDetailView(city: "Bandung")
    }
}

// MARK: - App Entry Point
struct DestinationDetailApp: App {
    var body: some Scene {
        WindowGroup {
            DestinationDetailView(city: "Bandung")
        }
    }
}
