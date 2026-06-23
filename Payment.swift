//
//  Payment.swift
//  Business Dashboard
//
//  Model for payment data from API
//

import Foundation

struct Payment: Codable, Identifiable {
    let id: Int
    let amount: Double
    let status: String
    let paid_on: String?
    let gateway: String?
    let transaction_id: String?
    let currency: Currency?
    let invoice: Invoice?
    let client: Client?
    let project: Project?
    
    struct Currency: Codable {
        let currency_code: String
        let currency_symbol: String
    }
    
    struct Invoice: Codable {
        let id: Int
        let invoice_number: String
    }
    
    struct Client: Codable {
        let id: Int
        let name: String
    }
    
    struct Project: Codable {
        let id: Int
        let project_name: String
    }
    
    var formattedAmount: String {
        if let currency = currency {
            return "\(currency.currency_symbol)\(String(format: "%.2f", amount))"
        }
        return String(format: "%.2f", amount)
    }
    
    var formattedDate: String {
        guard let paidOn = paid_on else { return "N/A" }
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        if let date = formatter.date(from: paidOn) {
            formatter.dateStyle = .medium
            formatter.timeStyle = .short
            return formatter.string(from: date)
        }
        return paidOn
    }
}

struct PaymentListResponse: Codable {
    let payments: [Payment]
}

