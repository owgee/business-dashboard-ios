//
//  Hosting.swift
//  Business Dashboard
//
//  Model for hosting account data from API
//

import Foundation

struct HostingAccount: Codable, Identifiable {
    let id: Int
    let provider: String
    let account_name: String?
    let plan: String?
    let monthly_cost: Double?
    let renewal_date: String
    let status: String
    let notes: String?
    let domains_count: Int
    let days_until_renewal: Int
    let is_due_soon: Bool
    let is_overdue: Bool
    
    var formattedCost: String {
        guard let cost = monthly_cost else { return "N/A" }
        return String(format: "$%.2f", cost)
    }
    
    var formattedRenewalDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        if let date = formatter.date(from: renewal_date) {
            formatter.dateStyle = .medium
            return formatter.string(from: date)
        }
        return renewal_date
    }
    
    var renewalStatusText: String {
        if is_overdue {
            return "Overdue by \(abs(days_until_renewal)) days"
        } else if is_due_soon {
            return "Due in \(days_until_renewal) days"
        } else {
            return "Renews in \(days_until_renewal) days"
        }
    }
    
    var displayName: String {
        return account_name ?? provider
    }
}

struct HostingAccountListResponse: Codable {
    let hosting_accounts: [HostingAccount]
}

struct HostingAccountDetail: Codable {
    let hosting_account: HostingAccountDetailData
}

struct HostingAccountDetailData: Codable {
    let id: Int
    let provider: String
    let account_name: String?
    let plan: String?
    let monthly_cost: Double?
    let renewal_date: String
    let status: String
    let notes: String?
    let days_until_renewal: Int
    let is_due_soon: Bool
    let is_overdue: Bool
    let domains: [Domain]
}
