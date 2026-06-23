//
//  DashboardSummary.swift
//  Business Dashboard
//
//  Model for comprehensive dashboard summary data from API
//

import Foundation

struct DashboardSummary: Codable {
    let invoices: InvoiceStats
    let domains: DomainStats
    let hosting: HostingStats
    let payments: PaymentStats
    let clients: ClientStats
}

struct InvoiceStats: Codable {
    let total: Int
    let paid: Int
    let unpaid: Int
    let overdue: Int
}

struct DomainStats: Codable {
    let total: Int
    let due_soon: Int
    let overdue: Int
}

struct HostingStats: Codable {
    let total: Int
    let due_soon: Int
    let overdue: Int
    let total_domains: Int
}

struct PaymentStats: Codable {
    let total: Double
    let this_month: Double
    
    var formattedTotal: String {
        // For very large numbers, use compact format to prevent overflow
        if total >= 1_000_000 {
            return String(format: "$%.1fM", total / 1_000_000)
        } else if total >= 10_000 {
            return String(format: "$%.1fK", total / 1_000)
        }
        
        // Use number formatter with commas for readability
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        formatter.currencySymbol = "$"
        formatter.maximumFractionDigits = 0
        formatter.minimumFractionDigits = 0
        formatter.usesGroupingSeparator = true
        
        return formatter.string(from: NSNumber(value: total)) ?? "$\(Int(total))"
    }
    
    var formattedThisMonth: String {
        // For very large numbers, use compact format to prevent overflow
        if this_month >= 1_000_000 {
            return String(format: "$%.1fM", this_month / 1_000_000)
        } else if this_month >= 10_000 {
            return String(format: "$%.1fK", this_month / 1_000)
        }
        
        // Use number formatter with commas for readability
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        formatter.currencySymbol = "$"
        formatter.maximumFractionDigits = 0
        formatter.minimumFractionDigits = 0
        formatter.usesGroupingSeparator = true
        
        return formatter.string(from: NSNumber(value: this_month)) ?? "$\(Int(this_month))"
    }
}

struct ClientStats: Codable {
    let total: Int
    let new_this_month: Int
}

