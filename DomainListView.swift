//
//  DomainListView.swift
//  Business Dashboard
//
//  Domain list view - Increment 15
//

import SwiftUI

struct DomainListView: View {
    @ObservedObject var authService: AuthService
    @State private var domains: [Domain] = []
    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var searchText = ""
    @State private var selectedFilter: DomainFilter = .all
    
    @State private var apiService: APIService?
    
    enum DomainFilter: String, CaseIterable {
        case all = "All"
        case dueSoon = "Due Soon"
        case overdue = "Overdue"
        case active = "Active"
    }
    
    var filteredDomains: [Domain] {
        var filtered = domains
        
        // Apply status filter
        switch selectedFilter {
        case .all:
            break
        case .dueSoon:
            filtered = filtered.filter { $0.is_due_soon }
        case .overdue:
            filtered = filtered.filter { $0.is_overdue }
        case .active:
            filtered = filtered.filter { !$0.is_overdue && !$0.is_due_soon }
        }
        
        // Apply search filter
        if !searchText.isEmpty {
            filtered = filtered.filter { domain in
                domain.domain.localizedCaseInsensitiveContains(searchText) ||
                (domain.registrar?.localizedCaseInsensitiveContains(searchText) ?? false)
            }
        }
        
        return filtered
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Filter Picker - more compact
            Picker("Filter", selection: $selectedFilter) {
                ForEach(DomainFilter.allCases, id: \.self) { filter in
                    Text(filter.rawValue).tag(filter)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            .padding(.vertical, 6)
            .background(Color(.systemGroupedBackground))
            
            // Search Bar - more compact
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
                TextField("Search domains...", text: $searchText)
                    .textFieldStyle(.plain)
                    .font(.system(size: 14))
                if !searchText.isEmpty {
                    Button(action: { searchText = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color(.systemGray6))
            .cornerRadius(8)
            .padding(.horizontal)
            .padding(.bottom, 6)
            
            // Domains List
            List {
            if isLoading {
                SkeletonLoader()
            } else if let errorMessage = errorMessage {
                EmptyStateView(
                    icon: "exclamationmark.triangle.fill",
                    title: "Error Loading Domains",
                    message: errorMessage,
                    actionTitle: "Retry",
                    action: {
                        Task {
                            await fetchDomains()
                        }
                    }
                )
            } else if filteredDomains.isEmpty {
                EmptyStateView(
                    icon: domains.isEmpty ? "globe" : "magnifyingglass",
                    title: domains.isEmpty ? "No Domains" : "No Matching Domains",
                    message: domains.isEmpty 
                        ? "Add domains in the CRM to track renewal dates and uptime"
                        : "Try adjusting your search or filter criteria"
                )
            } else {
                ForEach(filteredDomains) { domain in
                    DomainRowView(domain: domain, authService: authService, onRenew: {
                        Task {
                            await fetchDomains()
                        }
                    })
                }
            }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Domains")
        .navigationBarTitleDisplayMode(.large)
        .task {
            await fetchDomains()
        }
        .refreshable {
            await fetchDomains()
        }
    }
    
    @MainActor
    private func fetchDomains() async {
        // Initialize API service if needed
        if apiService == nil {
            apiService = APIService(authService: authService)
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let response = try await apiService!.fetch(endpoint: "domains", responseType: DomainListResponse.self)
            domains = response.domains
            isLoading = false
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
        }
    }
}

struct DomainRowView: View {
    let domain: Domain
    @ObservedObject var authService: AuthService
    let onRenew: () -> Void
    
    @State private var isRenewing = false
    @State private var showConfirmation = false
    @State private var renewMessage: String?
    @State private var renewMessageColor: Color = .green
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                // Status indicator
                RoundedRectangle(cornerRadius: 3)
                    .fill(statusColor)
                    .frame(width: 3)
                
                VStack(alignment: .leading, spacing: 6) {
                    // Domain name row - with better wrapping
                    HStack(alignment: .top, spacing: 6) {
                        Image(systemName: "globe")
                            .font(.caption)
                            .foregroundColor(.purple)
                            .frame(width: 14)
                        
                        Text(domain.domain)
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                            .lineLimit(2)
                            .minimumScaleFactor(0.8)
                            .fixedSize(horizontal: false, vertical: true)
                        
                        Spacer(minLength: 6)
                        
                        // Badges row - compact
                        HStack(spacing: 4) {
                            // Uptime status indicator
                            if let uptime = domain.uptime, uptime.status != "unknown" {
                                HStack(spacing: 3) {
                                    Image(systemName: uptime.statusIcon)
                                        .font(.system(size: 9))
                                    Text(uptime.status.uppercased())
                                        .font(.system(size: 9, weight: .bold))
                                }
                                .padding(.horizontal, 5)
                                .padding(.vertical, 2)
                                .background(uptime.statusColor.opacity(0.15))
                                .foregroundColor(uptime.statusColor)
                                .cornerRadius(4)
                            }
                            
                            // Renewal status badge
                            HStack(spacing: 3) {
                                Circle()
                                    .fill(statusColor)
                                    .frame(width: 5, height: 5)
                                Text(statusText)
                                    .font(.system(size: 9, weight: .bold))
                            }
                            .padding(.horizontal, 6)
                            .padding(.vertical, 3)
                            .background(statusColor.opacity(0.15))
                            .foregroundColor(statusColor)
                            .cornerRadius(5)
                        }
                    }
                    
                    // Info row - more compact
                    HStack(spacing: 8) {
                        // Left side: Registrar and Uptime
                        HStack(spacing: 6) {
                            if let registrar = domain.registrar {
                                HStack(spacing: 3) {
                                    Image(systemName: "building.2")
                                        .font(.system(size: 10))
                                    Text(registrar)
                                        .font(.system(size: 11))
                                }
                                .foregroundColor(.secondary)
                            }
                            
                            // Uptime info (response time & percentage)
                            if let uptime = domain.uptime, uptime.status != "unknown" {
                                HStack(spacing: 3) {
                                    Image(systemName: "speedometer")
                                        .font(.system(size: 9))
                                    if let responseTime = uptime.response_time {
                                        Text(uptime.formattedResponseTime)
                                            .font(.system(size: 10))
                                    }
                                    if let percentage = uptime.percentage {
                                        Text("• \(uptime.formattedPercentage)")
                                            .font(.system(size: 10))
                                    }
                                }
                                .foregroundColor(uptime.statusColor)
                            }
                        }
                        
                        Spacer()
                        
                        // Right side: Renewal info
                        HStack(spacing: 4) {
                            VStack(alignment: .trailing, spacing: 2) {
                                HStack(spacing: 3) {
                                    Image(systemName: "calendar")
                                        .font(.system(size: 9))
                                    Text(domain.renewal_date)
                                        .font(.system(size: 10))
                                }
                                .foregroundColor(.secondary)
                                
                                HStack(spacing: 3) {
                                    Image(systemName: daysIcon)
                                        .font(.system(size: 9))
                                    Text(daysText)
                                        .font(.system(size: 10, weight: .semibold))
                                }
                                .foregroundColor(statusColor)
                            }
                        }
                    }
                }
            }
            
            // Renew Button - more compact
            Button(action: {
                showConfirmation = true
            }) {
                HStack(spacing: 6) {
                    if isRenewing {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.8)
                    } else {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 12))
                        Text("Renew Domain")
                            .font(.system(size: 13, weight: .semibold))
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(
                    LinearGradient(
                        colors: [Color.blue, Color.blue.opacity(0.8)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .foregroundColor(.white)
                .cornerRadius(8)
                .shadow(color: Color.blue.opacity(0.25), radius: 4, x: 0, y: 2)
            }
            .disabled(isRenewing)
            
            if let message = renewMessage {
                HStack(spacing: 4) {
                    Image(systemName: renewMessageColor == .green ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .font(.system(size: 10))
                    Text(message)
                        .font(.system(size: 11))
                }
                .foregroundColor(renewMessageColor)
                .padding(.top, 2)
            }
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 2)
        .confirmationDialog("Renew Domain", isPresented: $showConfirmation) {
            Button("Renew for 1 year", role: .destructive) {
                Task {
                    await renewDomain()
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will extend the renewal date for \(domain.domain) by 1 year. Continue?")
        }
    }
    
    private var statusColor: Color {
        if domain.is_overdue {
            return .red
        } else if domain.is_due_soon {
            return .orange
        } else {
            return .green
        }
    }
    
    private var statusText: String {
        if domain.is_overdue {
            return "OVERDUE"
        } else if domain.is_due_soon {
            return "DUE SOON"
        } else {
            return "ACTIVE"
        }
    }
    
    private var daysText: String {
        if domain.days_until_renewal < 0 {
            return "\(abs(domain.days_until_renewal)) days overdue"
        } else {
            return "\(domain.days_until_renewal) days remaining"
        }
    }
    
    private var daysIcon: String {
        if domain.is_overdue {
            return "exclamationmark.triangle.fill"
        } else if domain.is_due_soon {
            return "clock.fill"
        } else {
            return "checkmark.circle.fill"
        }
    }
    
    @MainActor
    private func renewDomain() async {
        isRenewing = true
        renewMessage = nil
        
        let apiService = APIService(authService: authService)
        
        do {
            try await apiService.post(endpoint: "domains/\(domain.id)/renew")
            renewMessage = "Domain renewed successfully!"
            renewMessageColor = .green
            // Refresh the list after a short delay
            try await Task.sleep(nanoseconds: 1_500_000_000) // 1.5 seconds
            onRenew()
        } catch {
            renewMessage = "Error: \(error.localizedDescription)"
            renewMessageColor = .red
        }
        
        isRenewing = false
    }
}

