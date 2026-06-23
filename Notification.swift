//
//  Notification.swift
//  Business Dashboard
//
//  Model for notifications/alerts from API
//

import Foundation
import SwiftUI

struct Notification: Codable, Identifiable {
    let id: String
    let type: String
    let title: String
    let message: String
    let severity: String
    let action_url: String
    let created_at: String
    
    var severityColor: Color {
        switch severity {
        case "high":
            return .red
        case "medium":
            return .orange
        case "low":
            return .blue
        default:
            return .gray
        }
    }
    
    var icon: String {
        switch type {
        case "invoice_overdue":
            return "exclamationmark.triangle.fill"
        case "domain_due_soon", "domain_overdue":
            return "globe"
        case "hosting_due_soon", "hosting_overdue":
            return "server.rack"
        default:
            return "bell.fill"
        }
    }
}

struct NotificationListResponse: Codable {
    let notifications: [Notification]
    let unread_count: Int
}

