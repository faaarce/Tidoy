//
//  NearbyView.swift
//  TidoyDemo
//
//  Created by yoga arie on 09/06/25.
//

import SwiftUI

import SwiftUI

// MARK: - Data Models
struct NearbyProperty: Identifiable {
    let id = UUID()
    let name: String
    let location: String
    let rating: Double
    let distance: String
    let price: Int
    let priceUnit: String
    let image: String
    var isFavorite: Bool = false
}

enum SortOption: String, CaseIterable {
    case all = "All"
    case recommended = "Recommended"
    case popular = "Popular"
    case bestPrice = "Best Price"
}

// MARK: - View Model
class NearbyViewModel: ObservableObject {
    @Published var properties: [NearbyProperty] = []
    @Published var selectedSort: SortOption = .all
    @Published var filterCount = 99
    @Published var showingFilter = false
    
    init() {
        loadProperties()
    }
    
    private func loadProperties() {
        properties = [
            NearbyProperty(
                name: "Pasteur Luxury Home",
                location: "Bandung",
                rating: 4.8,
                distance: "25km away",
                price: 152,
                priceUnit: "/night",
                image: "house1"
            ),
            NearbyProperty(
                name: "Abah Villa with a private pool",
                location: "Bandung",
                rating: 4.8,
                distance: "25km away",
                price: 152,
                priceUnit: "/night",
                image: "villa1",
                isFavorite: true
            ),
            NearbyProperty(
                name: "Dago Luxury Home",
                location: "Bandung",
                rating: 4.8,
                distance: "25km away",
                price: 152,
                priceUnit: "/night",
                image: "house2"
            ),
            NearbyProperty(
                name: "Nini Villa with a private pool",
                location: "Bandung",
                rating: 4.8,
                distance: "25km away",
                price: 152,
                priceUnit: "/night",
                image: "villa2"
            ),
            NearbyProperty(
                name: "Modern Luxury Villa",
                location: "Bandung",
                rating: 4.8,
                distance: "25km away",
                price: 152,
                priceUnit: "/night",
                image: "villa3",
                isFavorite: true
            ),
            NearbyProperty(
                name: "Contemporary Beach House",
                location: "Bandung",
                rating: 4.8,
                distance: "25km away",
                price: 152,
                priceUnit: "/night",
                image: "house3",
                isFavorite: true
            )
        ]
    }
    
    func toggleFavorite(for property: NearbyProperty) {
        if let index = properties.firstIndex(where: { $0.id == property.id }) {
            properties[index].isFavorite.toggle()
        }
    }
    
    var sortedProperties: [NearbyProperty] {
        switch selectedSort {
        case .all:
            return properties
        case .recommended:
            // Sort by rating and favorites
            return properties.sorted { $0.rating > $1.rating }
        case .popular:
            // Sort by favorites first
            return properties.sorted { $0.isFavorite && !$1.isFavorite }
        case .bestPrice:
            // Sort by price ascending
            return properties.sorted { $0.price < $1.price }
        }
    }
}

// MARK: - Main Nearby View
struct NearbyView: View {
    @StateObject private var viewModel = NearbyViewModel()
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            // Background
            Color(UIColor.systemBackground)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                NearbyHeader(onBack: { dismiss() })
                
                // Sort Options
                SortOptionsBar(
                    selectedSort: $viewModel.selectedSort,
                    filterCount: viewModel.filterCount,
                    onFilterTap: { viewModel.showingFilter = true }
                )
                .padding(.horizontal)
                .padding(.vertical, 12)
                
                // Properties Grid
                ScrollView {
                    LazyVGrid(
                        columns: [
                            GridItem(.flexible(), spacing: 12),
                            GridItem(.flexible(), spacing: 12)
                        ],
                        spacing: 12
                    ) {
                        ForEach(viewModel.sortedProperties) { property in
                            NearbyPropertyCards(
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
            // Filter sheet would go here
            FilterView()
        }
    }
}

// MARK: - Header
struct NearbyHeader: View {
    let onBack: () -> Void
    
    var body: some View {
        HStack {
            // Back Button
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20))
                    .foregroundColor(.white)
            }
            
            Spacer()
            
            Text("Nearby")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.white)
            
            Spacer()
            
            // Placeholder for balance
            Color.clear
                .frame(width: 20)
        }
        .padding(.horizontal)
        .padding(.top, 60) // Account for status bar
        .padding(.bottom, 16)
    }
}

// MARK: - Sort Options Bar
struct SortOptionsBar: View {
    @Binding var selectedSort: SortOption
    let filterCount: Int
    let onFilterTap: () -> Void
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                // Sort option chips
                ForEach(SortOption.allCases, id: \.self) { option in
                    SortChip(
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

// MARK: - Sort Chip
struct SortChip: View {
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

// MARK: - Nearby Property Card
struct NearbyPropertyCards: View {
    let property: NearbyProperty
    let onFavoriteToggle: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            // Property Image
            ZStack(alignment: .topTrailing) {
                Rectangle()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color.blue.opacity(0.6),
                                Color.blue.opacity(0.8)
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .aspectRatio(1.2, contentMode: .fit)
                    .overlay(
                        Image(systemName: property.name.contains("Villa") ? "house.lodge.fill" : "house.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.white.opacity(0.3))
                    )
                
                // Favorite Button
                Button(action: onFavoriteToggle) {
                    Image(systemName: property.isFavorite ? "heart.fill" : "heart")
                        .font(.system(size: 16))
                        .foregroundColor(property.isFavorite ? .red : .white)
                        .padding(8)
                        .background(Color.black.opacity(0.3))
                        .clipShape(Circle())
                }
                .padding(8)
            }
            
            // Property Details
            VStack(alignment: .leading, spacing: 6) {
                Text(property.name)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                Text(property.location)
                    .font(.system(size: 13))
                    .foregroundColor(.gray)
                
                HStack(spacing: 8) {
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 11))
                            .foregroundColor(.orange)
                        
                        Text("\(property.rating, specifier: "%.1f")")
                            .font(.system(size: 13))
                            .foregroundColor(.white)
                    }
                    
                    Text("•")
                        .foregroundColor(.gray)
                    
                    Text(property.distance)
                        .font(.system(size: 13))
                        .foregroundColor(.gray)
                }
                
                HStack(alignment: .bottom, spacing: 0) {
                    Text("$\(property.price)")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text(property.priceUnit)
                        .font(.system(size: 13))
                        .foregroundColor(.gray)
                        .offset(y: -2)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Color.gray.opacity(0.15))
        .cornerRadius(16)
    }
}

// MARK: - Filter View (Placeholder)
struct FilterView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(UIColor.systemBackground)
                    .ignoresSafeArea()
                
                VStack {
                    Text("Filter Options")
                        .font(.title)
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Button("Apply Filters") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.orange)
                    .cornerRadius(12)
                }
                .padding()
            }
            .preferredColorScheme(.dark)
        }
    }
}

// MARK: - Preview
struct NearbyView_Previews: PreviewProvider {
    static var previews: some View {
        NearbyView()
    }
}

// MARK: - App Entry Point
struct NearbyApp: App {
    var body: some Scene {
        WindowGroup {
            NearbyView()
        }
    }
}
