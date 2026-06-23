//
//  InvoiceSummary.swift
//  Business Dashboard
//
//  Model for invoice summary data from API
//

import Foundation

struct InvoiceSummary: Codable {
    let total: Int
    let paid: Int
    let unpaid: Int
    let overdue: Int
}

