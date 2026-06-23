//
//  APIService.swift
//  Business Dashboard
//
//  Shared API service with async/await for all network calls
//

import Foundation

/// Shared API service for making authenticated requests
@MainActor
class APIService {
    private let baseURL = "http://100.110.202.114:8000/api"
    private let authService: AuthService
    
    init(authService: AuthService) {
        self.authService = authService
    }
    
    /// Generic method to fetch data from API
    func fetch<T: Decodable>(endpoint: String, responseType: T.Type) async throws -> T {
        guard let url = URL(string: "\(baseURL)/\(endpoint)") else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        let headers = authService.getAuthHeaders()
        for (key, value) in headers {
            request.setValue(value, forHTTPHeaderField: key)
        }
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        
        // Handle 401 - clear auth state
        if httpResponse.statusCode == 401 {
            authService.logout()
            throw APIError.unauthorized
        }
        
        // Treat non-2xx as errors
        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.serverError(httpResponse.statusCode)
        }
        
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw APIError.decodingError(error.localizedDescription)
        }
    }
    
    /// Generic method to post data to API
    func post<T: Decodable>(endpoint: String, responseType: T.Type, body: [String: Any]? = nil) async throws -> T {
        guard let url = URL(string: "\(baseURL)/\(endpoint)") else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let headers = authService.getAuthHeaders()
        for (key, value) in headers {
            request.setValue(value, forHTTPHeaderField: key)
        }
        
        if let body = body {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
        }
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        
        // Handle 401 - clear auth state
        if httpResponse.statusCode == 401 {
            authService.logout()
            throw APIError.unauthorized
        }
        
        // Treat non-2xx as errors
        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.serverError(httpResponse.statusCode)
        }
        
        do {
            // Handle empty responses
            if data.isEmpty {
                // Try to decode as empty response type
                if T.self == EmptyResponse.self {
                    return EmptyResponse() as! T
                }
                throw APIError.emptyResponse
            }
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw APIError.decodingError(error.localizedDescription)
        }
    }
    
    /// Simple POST without expecting a response body
    func post(endpoint: String) async throws {
        guard let url = URL(string: "\(baseURL)/\(endpoint)") else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        let headers = authService.getAuthHeaders()
        for (key, value) in headers {
            request.setValue(value, forHTTPHeaderField: key)
        }
        
        let (_, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        
        // Handle 401 - clear auth state
        if httpResponse.statusCode == 401 {
            authService.logout()
            throw APIError.unauthorized
        }
        
        // Treat non-2xx as errors
        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.serverError(httpResponse.statusCode)
        }
    }
}

enum APIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case unauthorized
    case serverError(Int)
    case decodingError(String)
    case emptyResponse
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid response from server"
        case .unauthorized:
            return "Authentication required. Please login again."
        case .serverError(let code):
            return "Server error: \(code)"
        case .decodingError(let message):
            return "Failed to decode response: \(message)"
        case .emptyResponse:
            return "Empty response from server"
        }
    }
}

// Helper for empty POST responses
struct EmptyResponse: Codable {}

