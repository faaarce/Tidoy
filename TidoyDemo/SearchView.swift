//
//  SearchView.swift
//  TidoyDemo
//
//  Created by yoga arie on 10/06/25.
//

import SwiftUI

// MARK: - Data Models
struct SearchDestination: Identifiable {
    let id = UUID()
    let name: String
    let country: String
    let stayCount: String
    let image: String
    let type: DestinationType
}

enum DestinationType {
    case nearby
    case country
}

// MARK: - View Model
class SearchViewModel: ObservableObject {
    @Published var searchText = ""
    @Published var checkInDate = Date()
    @Published var checkOutDate = Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date()
    @Published var guestCount = 1
    @Published var showDatePicker = false
    @Published var showGuestPicker = false
    @Published var nearbyDestinations: [SearchDestination] = []
    @Published var recommendations: [SearchDestination] = []
    
    init() {
        loadDestinations()
    }
    
    private func loadDestinations() {
        // Nearby
        nearbyDestinations = [
            SearchDestination(
                name: "Nearby",
                country: "",
                stayCount: "100+ Stays",
                image: "location",
                type: .nearby
            )
        ]
        
        // Recommendations
        recommendations = [
            SearchDestination(
                name: "Indonesia",
                country: "",
                stayCount: "100+ Stays",
                image: "indonesia",
                type: .country
            ),
            SearchDestination(
                name: "Malaysia",
                country: "",
                stayCount: "100+ Stays",
                image: "malaysia",
                type: .country
            ),
            SearchDestination(
                name: "Singapore",
                country: "",
                stayCount: "100+ Stays",
                image: "singapore",
                type: .country
            )
        ]
    }
    
    var formattedCheckInDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dMMM, yyyy"
        return formatter.string(from: checkInDate)
    }
    
    var formattedCheckOutDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dMMM, yyyy"
        return formatter.string(from: checkOutDate)
    }
    
    var guestText: String {
        return guestCount == 1 ? "1guest" : "\(guestCount)guests"
    }
    
    var nightCount: Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: checkInDate, to: checkOutDate)
        return components.day ?? 1
    }
}

// MARK: - Main Search View
struct SearchView: View {
    @StateObject private var viewModel = SearchViewModel()
    @Environment(\.dismiss) var dismiss
    @FocusState private var isSearchFocused: Bool
    
    var body: some View {
        ZStack {
            // Background
            Color(UIColor.systemBackground)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                SearchHeader(
                    searchText: $viewModel.searchText,
                    isSearchFocused: _isSearchFocused,
                    onBack: { dismiss() }
                )
                
                // Date and Guest Selection
                DateGuestSelector(
                    checkInDate: viewModel.formattedCheckInDate,
                    checkOutDate: viewModel.formattedCheckOutDate,
                    nightCount: viewModel.nightCount,
                    guestText: viewModel.guestText,
                    onCheckInTap: { viewModel.showDatePicker = true },
                    onCheckOutTap: { viewModel.showDatePicker = true },
                    onGuestTap: { viewModel.showGuestPicker = true }
                )
                
                Divider()
                    .background(Color.gray.opacity(0.3))
                
                // Destinations List
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        // Nearby
                        VStack(alignment: .leading, spacing: 0) {
                            ForEach(viewModel.nearbyDestinations) { destination in
                                DestinationRow(destination: destination)
                            }
                        }
                        
                        // Recommendations
                        VStack(alignment: .leading, spacing: 0) {
                            Text("Recommendation")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(.white)
                                .padding(.horizontal)
                                .padding(.bottom, 16)
                            
                            ForEach(viewModel.recommendations) { destination in
                                DestinationRow(destination: destination)
                            }
                        }
                    }
                    .padding(.vertical, 24)
                }
                
                // Keyboard (shown when search is focused)
                if isSearchFocused {
                    KeyboardView()
                        .transition(.move(edge: .bottom))
                }
            }
        }
        .navigationBarHidden(true)
        .preferredColorScheme(.dark)
        .sheet(isPresented: $viewModel.showDatePicker) {
            DatePickerSheet(
                checkInDate: $viewModel.checkInDate,
                checkOutDate: $viewModel.checkOutDate
            )
        }
        .sheet(isPresented: $viewModel.showGuestPicker) {
            GuestPickerSheet(guestCount: $viewModel.guestCount)
        }
    }
}

// MARK: - Search Header
struct SearchHeader: View {
    @Binding var searchText: String
    @FocusState var isSearchFocused: Bool
    let onBack: () -> Void
    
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
            .foregroundColor(.white)
            .padding(.horizontal)
            .padding(.top, 10)
            
            // Search Bar
            HStack(spacing: 12) {
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 20))
                        .foregroundColor(.white)
                }
                
                HStack {
                    TextField("", text: $searchText)
                        .placeholder(when: searchText.isEmpty) {
                            Text("Where are you going?")
                                .foregroundColor(.gray)
                        }
                        .foregroundColor(.white)
                        .font(.system(size: 16))
                        .focused($isSearchFocused)
                    
                    Spacer()
                    
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 18))
                        .foregroundColor(.gray)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Color.gray.opacity(0.2))
                .cornerRadius(25)
            }
            .padding(.horizontal)
            .padding(.vertical, 16)
        }
    }
}

// MARK: - Date Guest Selector
struct DateGuestSelector: View {
    let checkInDate: String
    let checkOutDate: String
    let nightCount: Int
    let guestText: String
    let onCheckInTap: () -> Void
    let onCheckOutTap: () -> Void
    let onGuestTap: () -> Void
    
    var body: some View {
        HStack(spacing: 20) {
            // Tonight/Check-in
            VStack(alignment: .leading, spacing: 4) {
                Text("Tonight")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                
                Button(action: onCheckInTap) {
                    Text(checkInDate)
                        .font(.system(size: 16))
                        .foregroundColor(.blue)
                }
            }
            
            // Night Count Badge
            Text("\(nightCount)N")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.white)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.gray)
                .cornerRadius(4)
            
            // Tomorrow/Check-out
            VStack(alignment: .leading, spacing: 4) {
                Text("Tomorrow")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                
                Button(action: onCheckOutTap) {
                    Text(checkOutDate)
                        .font(.system(size: 16))
                        .foregroundColor(.blue)
                }
            }
            
            Divider()
                .frame(width: 1, height: 40)
                .background(Color.gray.opacity(0.3))
            
            // Guest
            VStack(alignment: .leading, spacing: 4) {
                Text("Guest")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                
                Button(action: onGuestTap) {
                    Text(guestText)
                        .font(.system(size: 16))
                        .foregroundColor(.blue)
                }
            }
            
            Spacer()
        }
        .padding(.horizontal)
        .padding(.vertical, 16)
    }
}

// MARK: - Destination Row
struct DestinationRow: View {
    let destination: SearchDestination
    
    var body: some View {
        Button(action: {}) {
            HStack(spacing: 16) {
                // Icon/Image
                if destination.type == .nearby {
                    ZStack {
                        Circle()
                            .fill(Color.orange)
                            .frame(width: 50, height: 50)
                        
                        Image(systemName: "location.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.white)
                    }
                } else {
                    // Country image placeholder
                    Rectangle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    destination.name == "Indonesia" ? Color.red.opacity(0.6) :
                                    destination.name == "Malaysia" ? Color.blue.opacity(0.6) :
                                    Color.green.opacity(0.6),
                                    destination.name == "Indonesia" ? Color.orange.opacity(0.6) :
                                    destination.name == "Malaysia" ? Color.purple.opacity(0.6) :
                                    Color.yellow.opacity(0.6)
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 50, height: 50)
                        .cornerRadius(8)
                        .overlay(
                            Image(systemName: destination.name == "Indonesia" ? "building.columns" :
                                           destination.name == "Malaysia" ? "building.2.crop.circle" :
                                           "leaf.fill")
                                .font(.system(size: 24))
                                .foregroundColor(.white.opacity(0.8))
                        )
                }
                
                // Text
                VStack(alignment: .leading, spacing: 4) {
                    Text(destination.name)
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.white)
                    
                    Text(destination.stayCount)
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                // Chevron
                Image(systemName: "chevron.right")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Keyboard View
struct KeyboardView: View {
    let keys = [
        ["Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P"],
        ["A", "S", "D", "F", "G", "H", "J", "K", "L"],
        ["shift", "Z", "X", "C", "V", "B", "N", "M", "delete"],
        ["123", "emoji", "space", "Go"]
    ]
    
    var body: some View {
        VStack(spacing: 8) {
            // Keys
            ForEach(0..<3, id: \.self) { row in
                HStack(spacing: 6) {
                    ForEach(keys[row], id: \.self) { key in
                        KeyButton(key: key)
                    }
                }
            }
            
            // Bottom row
            HStack(spacing: 6) {
                KeyButton(key: "123", width: 80)
                KeyButton(key: "😊", width: 50)
                KeyButton(key: "space", width: .infinity)
                KeyButton(key: "Go", width: 80)
            }
            
            // Home indicator
            Capsule()
                .fill(Color.white)
                .frame(width: 134, height: 5)
                .padding(.top, 8)
                .padding(.bottom, 8)
        }
        .padding(.horizontal, 4)
        .padding(.top, 8)
        .background(Color.gray.opacity(0.2))
    }
}

// MARK: - Key Button
struct KeyButton: View {
    let key: String
    var width: CGFloat? = nil
    
    var displayText: String {
        switch key {
        case "shift":
            return "⇧"
        case "delete":
            return "⌫"
        case "emoji":
            return "😊"
        case "space":
            return "space"
        default:
            return key
        }
    }
    
    var body: some View {
        Button(action: {}) {
            Text(displayText)
                .font(.system(size: key == "space" ? 14 : 18))
                .foregroundColor(.white)
                .frame(maxWidth: width ?? 32, maxHeight: .infinity)
                .frame(height: 42)
                .background(
                    key == "shift" || key == "delete" ?
                    Color.gray.opacity(0.4) :
                    Color.gray.opacity(0.3)
                )
                .cornerRadius(5)
        }
    }
}

// MARK: - Date Picker Sheet
struct DatePickerSheet: View {
    @Binding var checkInDate: Date
    @Binding var checkOutDate: Date
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                DatePicker("Check-in", selection: $checkInDate, displayedComponents: .date)
                    .datePickerStyle(GraphicalDatePickerStyle())
                    .padding()
                
                DatePicker("Check-out", selection: $checkOutDate, displayedComponents: .date)
                    .datePickerStyle(CompactDatePickerStyle())
                    .padding()
                
                Spacer()
            }
            .navigationTitle("Select Dates")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

// MARK: - Guest Picker Sheet
struct GuestPickerSheet: View {
    @Binding var guestCount: Int
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                HStack {
                    Text("Number of Guests")
                        .font(.headline)
                    
                    Spacer()
                    
                    HStack(spacing: 20) {
                        Button(action: { if guestCount > 1 { guestCount -= 1 } }) {
                            Image(systemName: "minus.circle.fill")
                                .font(.system(size: 30))
                                .foregroundColor(guestCount > 1 ? .blue : .gray)
                        }
                        .disabled(guestCount <= 1)
                        
                        Text("\(guestCount)")
                            .font(.system(size: 24, weight: .semibold))
                            .frame(width: 50)
                        
                        Button(action: { guestCount += 1 }) {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 30))
                                .foregroundColor(.blue)
                        }
                    }
                }
                .padding()
                
                Spacer()
            }
            .navigationTitle("Guests")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}


// MARK: - Preview
struct SearchView_Previews: PreviewProvider {
    static var previews: some View {
        SearchView()
    }
}

// MARK: - App Entry Point
struct SearchApp: App {
    var body: some Scene {
        WindowGroup {
            SearchView()
        }
    }
}
