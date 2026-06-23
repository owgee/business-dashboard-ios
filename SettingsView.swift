//
//  SettingsView.swift
//  Business Dashboard
//
//  Settings and configuration view
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var authService: AuthService
    @State private var user: SettingsUserInfo?
    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var showLogoutConfirmation = false
    @State private var apiService: APIService?
    
    var body: some View {
        List {
            if isLoading {
                HStack {
                    Spacer()
                    ProgressView()
                    Spacer()
                }
                .padding()
            } else if let user = user {
                // Profile Section
                Section {
                    HStack(spacing: 16) {
                        // Avatar
                        AsyncImage(url: user.image != nil ? URL(string: user.image!) : nil) { image in
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                        } placeholder: {
                            ZStack {
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: [Color.blue.opacity(0.7), Color.purple.opacity(0.7)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                Text(String(user.name.prefix(1)).uppercased())
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                            }
                        }
                        .frame(width: 60, height: 60)
                        .clipShape(Circle())
                        .overlay(
                            Circle()
                                .stroke(Color(.systemGray5), lineWidth: 2)
                        )
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(user.name)
                                .font(.headline)
                                .foregroundColor(.primary)
                            
                            if let email = user.email {
                                Text(email)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            
                            if let companyName = user.company_name {
                                Text(companyName)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        
                        Spacer()
                    }
                    .padding(.vertical, 8)
                } header: {
                    Text("Profile")
                }
                
                // Account Information
                Section {
                    if let email = user.email {
                        SettingsInfoRow(icon: "envelope.fill", title: "Email", value: email)
                    }
                    
                    if let mobile = user.mobile {
                        SettingsInfoRow(icon: "phone.fill", title: "Phone", value: mobile)
                    }
                    
                    if let companyName = user.company_name {
                        SettingsInfoRow(icon: "building.2.fill", title: "Company", value: companyName)
                    }
                    
                    if let role = user.role {
                        SettingsInfoRow(icon: "person.badge.key.fill", title: "Role", value: role.capitalized)
                    }
                } header: {
                    Text("Account Information")
                }
                
                // App Settings
                Section {
                    NavigationLink(destination: Text("About")) {
                        HStack {
                            Image(systemName: "info.circle.fill")
                                .foregroundColor(.blue)
                            Text("About")
                        }
                    }
                    
                    NavigationLink(destination: Text("Help & Support")) {
                        HStack {
                            Image(systemName: "questionmark.circle.fill")
                                .foregroundColor(.green)
                            Text("Help & Support")
                        }
                    }
                } header: {
                    Text("App")
                }
                
                // Danger Zone
                Section {
                    Button(action: {
                        showLogoutConfirmation = true
                    }) {
                        HStack {
                            Image(systemName: "arrow.right.square.fill")
                                .foregroundColor(.red)
                            Text("Logout")
                                .foregroundColor(.red)
                        }
                    }
                } header: {
                    Text("Account")
                } footer: {
                    Text("You will need to log in again to access the app.")
                }
            } else if let errorMessage = errorMessage {
                Section {
                    VStack(spacing: 12) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.largeTitle)
                            .foregroundColor(.red)
                        Text("Error")
                            .font(.headline)
                        Text(errorMessage)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                        Button("Retry") {
                            Task {
                                await fetchUserInfo()
                            }
                        }
                        .buttonStyle(.bordered)
                    }
                    .padding()
                }
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.large)
        .task {
            await fetchUserInfo()
        }
        .refreshable {
            await fetchUserInfo()
        }
        .confirmationDialog("Logout", isPresented: $showLogoutConfirmation) {
            Button("Logout", role: .destructive) {
                authService.logout()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Are you sure you want to logout?")
        }
    }
    
    @MainActor
    private func fetchUserInfo() async {
        if apiService == nil {
            apiService = APIService(authService: authService)
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            user = try await apiService!.fetch(endpoint: "auth/user", responseType: SettingsUserInfo.self)
            isLoading = false
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
        }
    }
}

struct SettingsInfoRow: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.body)
                .foregroundColor(.secondary)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(value)
                    .font(.body)
                    .foregroundColor(.primary)
            }
            
            Spacer()
        }
        .padding(.vertical, 4)
    }
}

struct SettingsUserInfo: Codable {
    let id: Int
    let name: String
    let email: String?
    let mobile: String?
    let image: String?
    let company_name: String?
    let role: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case email
        case mobile
        case image
        case company_name
        case role
    }
}

