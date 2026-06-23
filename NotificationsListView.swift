//
//  NotificationsListView.swift
//  Business Dashboard
//
//  Notifications and alerts view
//

import SwiftUI

struct NotificationsListView: View {
    @ObservedObject var authService: AuthService
    @State private var notifications: [Notification] = []
    @State private var isLoading = true
    @State private var errorMessage: String?
    
    @State private var apiService: APIService?
    
    var body: some View {
        List {
            if isLoading {
                HStack {
                    Spacer()
                    ProgressView()
                    Spacer()
                }
                .padding()
            } else if let errorMessage = errorMessage {
                VStack(spacing: 12) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.largeTitle)
                        .foregroundColor(.red)
                    Text("Error")
                        .font(.headline)
                    Text(errorMessage)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                    Button("Retry") {
                        Task {
                            await fetchNotifications()
                        }
                    }
                    .buttonStyle(.bordered)
                }
                .padding()
            } else if notifications.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "bell.slash")
                        .font(.largeTitle)
                        .foregroundColor(.secondary)
                    Text("No Notifications")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    Text("You're all caught up!")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding()
            } else {
                ForEach(notifications) { notification in
                    NotificationRowView(notification: notification)
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Notifications")
        .navigationBarTitleDisplayMode(.large)
        .task {
            await fetchNotifications()
        }
        .refreshable {
            await fetchNotifications()
        }
    }
    
    @MainActor
    private func fetchNotifications() async {
        if apiService == nil {
            apiService = APIService(authService: authService)
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let response = try await apiService!.fetch(endpoint: "notifications", responseType: NotificationListResponse.self)
            notifications = response.notifications
            isLoading = false
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
        }
    }
}

struct NotificationRowView: View {
    let notification: Notification
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Icon
            ZStack {
                Circle()
                    .fill(notification.severityColor.opacity(0.15))
                    .frame(width: 40, height: 40)
                Image(systemName: notification.icon)
                    .foregroundColor(notification.severityColor)
                    .font(.system(size: 18))
            }
            
            // Content
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(notification.title)
                        .font(.headline)
                        .foregroundColor(.primary)
                    Spacer()
                    // Severity badge
                    HStack(spacing: 4) {
                        Circle()
                            .fill(notification.severityColor)
                            .frame(width: 6, height: 6)
                        Text(notification.severity.capitalized)
                            .font(.caption2)
                            .fontWeight(.medium)
                    }
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(notification.severityColor.opacity(0.15))
                    .foregroundColor(notification.severityColor)
                    .cornerRadius(4)
                }
                
                Text(notification.message)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
                
                // Time
                if let date = parseDate(notification.created_at) {
                    Text(formatDate(date))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
    }
    
    private func parseDate(_ dateString: String) -> Date? {
        let formatter = ISO8601DateFormatter()
        return formatter.date(from: dateString)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

