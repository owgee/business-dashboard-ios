//
//  ClientDetail.swift
//  Business Dashboard
//
//  Model for client detail data from API
//

import Foundation
import SwiftUI

struct ClientDetail: Codable {
    let client: ClientDetailInfo
    let statistics: ClientStatistics
    let invoices: [ClientInvoice]
    let payments: [ClientPayment]
    let projects: [ClientProject]?
}

struct ClientDetailInfo: Codable {
    let id: Int
    let name: String
    let email: String?
    let mobile: String?
    let status: String
    let company_name: String?
    let website: String?
    let address: String?
    let city: String?
    let state: String?
    let postal_code: String?
    let image: String?
    let created_at: String?
    
    var displayName: String {
        return company_name ?? name
    }
    
    var fullAddress: String {
        var parts: [String] = []
        if let address = address { parts.append(address) }
        if let city = city { parts.append(city) }
        if let state = state { parts.append(state) }
        if let postalCode = postal_code { parts.append(postalCode) }
        return parts.joined(separator: ", ")
    }
}

struct ClientStatistics: Codable {
    let invoices: InvoiceStats
    let payments: PaymentStats
    let projects: ProjectStats?

    struct InvoiceStats: Codable {
        let total: Int
        let paid: Int
        let unpaid: Int
        let overdue: Int
    }

    struct PaymentStats: Codable {
        let total_amount: Double
        let total_count: Int
        let this_month: Double

        private func formatAmount(_ amount: Double) -> String {
            let formatter = NumberFormatter()
            formatter.numberStyle = .currency
            formatter.currencySymbol = "$"
            formatter.maximumFractionDigits = 0
            formatter.minimumFractionDigits = 0

            if abs(amount) >= 1_000_000 {
                return formatter.string(from: NSNumber(value: amount / 1_000_000))?.appending("M") ?? String(format: "$%.1fM", amount / 1_000_000)
            } else if abs(amount) >= 1_000 {
                return formatter.string(from: NSNumber(value: amount / 1_000))?.appending("K") ?? String(format: "$%.1fK", amount / 1_000)
            } else {
                formatter.maximumFractionDigits = 2
                formatter.minimumFractionDigits = 2
                return formatter.string(from: NSNumber(value: amount)) ?? String(format: "$%.2f", amount)
            }
        }

        var formattedTotal: String {
            return formatAmount(total_amount)
        }

        var formattedThisMonth: String {
            return formatAmount(this_month)
        }
    }
}

struct ProjectStats: Codable {
    let total: Int
    let active: Int
}

struct ClientInvoice: Codable, Identifiable {
    let id: Int
    let invoice_number: String
    let total: Double
    let amount_paid: Double
    let outstanding: Double
    let status: String
    let due_date: String?
    let issue_date: String?
    let currency: ClientInvoice.Currency
    
    struct Currency: Codable {
        let id: Int?
        let code: String?
        let symbol: String?
    }
    
    var formattedTotal: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency.code ?? "USD"
        formatter.currencySymbol = currency.symbol ?? "$"
        return formatter.string(from: NSNumber(value: total)) ?? String(format: "%.2f", total)
    }
    
    var statusColor: Color {
        switch status.lowercased() {
        case "paid":
            return .green
        case "partial":
            return .orange
        case "unpaid":
            return .red
        default:
            return .gray
        }
    }
    
    var isOverdue: Bool {
        guard let dueDate = due_date else { return false }
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        if let date = formatter.date(from: dueDate) {
            return date < Date() && status.lowercased() != "paid"
        }
        return false
    }
}

struct ClientPayment: Codable, Identifiable {
    let id: Int
    let amount: Double
    let status: String
    let paid_on: String?
    let invoice: ClientPayment.Invoice
    let currency: ClientPayment.Currency
    
    struct Invoice: Codable {
        let id: Int?
        let invoice_number: String?
    }
    
    struct Currency: Codable {
        let id: Int?
        let code: String?
        let symbol: String?
    }
    
    var formattedAmount: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency.code ?? "USD"
        formatter.currencySymbol = currency.symbol ?? "$"
        return formatter.string(from: NSNumber(value: amount)) ?? String(format: "%.2f", amount)
    }
    
    var formattedDate: String {
        guard let paidOn = paid_on else { return "N/A" }
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        if let date = formatter.date(from: paidOn) {
            formatter.dateStyle = .medium
            return formatter.string(from: date)
        }
        return paidOn
    }
}

struct ClientProject: Codable, Identifiable {
    let id: Int
    let project_name: String
    let status: String
    let deadline: String?
    let created_at: String?
    
    var statusColor: Color {
        switch status.lowercased() {
        case "in progress", "on hold":
            return .orange
        case "completed", "finished":
            return .green
        case "not started":
            return .blue
        case "canceled", "cancelled":
            return .red
        default:
            return .gray
        }
    }
}

