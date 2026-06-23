//
//  HostingListView.swift
//  Business Dashboard
//
//  Hosting accounts list view
//

import SwiftUI

struct HostingListView: View {
    @ObservedObject var authService: AuthService
    @State private var hostingAccounts: [HostingAccount] = []
    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var searchText = ""
    
    @State private var apiService: APIService?
    
    var filteredAccounts: [HostingAccount] {
        if searchText.isEmpty {
            return hostingAccounts
        }
        
        return hostingAccounts.filter { account in
            account.provider.localizedCaseInsensitiveContains(searchText) ||
            account.account_name?.localizedCaseInsensitiveContains(searchText) ?? false ||
            account.plan?.localizedCaseInsensitiveContains(searchText) ?? false
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Search Bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                TextField("Search hosting accounts...", text: $searchText)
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
            
            // Hosting Accounts List
            List {
                if isLoading {
                    SkeletonLoader()
                } else if let errorMessage = errorMessage {
                    EmptyStateView(
                        icon: "exclamationmark.triangle.fill",
                        title: "Error Loading Hosting",
                        message: errorMessage,
                        actionTitle: "Retry",
                        action: {
                            Task {
                                await fetchHostingAccounts()
                            }
                        }
                    )
                } else if filteredAccounts.isEmpty {
                    EmptyStateView(
                        icon: hostingAccounts.isEmpty ? "server.rack" : "magnifyingglass",
                        title: hostingAccounts.isEmpty ? "No Hosting Accounts" : "No Matching Accounts",
                        message: hostingAccounts.isEmpty 
                            ? "Add hosting accounts in the CRM to track renewals and domains"
                            : "Try adjusting your search criteria"
                    )
                } else {
                    ForEach(filteredAccounts) { account in
                        NavigationLink(destination: HostingAccountDetailView(accountId: account.id, authService: authService)) {
                            HostingAccountRowView(account: account, authService: authService, onRenew: {
                                Task {
                                    await renewHostingAccount(account.id)
                                }
                            })
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
        }
        .navigationTitle("Hosting Accounts")
        .navigationBarTitleDisplayMode(.large)
        .task {
            await fetchHostingAccounts()
        }
        .refreshable {
            await fetchHostingAccounts()
        }
    }
    
    @MainActor
    private func fetchHostingAccounts() async {
        // Initialize API service if needed
        if apiService == nil {
            apiService = APIService(authService: authService)
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let response = try await apiService!.fetch(endpoint: "hosting", responseType: HostingAccountListResponse.self)
            hostingAccounts = response.hosting_accounts
            isLoading = false
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
        }
    }
    
    @MainActor
    private func renewHostingAccount(_ id: Int) async {
        // Initialize API service if needed
        if apiService == nil {
            apiService = APIService(authService: authService)
        }
        
        do {
            try await apiService!.post(endpoint: "hosting/\(id)/renew")
            // Refresh the list
            await fetchHostingAccounts()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

struct HostingAccountRowView: View {
    let account: HostingAccount
    let authService: AuthService
    let onRenew: () -> Void
    @State private var isRenewing = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Image(systemName: "server.rack")
                            .font(.title3)
                            .foregroundColor(.blue)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(account.displayName)
                                .font(.headline)
                                .foregroundColor(.primary)
                            
                            if let plan = account.plan {
                                Text(plan)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    // Status badge
                    HStack(spacing: 4) {
                        Circle()
                            .fill(statusColor)
                            .frame(width: 6, height: 6)
                        Text(account.status.capitalized)
                            .font(.caption2)
                            .fontWeight(.medium)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(statusColor.opacity(0.15))
                    .foregroundColor(statusColor)
                    .cornerRadius(6)
                    
                    // Domain count
                    HStack(spacing: 4) {
                        Image(systemName: "globe")
                            .font(.caption2)
                        Text("\(account.domains_count) domains")
                            .font(.caption)
                            .fontWeight(.medium)
                    }
                    .foregroundColor(.secondary)
                }
            }
            
            HStack(spacing: 16) {
                if account.monthly_cost != nil {
                    Label(account.formattedCost, systemImage: "dollarsign.circle")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Label(account.formattedRenewalDate, systemImage: "calendar")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            // Renewal info
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 4) {
                        Image(systemName: renewalIcon)
                            .font(.caption2)
                            .foregroundColor(renewalColor)
                        Text(account.renewalStatusText)
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundColor(renewalColor)
                    }
                }
                
                Spacer()
                
                Button(action: {
                    isRenewing = true
                    onRenew()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                        isRenewing = false
                    }
                }) {
                    if isRenewing {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.clockwise")
                            Text("Renew")
                        }
                        .font(.caption)
                        .fontWeight(.semibold)
                    }
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
                .disabled(isRenewing)
            }
            .padding(.top, 4)
        }
        .padding(.vertical, 8)
    }
    
    private var statusColor: Color {
        switch account.status {
        case "active":
            return .green
        case "suspended":
            return .orange
        case "cancelled":
            return .red
        default:
            return .gray
        }
    }
    
    private var renewalColor: Color {
        if account.is_overdue {
            return .red
        } else if account.is_due_soon {
            return .orange
        } else {
            return .green
        }
    }
    
    private var renewalIcon: String {
        if account.is_overdue {
            return "exclamationmark.triangle.fill"
        } else if account.is_due_soon {
            return "clock.fill"
        } else {
            return "checkmark.circle.fill"
        }
    }
}

struct HostingAccountDetailView: View {
    let accountId: Int
    @ObservedObject var authService: AuthService
    @State private var accountDetail: HostingAccountDetailData?
    @State private var isLoading = true
    @State private var errorMessage: String?
    
    @State private var apiService: APIService?
    
    var body: some View {
        ScrollView {
            if isLoading {
                ProgressView("Loading...")
                    .padding()
            } else if let errorMessage = errorMessage {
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
                            await fetchAccountDetail()
                        }
                    }
                    .buttonStyle(.bordered)
                }
                .padding()
            } else if let account = accountDetail {
                VStack(alignment: .leading, spacing: 24) {
                    // Account Info Card
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: "server.rack")
                                .font(.title2)
                                .foregroundColor(.blue)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(account.account_name ?? account.provider)
                                    .font(.title2)
                                    .fontWeight(.bold)
                                Text(account.provider)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                        }
                        
                        if let plan = account.plan {
                            Text(plan)
                                .font(.headline)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color(.systemBackground))
                            .shadow(color: Color.blue.opacity(0.1), radius: 8, x: 0, y: 4)
                    )
                    .padding(.horizontal)
                    
                    // Details Card
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Account Details")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        
                        VStack(spacing: 12) {
                            if account.monthly_cost != nil {
                                DetailRow(label: "Monthly Cost", value: String(format: "$%.2f", account.monthly_cost!), icon: "dollarsign.circle")
                            }
                            
                            DetailRow(label: "Renewal Date", value: formatDate(account.renewal_date), icon: "calendar")
                            
                            DetailRow(label: "Status", value: account.status.capitalized, icon: "checkmark.circle")
                            
                            DetailRow(label: "Days Until Renewal", value: "\(account.days_until_renewal) days", icon: "clock.fill")
                        }
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color(.systemBackground))
                            .shadow(color: Color.gray.opacity(0.1), radius: 4, x: 0, y: 2)
                    )
                    .padding(.horizontal)
                    
                    // Domains Card
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Text("Domains (\(account.domains.count))")
                                .font(.headline)
                                .foregroundColor(.secondary)
                            Spacer()
                            NavigationLink(destination: DomainListView(authService: authService)) {
                                Text("View All")
                                    .font(.caption)
                                    .foregroundColor(.blue)
                            }
                        }
                        
                        if account.domains.isEmpty {
                            Text("No domains linked to this account")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .padding()
                        } else {
                            ForEach(account.domains.prefix(5)) { domain in
                                SimpleDomainRowView(domain: domain)
                            }
                            
                            if account.domains.count > 5 {
                                NavigationLink(destination: DomainListView(authService: authService)) {
                                    Text("View all \(account.domains.count) domains")
                                        .font(.caption)
                                        .foregroundColor(.blue)
                                        .padding(.top, 8)
                                }
                            }
                        }
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color(.systemBackground))
                            .shadow(color: Color.gray.opacity(0.1), radius: 4, x: 0, y: 2)
                    )
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
        }
        .navigationTitle("Hosting Account")
        .navigationBarTitleDisplayMode(.large)
        .task {
            await fetchAccountDetail()
        }
    }
    
    @MainActor
    private func fetchAccountDetail() async {
        // Initialize API service if needed
        if apiService == nil {
            apiService = APIService(authService: authService)
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let response = try await apiService!.fetch(endpoint: "hosting/\(accountId)", responseType: HostingAccountDetail.self)
            accountDetail = response.hosting_account
            isLoading = false
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
        }
    }
    
    private func formatDate(_ dateString: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        if let date = formatter.date(from: dateString) {
            formatter.dateStyle = .medium
            return formatter.string(from: date)
        }
        return dateString
    }
}

struct DetailRow: View {
    let label: String
    let value: String
    var icon: String = "circle.fill"
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(.blue)
                .frame(width: 20)
            Text(label)
                .foregroundColor(.secondary)
                .font(.subheadline)
            Spacer()
            Text(value)
                .fontWeight(.medium)
                .foregroundColor(.primary)
        }
    }
}

struct SimpleDomainRowView: View {
    let domain: Domain
    
    var body: some View {
        HStack {
            Image(systemName: "globe")
                .font(.caption)
                .foregroundColor(.blue)
            Text(domain.domain)
                .font(.subheadline)
            Spacer()
            if domain.is_overdue {
                Text("Overdue")
                    .font(.caption)
                    .foregroundColor(.red)
            } else if domain.is_due_soon {
                Text("Due Soon")
                    .font(.caption)
                    .foregroundColor(.orange)
            }
        }
        .padding(.vertical, 4)
    }
}

