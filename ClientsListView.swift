//
//  ClientsListView.swift
//  Business Dashboard
//
//  Clients list view
//

import SwiftUI

struct ClientsListView: View {
    @ObservedObject var authService: AuthService
    @State private var clients: [Client] = []
    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var searchText = ""
    
    @State private var apiService: APIService?
    
    var filteredClients: [Client] {
        if searchText.isEmpty {
            return clients
        }
        
        return clients.filter { client in
            client.name.localizedCaseInsensitiveContains(searchText) ||
            client.email?.localizedCaseInsensitiveContains(searchText) ?? false ||
            client.company_name?.localizedCaseInsensitiveContains(searchText) ?? false
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Search Bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                TextField("Search clients...", text: $searchText)
                    .textFieldStyle(.plain)
                if !searchText.isEmpty {
                    Button(action: { searchText = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(.systemGray6))
            .cornerRadius(10)
            .padding(.horizontal)
            .padding(.vertical, 8)
            
            // Clients List
            List {
                if isLoading {
                    SkeletonLoader()
                } else if let errorMessage = errorMessage {
                    EmptyStateView(
                        icon: "exclamationmark.triangle.fill",
                        title: "Error Loading Clients",
                        message: errorMessage,
                        actionTitle: "Retry",
                        action: {
                            Task {
                                await fetchClients()
                            }
                        }
                    )
                } else if filteredClients.isEmpty {
                    EmptyStateView(
                        icon: clients.isEmpty ? "person.2" : "magnifyingglass",
                        title: clients.isEmpty ? "No Clients" : "No Matching Clients",
                        message: clients.isEmpty 
                            ? "Add clients in the CRM to start managing relationships"
                            : "Try adjusting your search criteria"
                    )
                } else {
                    ForEach(filteredClients) { client in
                        NavigationLink(destination: ClientDetailView(authService: authService, clientId: client.id)) {
                            ClientRowView(client: client)
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
        }
        .navigationTitle("Clients")
        .navigationBarTitleDisplayMode(.large)
        .task {
            await fetchClients()
        }
        .refreshable {
            await fetchClients()
        }
    }
    
    @MainActor
    private func fetchClients() async {
        // Initialize API service if needed
        if apiService == nil {
            apiService = APIService(authService: authService)
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let response = try await apiService!.fetch(endpoint: "clients", responseType: ClientListResponse.self)
            clients = response.clients
            isLoading = false
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
        }
    }
}

struct ClientRowView: View {
    let client: Client
    
    var body: some View {
        HStack(spacing: 12) {
            // Avatar
            AsyncImage(url: client.image != nil ? URL(string: client.image!) : nil) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.blue.opacity(0.6), Color.purple.opacity(0.6)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    Text(String(client.name.prefix(1)).uppercased())
                        .font(.headline)
                        .foregroundColor(.white)
                }
            }
            .frame(width: 50, height: 50)
            .clipShape(Circle())
            .overlay(
                Circle()
                    .stroke(Color(.systemGray5), lineWidth: 1)
            )
            
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(client.displayName)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Spacer()
                    
                    // Status badge
                    HStack(spacing: 4) {
                        Circle()
                            .fill(statusColor)
                            .frame(width: 6, height: 6)
                        Text(client.status.capitalized)
                            .font(.caption2)
                            .fontWeight(.medium)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(statusColor.opacity(0.15))
                    .foregroundColor(statusColor)
                    .cornerRadius(6)
                }
                
                if let companyName = client.company_name, companyName != client.name {
                    Text(companyName)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                HStack(spacing: 12) {
                    if let email = client.email {
                        Label(email, systemImage: "envelope")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    if let mobile = client.mobile {
                        Label(mobile, systemImage: "phone")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .padding(.vertical, 8)
    }
    
    private var statusColor: Color {
        switch client.status {
        case "active":
            return .green
        case "inactive":
            return .gray
        default:
            return .orange
        }
    }
}


