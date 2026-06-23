//
//  InvoiceDetail.swift
//  Business Dashboard
//
//  Model for full invoice detail data from API
//

import Foundation

struct InvoiceDetail: Codable {
    let id: Int
    let invoice_number: String
    let issue_date: String?
    let due_date: String?
    let sub_total: Double
    let discount: Double
    let discount_type: String
    let total: Double
    let status: String
    let note: String?
    let currency: CurrencyInfo?
    let client: ClientInfo?
    let project: ProjectInfo?
    let items: [InvoiceItem]
    let amount_paid: Double
    let amount_due: Double
}

struct CurrencyInfo: Codable {
    let currency_code: String
    let currency_symbol: String
}

struct ClientInfo: Codable {
    let id: Int
    let name: String
    let email: String
}

struct ProjectInfo: Codable {
    let id: Int
    let project_name: String
}

struct InvoiceItem: Codable, Identifiable {
    let id: Int
    let item_name: String
    let type: String?
    let quantity: Double
    let unit_price: Double
    let amount: Double
    let taxes: String?
}

struct InvoiceDetailResponse: Codable {
    let invoice: InvoiceDetail
}

