//
//  InvoiceListView.swift
//  Business Dashboard
//
//  Invoice list view - Increment 7
//

import SwiftUI

struct InvoiceListView: View {
    @ObservedObject var authService: AuthService
    @State private var invoices: [Invoice] = []
    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var searchText = ""
    @State private var selectedFilter: InvoiceFilter = .all
    
    @State private var apiService: APIService?
    
    enum InvoiceFilter: String, CaseIterable {
        case all = "All"
        case paid = "Paid"
        case unpaid = "Unpaid"
        case overdue = "Overdue"
    }
    
    var filteredInvoices: [Invoice] {
        var filtered = invoices
        
        // Apply status filter
        switch selectedFilter {
        case .all:
            break
        case .paid:
            filtered = filtered.filter { $0.status == "paid" }
        case .unpaid:
            filtered = filtered.filter { $0.status == "unpaid" || $0.status == "partial" }
        case .overdue:
            filtered = filtered.filter { invoice in
                if let dueDate = invoice.due_date {
                    let dateFormatter = DateFormatter()
                    dateFormatter.dateFormat = "yyyy-MM-dd"
                    if let date = dateFormatter.date(from: dueDate) {
                        return date < Date() && (invoice.status == "unpaid" || invoice.status == "partial")
                    }
                }
                return false
            }
        }
        
        // Apply search filter
        if !searchText.isEmpty {
            filtered = filtered.filter { invoice in
                invoice.invoice_number.localizedCaseInsensitiveContains(searchText) ||
                invoice.invoice_number.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        return filtered
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Filter Picker
            Picker("Filter", selection: $selectedFilter) {
                ForEach(InvoiceFilter.allCases, id: \.self) { filter in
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
                TextField("Search invoices...", text: $searchText)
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
            
            // Invoice List
            List {
                if isLoading {
                    SkeletonLoader()
                } else if let errorMessage = errorMessage {
                    EmptyStateView(
                        icon: "exclamationmark.triangle.fill",
                        title: "Error Loading Invoices",
                        message: errorMessage,
                        actionTitle: "Retry",
                        action: {
                            Task {
                                await fetchInvoices()
                            }
                        }
                    )
                } else if filteredInvoices.isEmpty {
                    EmptyStateView(
                        icon: invoices.isEmpty ? "doc.text" : "magnifyingglass",
                        title: invoices.isEmpty ? "No Invoices" : "No Matching Invoices",
                        message: invoices.isEmpty 
                            ? "Start by creating your first invoice in the CRM"
                            : "Try adjusting your search or filter criteria"
                    )
                } else {
                    ForEach(filteredInvoices) { invoice in
                        NavigationLink(destination: InvoiceDetailView(invoiceId: invoice.id, authService: authService)) {
                            InvoiceRowView(invoice: invoice)
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
        }
        .navigationTitle("Invoices")
        .navigationBarTitleDisplayMode(.large)
        .task {
            await fetchInvoices()
        }
        .refreshable {
            await fetchInvoices()
        }
    }
    
    @MainActor
    private func fetchInvoices() async {
        // Initialize API service if needed
        if apiService == nil {
            apiService = APIService(authService: authService)
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let response = try await apiService!.fetch(endpoint: "invoices", responseType: InvoiceListResponse.self)
            invoices = response.invoices
            isLoading = false
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
        }
    }
}

struct InvoiceRowView: View {
    let invoice: Invoice
    
    var body: some View {
        HStack(spacing: 12) {
            // Status indicator
            RoundedRectangle(cornerRadius: 4)
                .fill(statusColor(for: invoice.status))
                .frame(width: 4)
            
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(invoice.invoice_number)
                        .font(.headline)
                        .foregroundColor(.primary)
                    Spacer()
                    Text("$\(invoice.formattedTotal)")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.blue)
                }
                
                HStack(spacing: 8) {
                    // Status badge
                    HStack(spacing: 4) {
                        Circle()
                            .fill(statusColor(for: invoice.status))
                            .frame(width: 6, height: 6)
                        Text(invoice.status.capitalized)
                            .font(.caption)
                            .fontWeight(.medium)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(statusColor(for: invoice.status).opacity(0.15))
                    .foregroundColor(statusColor(for: invoice.status))
                    .cornerRadius(6)
                    
                    if let dueDate = invoice.due_date {
                        HStack(spacing: 4) {
                            Image(systemName: "calendar")
                                .font(.caption2)
                            Text("Due: \(dueDate)")
                                .font(.caption)
                        }
                        .foregroundColor(.secondary)
                    }
                }
            }
        }
        .padding(.vertical, 8)
    }
    
    private func statusColor(for status: String) -> Color {
        switch status {
        case "paid":
            return .green
        case "unpaid", "partial":
            return .orange
        default:
            return .gray
        }
    }
}


