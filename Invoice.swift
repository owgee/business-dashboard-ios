//
//  Invoice.swift
//  Business Dashboard
//
//  Model for invoice data from API
//

import Foundation

struct Invoice: Codable, Identifiable {
    let id: Int
    let invoice_number: String
    let total: Double
    let status: String
    let due_date: String?
    
    var formattedTotal: String {
        String(format: "%.2f", total)
    }
    
    var statusColor: String {
        switch status {
        case "paid":
            return "green"
        case "unpaid", "partial":
            return "orange"
        case "overdue":
            return "red"
        default:
            return "gray"
        }
    }
}

struct InvoiceListResponse: Codable {
    let invoices: [Invoice]
}

