import SwiftUI

// MARK: - View Model
class CalendarPickerViewModel: ObservableObject {
    @Published var selectedTab: DateSelectionTab = .checkOut  // Changed to .checkOut
    @Published var checkInDate: Date? = Calendar.current.date(from: DateComponents(year: 2024, month: 3, day: 31))
    @Published var checkOutDate: Date? = Calendar.current.date(from: DateComponents(year: 2024, month: 4, day: 1))
    @Published var guestCount = 1
    @Published var currentMonth = Date()
    
    enum DateSelectionTab {
        case checkIn
        case checkOut
        case guest
    }
    
    var calendar = Calendar.current
    
    init() {
        // Set to March 2024 for the example
        if let march2024 = calendar.date(from: DateComponents(year: 2024, month: 3, day: 1)) {
            currentMonth = march2024
        }
    }
    
    var formattedCheckIn: String {
        guard let checkInDate = checkInDate else { return "Select date" }
        let formatter = DateFormatter()
        formatter.dateFormat = "dMMM, yyyy"
        return formatter.string(from: checkInDate)
    }
    
    var formattedCheckOut: String {
        guard let checkOutDate = checkOutDate else { return "Select date" }
        let formatter = DateFormatter()
        formatter.dateFormat = "dMMM, yyyy"
        return formatter.string(from: checkOutDate)
    }
    
    var guestText: String {
        return guestCount == 1 ? "1guest" : "\(guestCount)guests"
    }
    
    func selectDate(_ date: Date) {
        switch selectedTab {
        case .checkIn:
            checkInDate = date
            // Automatically move to checkout selection
            selectedTab = .checkOut
            // Ensure checkout is after checkin
            if let checkOut = checkOutDate, checkOut <= date {
                checkOutDate = calendar.date(byAdding: .day, value: 1, to: date)
            }
        case .checkOut:
            if let checkIn = checkInDate, date > checkIn {
                checkOutDate = date
            }
        case .guest:
            break
        }
    }
    
    func clearDates() {
        checkInDate = nil
        checkOutDate = nil
        selectedTab = .checkIn
    }
    
    func isDateSelected(_ date: Date) -> Bool {
        let calendar = Calendar.current
        
        // When on checkout tab, show both check-in and checkout dates as selected
        if selectedTab == .checkOut {
            if let checkIn = checkInDate,
               calendar.isDate(date, inSameDayAs: checkIn) {
                return true
            }
            
            if let checkOut = checkOutDate,
               calendar.isDate(date, inSameDayAs: checkOut) {
                return true
            }
        } else if selectedTab == .checkIn {
            // When on check-in tab, only show check-in date as selected
            if let checkIn = checkInDate,
               calendar.isDate(date, inSameDayAs: checkIn) {
                return true
            }
        }
        
        return false
    }
    
    func isDateInRange(_ date: Date) -> Bool {
        // Only show range highlighting when checkout tab is selected
        guard selectedTab == .checkOut,
              let checkIn = checkInDate,
              let checkOut = checkOutDate else { return false }
        
        return date > checkIn && date < checkOut
    }
    
    func isDateDisabled(_ date: Date) -> Bool {
        // Disable past dates
        let today = Date()
        return date < calendar.startOfDay(for: today)
    }
}

// MARK: - Main Calendar Picker View
struct CalendarPickerView: View {
    @StateObject private var viewModel = CalendarPickerViewModel()
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            // Dark background
            Color(UIColor.systemBackground)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Tab Selection
                DateTabSelector(
                    selectedTab: $viewModel.selectedTab,
                    checkInDate: viewModel.formattedCheckIn,
                    checkOutDate: viewModel.formattedCheckOut,
                    guestText: viewModel.guestText
                )
                .padding(.horizontal)
                .padding(.top, 60)  // Account for status bar
                .padding(.bottom, 20)
                
                // Content based on selected tab
                if viewModel.selectedTab == .guest {
                    GuestSelectionView(guestCount: $viewModel.guestCount)
                        .transition(.opacity)
                } else {
                    ScrollView {
                        VStack(spacing: 40) {
                            // Current Month (March 2024)
                            CalendarMonthView(
                                month: viewModel.currentMonth,
                                viewModel: viewModel
                            )
                            
                            // Next Month (April 2024)
                            if let nextMonth = viewModel.calendar.date(byAdding: .month, value: 1, to: viewModel.currentMonth) {
                                CalendarMonthView(
                                    month: nextMonth,
                                    viewModel: viewModel
                                )
                            }
                        }
                        .padding(.horizontal, 20)  // Reduced padding
                        .padding(.bottom, 100)
                    }
                }
                
                Spacer()
                
                // Bottom Buttons
                CalendarBottomButtons(
                    onClear: viewModel.clearDates,
                    onDone: { dismiss() }
                )
            }
        }
        .preferredColorScheme(.dark)
    }
}

// MARK: - Calendar Header
struct CalendarHeader: View {
    let onClose: () -> Void
    
    var body: some View {
        HStack {
            Text("When's your trip?")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.white)
            
            Spacer()
            
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 20))
                    .foregroundColor(.white)
                    .frame(width: 30, height: 30)
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 24)
        .padding(.bottom, 20)
    }
}

// MARK: - Date Tab Selector
struct DateTabSelector: View {
    @Binding var selectedTab: CalendarPickerViewModel.DateSelectionTab
    let checkInDate: String
    let checkOutDate: String
    let guestText: String
    
    var body: some View {
        HStack(spacing: 0) {
            // Check-in Tab
            DateTab(
                title: "Check-in",
                value: checkInDate,
                isSelected: selectedTab == .checkIn,
                position: .left
            ) {
                selectedTab = .checkIn
            }
            
            // Checkout Tab
            DateTab(
                title: "Checkout",
                value: checkOutDate,
                isSelected: selectedTab == .checkOut,
                position: .middle
            ) {
                selectedTab = .checkOut
            }
            
            // Guest Tab
            DateTab(
                title: "Guest",
                value: guestText,
                isSelected: selectedTab == .guest,
                position: .right
            ) {
                selectedTab = .guest
            }
        }
        .background(Color.gray.opacity(0.3))
        .cornerRadius(12)
    }
}

// MARK: - Date Tab
struct DateTab: View {
    enum Position {
        case left, middle, right
        
        var corners: UIRectCorner {
            switch self {
            case .left:
                return [.topLeft, .bottomLeft]
            case .middle:
                return []
            case .right:
                return [.topRight, .bottomRight]
            }
        }
    }
    
    let title: String
    let value: String
    let isSelected: Bool
    let position: Position
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 14))
                    .foregroundColor(isSelected ? .black : .gray)
                
                Text(value)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(isSelected ? .black : .white)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                Group {
                    if isSelected {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.white)
                    } else {
                        Color.clear
                    }
                }
            )
        }
    }
}

// MARK: - Calendar Month View
struct CalendarMonthView: View {
    let month: Date
    let viewModel: CalendarPickerViewModel
    
    var monthYearString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: month)
    }
    
    var body: some View {
        VStack(spacing: 16) {
            // Month Header - Left aligned
            Text(monthYearString)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            // Days of week
            HStack {
                ForEach(["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"], id: \.self) { day in
                    Text(day)
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                        .frame(maxWidth: .infinity)
                }
            }
            
            // Calendar Grid
            CalendarGrid(month: month, viewModel: viewModel)
        }
    }
}

// MARK: - Calendar Grid
struct CalendarGrid: View {
    let month: Date
    let viewModel: CalendarPickerViewModel
    
    var days: [Date?] {
        guard let monthInterval = viewModel.calendar.dateInterval(of: .month, for: month),
              let firstWeek = viewModel.calendar.dateInterval(of: .weekOfMonth, for: monthInterval.start)
        else { return [] }
        
        var days: [Date?] = []
        var currentDate = firstWeek.start
        
        // Add days
        while currentDate < monthInterval.end || days.count % 7 != 0 {
            if currentDate >= monthInterval.start && currentDate < monthInterval.end {
                days.append(currentDate)
            } else {
                days.append(nil)
            }
            currentDate = viewModel.calendar.date(byAdding: .day, value: 1, to: currentDate)!
        }
        
        return days
    }
    
    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: 7), spacing: 16) {
            ForEach(Array(days.enumerated()), id: \.offset) { _, date in
                if let date = date {
                    CalendarDayView(
                        date: date,
                        isSelected: viewModel.isDateSelected(date),
                        isInRange: viewModel.isDateInRange(date),
                        isDisabled: viewModel.isDateDisabled(date),
                        isCheckIn: viewModel.checkInDate.map { viewModel.calendar.isDate(date, inSameDayAs: $0) } ?? false,
                        isCheckOut: viewModel.checkOutDate.map { viewModel.calendar.isDate(date, inSameDayAs: $0) } ?? false
                    ) {
                        viewModel.selectDate(date)
                    }
                } else {
                    Color.clear
                        .frame(height: 40)
                }
            }
        }
    }
}

// MARK: - Calendar Day View
struct CalendarDayView: View {
    let date: Date
    let isSelected: Bool
    let isInRange: Bool
    let isDisabled: Bool
    let isCheckIn: Bool
    let isCheckOut: Bool
    let action: () -> Void
    
    var dayNumber: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }
    
    var body: some View {
        Button(action: action) {
            ZStack {
                // Range highlight background
                if isInRange {
                    Rectangle()
                        .fill(Color.orange.opacity(0.2))
                        .frame(height: 40)
                }
                
                // Selected date circle
                if isSelected {
                    Circle()
                        .fill(Color.orange)
                        .frame(width: 40, height: 40)
                }
                
                // Day number
                Text(dayNumber)
                    .font(.system(size: 16))
                    .foregroundColor(isDisabled ? .gray.opacity(0.5) : (isSelected ? .white : .white))
            }
            .frame(width: 40, height: 40)
        }
        .disabled(isDisabled)
    }
}

// MARK: - Guest Selection View
struct GuestSelectionView: View {
    @Binding var guestCount: Int
    
    var body: some View {
        VStack(spacing: 40) {
            Text("How many guests?")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.white)
                .padding(.top, 40)
            
            HStack(spacing: 40) {
                Button(action: { if guestCount > 1 { guestCount -= 1 } }) {
                    Image(systemName: "minus.circle.fill")
                        .font(.system(size: 44))
                        .foregroundColor(guestCount > 1 ? .orange : .gray)
                }
                .disabled(guestCount <= 1)
                
                Text("\(guestCount)")
                    .font(.system(size: 48, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 80)
                
                Button(action: { guestCount += 1 }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 44))
                        .foregroundColor(.orange)
                }
            }
            
            Spacer()
        }
    }
}

// MARK: - Bottom Buttons
struct CalendarBottomButtons: View {
    let onClear: () -> Void
    let onDone: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 16) {
                Button(action: onClear) {
                    Text("Clear")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(
                            RoundedRectangle(cornerRadius: 25)
                                .stroke(Color.gray, lineWidth: 1)
                        )
                }
                
                Button(action: onDone) {
                    Text("Done")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.orange)
                        .cornerRadius(25)
                }
            }
            .padding(.horizontal, 24)
            
            // Home Indicator
            Capsule()
                .fill(Color.white)
                .frame(width: 134, height: 5)
                .padding(.bottom, 8)
        }
    }
}



// MARK: - Preview
struct CalendarPickerView_Previews: PreviewProvider {
    static var previews: some View {
        CalendarPickerView()
    }
}

// MARK: - App Entry Point
struct CalendarPickerApp: App {
    var body: some Scene {
        WindowGroup {
            CalendarPickerView()
        }
    }
}
