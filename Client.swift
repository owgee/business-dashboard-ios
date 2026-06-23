//
//  Client.swift
//  Business Dashboard
//
//  Model for client data from API
//

import Foundation

struct Client: Codable, Identifiable {
    let id: Int
    let name: String
    let email: String?
    let mobile: String?
    let status: String
    let company_name: String?
    let website: String?
    let image: String?
    let created_at: String?
    
    var displayName: String {
        return company_name ?? name
    }
    
    var formattedDate: String {
        guard let createdAt = created_at else { return "N/A" }
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        if let date = formatter.date(from: createdAt) {
            formatter.dateStyle = .medium
            return formatter.string(from: date)
        }
        return createdAt
    }
}

struct ClientListResponse: Codable {
    let clients: [Client]
}

