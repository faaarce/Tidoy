//
//  NotificationView.swift
//  TidoyDemo
//
//  Created by yoga arie on 10/06/25.
//

import SwiftUI

// MARK: - Data Models
struct Notification: Identifiable {
    let id = UUID()
    let type: NotificationType
    let title: String
    let message: String
    let date: String
    let image: String?
    let isRead: Bool
}

enum NotificationType {
    case booking
    case offer
    case review
    case system
    
    var icon: String {
        switch self {
        case .booking:
            return "calendar.badge.checkmark"
        case .offer:
            return "tag.fill"
        case .review:
            return "star.fill"
        case .system:
            return "bell.fill"
        }
    }
    
    var iconColor: Color {
        switch self {
        case .booking:
            return .blue
        case .offer:
            return .orange
        case .review:
            return .yellow
        case .system:
            return .gray
        }
    }
}

// MARK: - View Model
class NotificationViewModel: ObservableObject {
    @Published var notifications: [Notification] = []
    @Published var unreadCount: Int = 0
    
    init() {
        loadNotifications()
        updateUnreadCount()
    }
    
    private func loadNotifications() {
        notifications = [
            Notification(
                type: .booking,
                title: "Booking Confirmation",
                message: "Your booking at [Hotel Name] is confirmed! Check-in details inside.",
                date: "4/4/24",
                image: "villa_night",
                isRead: false
            ),
            Notification(
                type: .offer,
                title: "🎊 Special Offer",
                message: "Hi, we have good news for you! Get 50% off all products in our store. This promo...",
                date: "4/4/24",
                image: "flamingo_pool",
                isRead: false
            ),
            Notification(
                type: .review,
                title: "Review Request",
                message: "How was your stay? Share your feedback and help us improve!",
                date: "4/4/24",
                image: nil,
                isRead: true
            )
        ]
    }
    
    private func updateUnreadCount() {
        unreadCount = notifications.filter { !$0.isRead }.count
    }
    
    func markAsRead(_ notification: Notification) {
        if let index = notifications.firstIndex(where: { $0.id == notification.id }) {
            notifications[index] = Notification(
                type: notification.type,
                title: notification.title,
                message: notification.message,
                date: notification.date,
                image: notification.image,
                isRead: true
            )
            updateUnreadCount()
        }
    }
    
    func markAllAsRead() {
        notifications = notifications.map { notification in
            Notification(
                type: notification.type,
                title: notification.title,
                message: notification.message,
                date: notification.date,
                image: notification.image,
                isRead: true
            )
        }
        updateUnreadCount()
    }
    
    func deleteNotification(_ notification: Notification) {
        notifications.removeAll { $0.id == notification.id }
        updateUnreadCount()
    }
}

// MARK: - Main Notification View
struct NotificationView: View {
    @StateObject private var viewModel = NotificationViewModel()
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            // Background
            Color(UIColor.systemBackground)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                NotificationHeader(
                    onBack: { dismiss() },
                    unreadCount: viewModel.unreadCount,
                    onMarkAllRead: viewModel.markAllAsRead
                )
                
                // Notifications List
                if viewModel.notifications.isEmpty {
                    EmptyNotificationView()
                } else {
                    ScrollView {
                        VStack(spacing: 12) {
                            ForEach(viewModel.notifications) { notification in
                                NotificationCard(
                                    notification: notification,
                                    onTap: {
                                        viewModel.markAsRead(notification)
                                        // Handle notification tap
                                    },
                                    onDelete: {
                                        viewModel.deleteNotification(notification)
                                    }
                                )
                            }
                        }
                        .padding()
                        .padding(.bottom, 40)
                    }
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

// MARK: - Notification Header
struct NotificationHeader: View {
    let onBack: () -> Void
    let unreadCount: Int
    let onMarkAllRead: () -> Void
    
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
            
            // Navigation Bar
            HStack {
                // Back Button
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 20))
                        .foregroundColor(.white)
                }
                
                Spacer()
                
                Text("Notification")
                    .font(.system(size: 17, weight: .regular))
                    .foregroundColor(.white)
                
                Spacer()
                
                // Mark All Read Button
                if unreadCount > 0 {
                    Button(action: onMarkAllRead) {
                        Image(systemName: "checkmark.circle")
                            .font(.system(size: 20))
                            .foregroundColor(.white)
                    }
                } else {
                    Color.clear
                        .frame(width: 20)
                }
            }
            .padding(.horizontal)
            .padding(.top, 20)
            .padding(.bottom, 16)
        }
    }
}

// MARK: - Notification Card
struct NotificationCard: View {
    let notification: Notification
    let onTap: () -> Void
    let onDelete: () -> Void
    
    @State private var offset: CGFloat = 0
    @State private var isSwiped = false
    
    var body: some View {
        ZStack(alignment: .trailing) {
            // Delete Button Background
            HStack {
                Spacer()
                
                Button(action: {
                    withAnimation(.spring()) {
                        offset = -UIScreen.main.bounds.width
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        onDelete()
                    }
                }) {
                    VStack {
                        Image(systemName: "trash.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.white)
                        
                        Text("Delete")
                            .font(.system(size: 12))
                            .foregroundColor(.white)
                    }
                    .frame(width: 80)
                    .frame(maxHeight: .infinity)
                    .background(Color.red)
                }
            }
            .frame(height: 120)
            .cornerRadius(16)
            
            // Main Card Content
            Button(action: onTap) {
                HStack(spacing: 16) {
                    // Image or Icon
                    if let image = notification.image {
                        // Property/Offer Image
                        Rectangle()
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        notification.type == .offer ? Color.cyan.opacity(0.6) : Color.blue.opacity(0.6),
                                        notification.type == .offer ? Color.pink.opacity(0.6) : Color.purple.opacity(0.6)
                                    ]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 80, height: 80)
                            .cornerRadius(12)
                            .overlay(
                                Group {
                                    if notification.type == .offer {
                                        Image(systemName: "gift.fill")
                                            .font(.system(size: 30))
                                            .foregroundColor(.white.opacity(0.7))
                                    } else {
                                        Image(systemName: "house.lodge.fill")
                                            .font(.system(size: 30))
                                            .foregroundColor(.white.opacity(0.7))
                                    }
                                }
                            )
                    } else {
                        // System Icon
                        ZStack {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.gray.opacity(0.3))
                                .frame(width: 80, height: 80)
                            
                            Image(systemName: "message.fill")
                                .font(.system(size: 30))
                                .foregroundColor(.white)
                        }
                    }
                    
                    // Content
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(notification.title)
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                            
                            Spacer()
                            
                            Text(notification.date)
                                .font(.system(size: 12))
                                .foregroundColor(.gray)
                        }
                        
                        Text(notification.message)
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                        
                        Spacer()
                    }
                    
                    // Unread Indicator
                    if !notification.isRead {
                        Circle()
                            .fill(Color.blue)
                            .frame(width: 8, height: 8)
                    }
                }
                .padding(16)
                .frame(height: 120)
                .background(Color.gray.opacity(0.15))
                .cornerRadius(16)
            }
            .buttonStyle(PlainButtonStyle())
            .offset(x: offset)
            .gesture(
                DragGesture()
                    .onChanged { value in
                        if value.translation.width < 0 {
                            offset = value.translation.width
                        }
                    }
                    .onEnded { value in
                        if value.translation.width < -50 {
                            withAnimation(.spring()) {
                                offset = -80
                                isSwiped = true
                            }
                        } else {
                            withAnimation(.spring()) {
                                offset = 0
                                isSwiped = false
                            }
                        }
                    }
            )
        }
    }
}

// MARK: - Empty State View
struct EmptyNotificationView: View {
    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Image(systemName: "bell.slash")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("No Notifications")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.white)
            
            Text("You're all caught up! Check back later for updates.")
                .font(.system(size: 14))
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Spacer()
        }
    }
}

// MARK: - Preview
struct NotificationView_Previews: PreviewProvider {
    static var previews: some View {
        NotificationView()
    }
}

// MARK: - App Entry Point
struct NotificationApp: App {
    var body: some Scene {
        WindowGroup {
            NotificationView()
        }
    }
}
