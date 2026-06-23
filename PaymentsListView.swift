//
//  PaymentsListView.swift
//  Business Dashboard
//
//  Payments list view
//

import SwiftUI

struct PaymentsListView: View {
    @ObservedObject var authService: AuthService
    @State private var payments: [Payment] = []
    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var searchText = ""
    @State private var selectedFilter: PaymentFilter = .all
    
    @State private var apiService: APIService?
    
    enum PaymentFilter: String, CaseIterable {
        case all = "All"
        case complete = "Complete"
        case pending = "Pending"
        case failed = "Failed"
    }
    
    var filteredPayments: [Payment] {
        var filtered = payments
        
        // Apply status filter
        if selectedFilter != .all {
            filtered = filtered.filter { $0.status == selectedFilter.rawValue.lowercased() }
        }
        
        // Apply search filter
        if !searchText.isEmpty {
            filtered = filtered.filter { payment in
                payment.invoice?.invoice_number.localizedCaseInsensitiveContains(searchText) ?? false ||
                payment.client?.name.localizedCaseInsensitiveContains(searchText) ?? false ||
                (payment.transaction_id?.localizedCaseInsensitiveContains(searchText) ?? false)
            }
        }
        
        return filtered
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Filter Picker
            Picker("Filter", selection: $selectedFilter) {
                ForEach(PaymentFilter.allCases, id: \.self) { filter in
                    Text(filter.rawValue).tag(filter)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            .padding(.vertical, 8)
            .background(Color(.systemGroupedBackground))
            
            // Search Bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                TextField("Search payments...", text: $searchText)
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
            .padding(.bottom, 8)
            
            // Payments List
            List {
                if isLoading {
                    SkeletonLoader()
                } else if let errorMessage = errorMessage {
                    EmptyStateView(
                        icon: "exclamationmark.triangle.fill",
                        title: "Error Loading Payments",
                        message: errorMessage,
                        actionTitle: "Retry",
                        action: {
                            Task {
                                await fetchPayments()
                            }
                        }
                    )
                } else if filteredPayments.isEmpty {
                    EmptyStateView(
                        icon: payments.isEmpty ? "creditcard" : "magnifyingglass",
                        title: payments.isEmpty ? "No Payments" : "No Matching Payments",
                        message: payments.isEmpty 
                            ? "Payments will appear here once invoices are paid"
                            : "Try adjusting your search or filter criteria"
                    )
                } else {
                    ForEach(filteredPayments) { payment in
                        PaymentRowView(payment: payment)
                    }
                }
            }
            .listStyle(.insetGrouped)
        }
        .navigationTitle("Payments")
        .navigationBarTitleDisplayMode(.large)
        .task {
            await fetchPayments()
        }
        .refreshable {
            await fetchPayments()
        }
    }
    
    @MainActor
    private func fetchPayments() async {
        // Initialize API service if needed
        if apiService == nil {
            apiService = APIService(authService: authService)
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let response = try await apiService!.fetch(endpoint: "payments", responseType: PaymentListResponse.self)
            payments = response.payments
            isLoading = false
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
        }
    }
}

struct PaymentRowView: View {
    let payment: Payment
    
    var body: some View {
        HStack(spacing: 12) {
            // Status indicator
            RoundedRectangle(cornerRadius: 4)
                .fill(statusColor)
                .frame(width: 4)
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        if let invoice = payment.invoice {
                            HStack(spacing: 4) {
                                Image(systemName: "doc.text")
                                    .font(.caption2)
                                Text("Invoice #\(invoice.invoice_number)")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                        }
                        
                        if let client = payment.client {
                            HStack(spacing: 4) {
                                Image(systemName: "person.fill")
                                    .font(.caption2)
                                Text(client.name)
                                    .font(.headline)
                                    .foregroundColor(.primary)
                            }
                        }
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Text(payment.formattedAmount)
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(.green)
                        
                        HStack(spacing: 4) {
                            Circle()
                                .fill(statusColor)
                                .frame(width: 6, height: 6)
                            Text(payment.status.capitalized)
                                .font(.caption)
                                .fontWeight(.medium)
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(statusColor.opacity(0.15))
                        .foregroundColor(statusColor)
                        .cornerRadius(6)
                    }
                }
                
                HStack(spacing: 12) {
                    if let paidOn = payment.paid_on {
                        Label(payment.formattedDate, systemImage: "calendar")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    if let gateway = payment.gateway {
                        Label(gateway, systemImage: "creditcard")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .padding(.vertical, 8)
    }
    
    private var statusColor: Color {
        switch payment.status {
        case "complete":
            return .green
        case "pending":
            return .orange
        case "failed":
            return .red
        default:
            return .gray
        }
    }
}


