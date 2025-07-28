import SwiftUI

// MARK: - Data Models
struct Booking: Identifiable {
    let id = UUID()
    let propertyName: String
    let location: String
    let checkInDate: Date
    let checkOutDate: Date
    let image: String
    let status: BookingStatus
    let price: Double
    let propertyType: String
}

enum BookingStatus {
    case paid
    case pending
    case completed
    case cancelled
}

// MARK: - View Model
class StayViewModel: ObservableObject {
    @Published var selectedSegment = 0 // 0: On Going, 1: History
    @Published var ongoingBookings: [Booking] = []
    @Published var historyBookings: [Booking] = []
    
    init() {
        loadSampleData()
    }
    
    private func loadSampleData() {
        // Create date formatter
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd MMM, yyyy"
        
        // Sample ongoing bookings
        ongoingBookings = [
            Booking(
                propertyName: "Villa Family Resort Dago Pakar",
                location: "Dago Pakar, Bandung",
                checkInDate: dateFormatter.date(from: "30 Mar, 2024") ?? Date(),
                checkOutDate: dateFormatter.date(from: "01 Apr, 2024") ?? Date(),
                image: "villa_night",
                status: .paid,
                price: 456,
                propertyType: "Villa"
            ),
            Booking(
                propertyName: "Modern Beach House",
                location: "Seminyak, Bali",
                checkInDate: dateFormatter.date(from: "15 Apr, 2024") ?? Date(),
                checkOutDate: dateFormatter.date(from: "20 Apr, 2024") ?? Date(),
                image: "beach_house",
                status: .paid,
                price: 650,
                propertyType: "House"
            )
        ]
        
        // Sample history bookings
        historyBookings = [
            Booking(
                propertyName: "Villa Family Resort Dago Pakar",
                location: "Dago Pakar, Bandung",
                checkInDate: dateFormatter.date(from: "20 Feb, 2024") ?? Date(),
                checkOutDate: dateFormatter.date(from: "25 Feb, 2024") ?? Date(),
                image: "villa_completed",
                status: .completed,
                price: 456,
                propertyType: "Villa"
            ),
            Booking(
                propertyName: "Lembang House",
                location: "Dago Pakar, Bandung",
                checkInDate: dateFormatter.date(from: "01 Jan, 2024") ?? Date(),
                checkOutDate: dateFormatter.date(from: "05 Jan, 2024") ?? Date(),
                image: "house_expired",
                status: .cancelled,
                price: 380,
                propertyType: "House"
            )
        ]
    }
    
    var currentBookings: [Booking] {
        selectedSegment == 0 ? ongoingBookings : historyBookings
    }
}

// MARK: - Main Stay View
struct StayView: View {
    @StateObject private var viewModel = StayViewModel()
    @State private var selectedTab = 2 // Stay tab is selected
    
  var body: some View {
         ZStack {
             // Dark background
             Color(UIColor.systemBackground)
                 .ignoresSafeArea()
             
             VStack(spacing: 0) {
                 // Bookings List - removed the segmented control from here
                 ScrollView {
                     VStack(spacing: 16) {
                         ForEach(viewModel.currentBookings) { booking in
                             BookingCard(booking: booking)
                         }
                     }
                     .padding()
                     .padding(.bottom, 100) // Space for tab bar
                 }
                 .scrollIndicators(.hidden)
             }
         }
         .preferredColorScheme(.dark) // Force dark mode
         // Add navigation bar modifiers to include the segmented control
         .navigationBarTitleDisplayMode(.inline)
         .toolbar {
             // Add the segmented control as the principal toolbar item
             ToolbarItem(placement: .principal) {
                 NavigationSegmentedControl(selectedSegment: $viewModel.selectedSegment)
             }
             
         }
     }
}

// MARK: - Navigation Segmented Control (Optimized for Navigation Bar)
struct NavigationSegmentedControl: View {
    @Binding var selectedSegment: Int
    
    var body: some View {
        // Use Picker for a more native navigation bar appearance
        Picker("", selection: $selectedSegment) {
            Text("On Going").tag(0)
            Text("History").tag(1)
        }
        .pickerStyle(SegmentedPickerStyle())
        .frame(width: 200) // Constrain width for better appearance in nav bar
    }
}


// MARK: - Navigation Bar
struct StayNavigationBar: View {
    var body: some View {
        HStack {
            Text("9:41")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)
            
            Spacer()
            
            // Status icons
            HStack(spacing: 5) {
                Image(systemName: "wifi")
                Image(systemName: "battery.100")
            }
            .font(.system(size: 15))
            .foregroundColor(.white)
        }
        .padding(.horizontal)
        .padding(.top, 50) // Account for status bar
        .padding(.bottom, 10)
    }
}

// MARK: - Segmented Control
struct SegmentedControl: View {
    @Binding var selectedSegment: Int
    
    var body: some View {
        HStack(spacing: 0) {
            // On Going
            Button(action: { selectedSegment = 0 }) {
                Text("On Going")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(selectedSegment == 0 ? .black : .white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        Capsule()
                            .fill(selectedSegment == 0 ? Color.white : Color.clear)
                    )
            }
            
            // History
            Button(action: { selectedSegment = 1 }) {
                Text("History")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(selectedSegment == 1 ? .black : .white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        Capsule()
                            .fill(selectedSegment == 1 ? Color.white : Color.clear)
                    )
            }
        }
        .padding(4)
        .background(
            Capsule()
                .fill(Color.gray.opacity(0.3))
        )
    }
}

// MARK: - Booking Card
struct BookingCard: View {
    let booking: Booking
    @State private var showingCancelAlert = false
    
    var body: some View {
        if booking.status == .paid || booking.status == .pending {
            // Ongoing booking layout
            OngoingBookingCard(booking: booking, showingCancelAlert: $showingCancelAlert)
        } else {
            // History booking layout
            HistoryBookingCard(booking: booking)
        }
    }
}

// MARK: - Ongoing Booking Card
struct OngoingBookingCard: View {
    let booking: Booking
    @Binding var showingCancelAlert: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            // Property Image with Status Badge
            ZStack(alignment: .topTrailing) {
                // Placeholder image with gradient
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
                        // Simulate property image
                        Image(systemName: booking.propertyType == "Villa" ? "house.lodge.fill" : "house.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.white.opacity(0.3))
                    )
                
                // Status Badge
                if booking.status == .paid {
                    Text("Paid")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.black)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 6)
                        .background(Color.green.opacity(0.9))
                        .cornerRadius(20)
                        .padding(16)
                }
            }
            
            // Property Details
            VStack(alignment: .leading, spacing: 12) {
                // Property Name
                Text(booking.propertyName)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
                
                // Location Row
                HStack {
                    HStack(spacing: 6) {
                        Image(systemName: "location.fill")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                        
                        Text(booking.location)
                            .font(.system(size: 16))
                            .foregroundColor(.gray)
                    }
                    
                    Spacer()
                    
                    Button(action: {}) {
                        Text("View location")
                            .font(.system(size: 14))
                            .foregroundColor(.blue)
                    }
                }
                
                // Check-in/Check-out Dates
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Checkin")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                        
                        Text(formatDate(booking.checkInDate))
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.white)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 16))
                        .foregroundColor(.gray)
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Checkout")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                        
                        Text(formatDate(booking.checkOutDate))
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.white)
                    }
                }
                .padding()
                .background(Color.gray.opacity(0.2))
                .cornerRadius(12)
                
                // Action Buttons
                HStack(spacing: 16) {
                    // Cancel Booking Button
                    Button(action: { showingCancelAlert = true }) {
                        Text("Cancel Booking")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.gray, lineWidth: 1)
                            )
                    }
                    
                    // Chat Button
                    Button(action: {}) {
                        Text("Chat")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Color.orange)
                            .cornerRadius(12)
                    }
                }
            }
            .padding()
        }
        .background(Color(UIColor.secondarySystemBackground))
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.2), radius: 10, x: 0, y: 5)
        .alert("Cancel Booking", isPresented: $showingCancelAlert) {
            Button("Cancel", role: .destructive) {
                // Handle cancellation
            }
            Button("Keep Booking", role: .cancel) {}
        } message: {
            Text("Are you sure you want to cancel this booking?")
        }
    }
    
    func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "ddMMM, yyyy"
        return formatter.string(from: date)
    }
}

// MARK: - History Booking Card
struct HistoryBookingCard: View {
    let booking: Booking
    
    var statusColor: Color {
        switch booking.status {
        case .completed:
            return Color.green.opacity(0.9)
        case .cancelled:
            return Color.red.opacity(0.9)
        default:
            return Color.gray
        }
    }
    
    var statusText: String {
        switch booking.status {
        case .completed:
            return "Complete"
        case .cancelled:
            return "Expired"
        default:
            return ""
        }
    }
    
    var actionButtonText: String {
        booking.status == .completed ? "Stay again" : "Reorder"
    }
    
    var body: some View {
        HStack(spacing: 0) {
            // Property Image
            ZStack {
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
                    .frame(width: 120, height: 120)
                    .overlay(
                        Image(systemName: booking.propertyType == "Villa" ? "house.lodge.fill" : "house.fill")
                            .font(.system(size: 30))
                            .foregroundColor(.white.opacity(0.5))
                    )
            }
            .cornerRadius(12, corners: [.topLeft, .bottomLeft])
            
            // Property Details
            VStack(alignment: .leading, spacing: 8) {
                // Status Badge
                HStack {
                    Text(statusText)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(booking.status == .completed ? .black : .white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(statusColor)
                        .cornerRadius(12)
                    
                    Spacer()
                }
                
                // Property Name
                Text(booking.propertyName)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                    .lineLimit(2)
                
                // Location
                Text(booking.location)
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                
                // Rating
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 12))
                        .foregroundColor(.orange)
                    
                    Text("4.8 (21 Review)")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                // Action Button
                Button(action: {}) {
                    Text(actionButtonText)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color.orange)
                        .cornerRadius(12)
                }
            }
            .padding()
            
            Spacer()
        }
        .frame(height: 180)
        .background(Color(UIColor.secondarySystemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.2), radius: 5, x: 0, y: 2)
    }
}

// MARK: - Corner Radius Extension
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(roundedRect: rect, byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius))
        return Path(path.cgPath)
    }
}


// MARK: - Preview
struct StayView_Previews: PreviewProvider {
    static var previews: some View {
        StayView()
    }
}

// MARK: - App Entry Point for Stay Page
struct StayApp: App {
    var body: some Scene {
        WindowGroup {
            StayView()
        }
    }
}
