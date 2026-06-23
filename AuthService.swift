//
//  AuthService.swift
//  Business Dashboard
//
//  Authentication service for API token management
//

import Foundation
import Combine

class AuthService: ObservableObject {
    @Published var token: String?
    @Published var isAuthenticated = false
    
    private let tokenKey = "auth_token"
    private let baseURL = "http://100.110.202.114:8000/api"
    
    init() {
        // Load saved token
        if let savedToken = UserDefaults.standard.string(forKey: tokenKey) {
            self.token = savedToken
            self.isAuthenticated = true
        }
    }
    
    func login(email: String, password: String) async throws -> AuthResponse {
        guard let url = URL(string: "\(baseURL)/auth/login") else {
            throw AuthError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body = ["email": email, "password": password]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw AuthError.invalidResponse
        }
        
        guard httpResponse.statusCode == 200 else {
            if httpResponse.statusCode == 422 {
                throw AuthError.invalidCredentials
            }
            throw AuthError.serverError(httpResponse.statusCode)
        }
        
        let authResponse = try JSONDecoder().decode(AuthResponse.self, from: data)
        
        // Save token
        self.token = authResponse.token
        self.isAuthenticated = true
        UserDefaults.standard.set(authResponse.token, forKey: tokenKey)
        
        return authResponse
    }
    
    func logout() {
        self.token = nil
        self.isAuthenticated = false
        UserDefaults.standard.removeObject(forKey: tokenKey)
    }
    
    func getAuthHeaders() -> [String: String] {
        guard let token = token else {
            return [:]
        }
        return ["Authorization": "Bearer \(token)"]
    }
}

struct AuthResponse: Codable {
    let token: String
    let user: UserInfo
}

struct UserInfo: Codable {
    let id: Int
    let name: String
    let email: String
}

enum AuthError: LocalizedError {
    case invalidURL
    case invalidResponse
    case invalidCredentials
    case serverError(Int)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid response from server"
        case .invalidCredentials:
            return "Invalid email or password"
        case .serverError(let code):
            return "Server error: \(code)"
        }
    }
}

