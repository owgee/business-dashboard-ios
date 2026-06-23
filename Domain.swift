//
//  Domain.swift
//  Business Dashboard
//
//  Model for domain data from API
//

import Foundation
import SwiftUI

struct Domain: Codable, Identifiable {
    let id: Int
    let domain: String
    let renewal_date: String
    let registrar: String?
    let days_until_renewal: Int
    let is_due_soon: Bool
    let is_overdue: Bool
    let uptime: UptimeInfo?
}

struct UptimeInfo: Codable {
    let status: String // 'up', 'down', 'timeout', 'error', 'unknown'
    let response_time: Int? // in milliseconds
    let status_code: Int? // HTTP status code
    let checked_at: String? // ISO 8601 timestamp
    let percentage: Double? // uptime percentage (last 30 days)
    
    var statusColor: Color {
        switch status {
        case "up":
            return .green
        case "down", "error", "timeout":
            return .red
        default:
            return .gray
        }
    }
    
    var statusIcon: String {
        switch status {
        case "up":
            return "checkmark.circle.fill"
        case "down":
            return "xmark.circle.fill"
        case "timeout":
            return "clock.fill"
        case "error":
            return "exclamationmark.triangle.fill"
        default:
            return "questionmark.circle.fill"
        }
    }
    
    var formattedResponseTime: String {
        guard let time = response_time else { return "N/A" }
        if time < 1000 {
            return "\(time)ms"
        } else {
            return String(format: "%.1fs", Double(time) / 1000.0)
        }
    }
    
    var formattedPercentage: String {
        guard let pct = percentage else { return "N/A" }
        return String(format: "%.1f%%", pct)
    }
    
    var lastCheckedText: String {
        guard let checkedAt = checked_at else { return "Never checked" }
        let formatter = ISO8601DateFormatter()
        if let date = formatter.date(from: checkedAt) {
            let relativeFormatter = RelativeDateTimeFormatter()
            relativeFormatter.unitsStyle = .abbreviated
            return "Checked \(relativeFormatter.localizedString(for: date, relativeTo: Date()))"
        }
        return "Checked recently"
    }
}

struct DomainListResponse: Codable {
    let domains: [Domain]
}

