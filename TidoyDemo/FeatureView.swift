//
//  FeatureView.swift
//  TidoyDemo
//
//  Created by yoga arie on 09/06/25.
//

import SwiftUI


// MARK: - Data Models
struct FeaturedDestination: Identifiable {
    let id = UUID()
    let name: String
    let country: String
    let recommendedStays: Int
    let image: String
}

// MARK: - View Model
class FeatureDestinationViewModel: ObservableObject {
    @Published var destinations: [FeaturedDestination] = []
    
    init() {
        loadDestinations()
    }
    
    private func loadDestinations() {
        destinations = [
            FeaturedDestination(
                name: "Bali",
                country: "Indonesia",
                recommendedStays: 167,
                image: "bali_temple"
            ),
            FeaturedDestination(
                name: "Yogyakarta",
                country: "Indonesia",
                recommendedStays: 167,
                image: "yogya_monument"
            ),
            FeaturedDestination(
                name: "Bandung",
                country: "Indonesia",
                recommendedStays: 167,
                image: "bandung_bridge"
            ),
            FeaturedDestination(
                name: "Jakarta",
                country: "Indonesia",
                recommendedStays: 167,
                image: "jakarta_monument"
            ),
            FeaturedDestination(
                name: "Surabaya",
                country: "Indonesia",
                recommendedStays: 167,
                image: "surabaya_building"
            ),
            FeaturedDestination(
                name: "Lombok",
                country: "Indonesia",
                recommendedStays: 167,
                image: "lombok_beach"
            )
        ]
    }
}

// MARK: - Main Feature Destination View
struct FeatureDestinationView: View {
    @StateObject private var viewModel = FeatureDestinationViewModel()
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            // Background
            Color(UIColor.systemBackground)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                FeatureDestinationHeader(onBack: { dismiss() })
                
                // Destinations Grid
                ScrollView {
                    LazyVGrid(
                        columns: [
                            GridItem(.flexible(), spacing: 12),
                            GridItem(.flexible(), spacing: 12)
                        ],
                        spacing: 12
                    ) {
                        ForEach(viewModel.destinations) { destination in
                            DestinationGridCard(destination: destination)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 12)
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
    }
}

// MARK: - Header
struct FeatureDestinationHeader: View {
    let onBack: () -> Void
    
    var body: some View {
        // Status Bar
        VStack(spacing: 0) {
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
            HStack {
                // Back Button
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 20))
                        .foregroundColor(.white)
                }
                
                Spacer()
                
                Text("Feature Destination")
                    .font(.system(size: 17, weight: .regular))
                    .foregroundColor(.white)
                
                Spacer()
                
                // Placeholder for balance
                Color.clear
                    .frame(width: 20)
            }
            .padding(.horizontal)
            .padding(.top, 20)
            .padding(.bottom, 12)
        }
    }
}

// MARK: - Destination Grid Card
struct DestinationGridCard: View {
    let destination: FeaturedDestination
    
    var body: some View {
        VStack(spacing: 0) {
            // Destination Image
            ZStack(alignment: .bottom) {
                // Image placeholder with gradient
                Rectangle()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color.gray.opacity(0.4),
                                Color.gray.opacity(0.6)
                            ]),
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .aspectRatio(0.85, contentMode: .fit)
                    .overlay(
                        // Simulate different landmarks based on destination
                        Group {
                            if destination.name == "Bali" {
                                Image(systemName: "building.columns")
                                    .font(.system(size: 50))
                                    .foregroundColor(.white.opacity(0.5))
                            } else if destination.name == "Yogyakarta" {
                                Image(systemName: "building")
                                    .font(.system(size: 50))
                                    .foregroundColor(.white.opacity(0.5))
                            } else if destination.name == "Bandung" {
                                Image(systemName: "road.lanes")
                                    .font(.system(size: 50))
                                    .foregroundColor(.white.opacity(0.5))
                            } else if destination.name == "Jakarta" {
                                Image(systemName: "building.2.crop.circle")
                                    .font(.system(size: 50))
                                    .foregroundColor(.white.opacity(0.5))
                            } else if destination.name == "Surabaya" {
                                Image(systemName: "building.fill")
                                    .font(.system(size: 50))
                                    .foregroundColor(.white.opacity(0.5))
                            } else {
                                Image(systemName: "water.waves")
                                    .font(.system(size: 50))
                                    .foregroundColor(.white.opacity(0.5))
                            }
                        }
                    )
                
                // Gradient overlay for text readability
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.black.opacity(0.7),
                        Color.clear
                    ]),
                    startPoint: .bottom,
                    endPoint: .center
                )
                .frame(height: 100)
                
                // Destination Info
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(destination.name), \(destination.country)")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                    
                    Text("\(destination.recommendedStays) Recommend Stay")
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.8))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 12)
                .padding(.bottom, 12)
            }
            .cornerRadius(12)
        }
    }
}

// MARK: - Preview
struct FeatureDestinationView_Previews: PreviewProvider {
    static var previews: some View {
        FeatureDestinationView()
    }
}

// MARK: - App Entry Point
struct FeatureDestinationApp: App {
    var body: some Scene {
        WindowGroup {
            FeatureDestinationView()
        }
    }
}
