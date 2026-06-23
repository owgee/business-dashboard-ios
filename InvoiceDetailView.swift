//
//  InvoiceDetailView.swift
//  Business Dashboard
//
//  Invoice detail view - Increment 9
//

import SwiftUI

struct InvoiceDetailView: View {
    let invoiceId: Int
    @ObservedObject var authService: AuthService
    @State private var invoice: InvoiceDetail?
    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var apiService: APIService?
    
    @State private var isResending = false
    @State private var isSendingReminder = false
    @State private var actionMessage: String?
    @State private var actionMessageColor: Color = .green
    
    var body: some View {
        ScrollView {
            if isLoading {
                ProgressView("Loading...")
                    .padding()
            } else if let errorMessage = errorMessage {
                VStack {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.largeTitle)
                        .foregroundColor(.red)
                    Text("Error")
                        .font(.headline)
                    Text(errorMessage)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding()
                    Button("Retry") {
                        Task {
                            await fetchInvoice()
                        }
                    }
                    .buttonStyle(.bordered)
                }
                .padding()
            } else if let invoice = invoice {
                VStack(alignment: .leading, spacing: 24) {
                    // Header Card
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: "doc.text.fill")
                                .font(.title2)
                                .foregroundColor(.blue)
                            Text("Invoice #\(invoice.invoice_number)")
                                .font(.title2)
                                .fontWeight(.bold)
                        }
                        
                        HStack {
                            StatusBadge(status: invoice.status)
                            Spacer()
                            if let currency = invoice.currency {
                                VStack(alignment: .trailing, spacing: 4) {
                                    Text("Total")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    Text("\(currency.currency_symbol)\(String(format: "%.2f", invoice.total))")
                                        .font(.title)
                                        .fontWeight(.bold)
                                        .foregroundColor(.blue)
                                }
                            }
                        }
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color(.systemBackground))
                            .shadow(color: Color.blue.opacity(0.1), radius: 8, x: 0, y: 4)
                    )
                    .padding(.horizontal)
                    
                    // Client & Dates Card
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Details")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        
                        VStack(spacing: 12) {
                            if let client = invoice.client {
                                InvoiceDetailRow(label: "Client", value: client.name, icon: "person.fill")
                                InvoiceDetailRow(label: "Email", value: client.email, icon: "envelope.fill")
                            }
                            
                            if let project = invoice.project {
                                InvoiceDetailRow(label: "Project", value: project.project_name, icon: "folder.fill")
                            }
                            
                            if let issueDate = invoice.issue_date {
                                InvoiceDetailRow(label: "Issue Date", value: issueDate, icon: "calendar")
                            }
                            
                            if let dueDate = invoice.due_date {
                                InvoiceDetailRow(label: "Due Date", value: dueDate, icon: "clock.fill")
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
                    
                    // Items Card
                    if !invoice.items.isEmpty {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Items")
                                .font(.headline)
                                .foregroundColor(.secondary)
                            
                            ForEach(invoice.items) { item in
                                ItemRowView(item: item, currency: invoice.currency)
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
                    
                    // Totals Card
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Summary")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        
                        VStack(spacing: 8) {
                            TotalRow(label: "Subtotal", amount: invoice.sub_total, currency: invoice.currency)
                            
                            if invoice.discount > 0 {
                                TotalRow(label: "Discount (\(invoice.discount_type))", amount: -invoice.discount, currency: invoice.currency)
                            }
                            
                            Divider()
                                .padding(.vertical, 4)
                            
                            TotalRow(label: "Total", amount: invoice.total, currency: invoice.currency, isTotal: true)
                            TotalRow(label: "Amount Paid", amount: invoice.amount_paid, currency: invoice.currency)
                            TotalRow(label: "Amount Due", amount: invoice.amount_due, currency: invoice.currency, isDue: true)
                        }
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color(.systemBackground))
                            .shadow(color: Color.gray.opacity(0.1), radius: 4, x: 0, y: 2)
                    )
                    .padding(.horizontal)
                    
                    // Note
                    if let note = invoice.note, !note.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Note")
                                .font(.headline)
                            Text(note)
                                .font(.body)
                                .foregroundColor(.secondary)
                        }
                        .padding()
                    }
                    
                    // Action Buttons
                    VStack(spacing: 12) {
                        Button(action: {
                            Task {
                                await resendInvoice()
                            }
                        }) {
                            HStack {
                                if isResending {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                } else {
                                    Image(systemName: "paperplane.fill")
                                    Text("Resend Invoice")
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                LinearGradient(
                                    colors: [Color.blue, Color.blue.opacity(0.8)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .foregroundColor(.white)
                            .cornerRadius(12)
                            .shadow(color: Color.blue.opacity(0.3), radius: 8, x: 0, y: 4)
                        }
                        .disabled(isResending)
                        
                        Button(action: {
                            Task {
                                await sendReminder()
                            }
                        }) {
                            HStack {
                                if isSendingReminder {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                } else {
                                    Image(systemName: "bell.fill")
                                    Text("Send Payment Reminder")
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                LinearGradient(
                                    colors: [Color.orange, Color.orange.opacity(0.8)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .foregroundColor(.white)
                            .cornerRadius(12)
                            .shadow(color: Color.orange.opacity(0.3), radius: 8, x: 0, y: 4)
                        }
                        .disabled(isSendingReminder)
                    }
                    .padding(.horizontal)
                    .padding(.bottom)
                    
                    if let actionMessage = actionMessage {
                        Text(actionMessage)
                            .font(.caption)
                            .foregroundColor(actionMessageColor)
                            .padding(.horizontal)
                    }
                }
            }
        }
        .navigationTitle("Invoice Details")
        .task {
            await fetchInvoice()
        }
    }
    
    @MainActor
    private func resendInvoice() async {
        isResending = true
        actionMessage = nil
        
        // Initialize API service if needed
        if apiService == nil {
            apiService = APIService(authService: authService)
        }
        
        do {
            try await apiService!.post(endpoint: "invoices/\(invoiceId)/resend")
            actionMessage = "Invoice sent successfully!"
            actionMessageColor = .green
        } catch {
            actionMessage = "Error: \(error.localizedDescription)"
            actionMessageColor = .red
        }
        
        isResending = false
    }
    
    @MainActor
    private func sendReminder() async {
        isSendingReminder = true
        actionMessage = nil
        
        // Initialize API service if needed
        if apiService == nil {
            apiService = APIService(authService: authService)
        }
        
        do {
            try await apiService!.post(endpoint: "invoices/\(invoiceId)/send-reminder")
            actionMessage = "Payment reminder sent successfully!"
            actionMessageColor = .green
        } catch {
            actionMessage = "Error: \(error.localizedDescription)"
            actionMessageColor = .red
        }
        
        isSendingReminder = false
    }
    
    @MainActor
    private func fetchInvoice() async {
        // Initialize API service if needed
        if apiService == nil {
            apiService = APIService(authService: authService)
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let response = try await apiService!.fetch(endpoint: "invoices/\(invoiceId)", responseType: InvoiceDetailResponse.self)
            invoice = response.invoice
            isLoading = false
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
        }
    }
}

struct InvoiceDetailRow: View {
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

struct ItemRowView: View {
    let item: InvoiceItem
    let currency: CurrencyInfo?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top) {
                Text(item.item_name)
                    .font(.headline)
                    .foregroundColor(.primary)
                Spacer()
                if let currency = currency {
                    Text("\(currency.currency_symbol)\(String(format: "%.2f", item.amount))")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.blue)
                }
            }
            
            HStack(spacing: 8) {
                Label("Qty: \(String(format: "%.2f", item.quantity))", systemImage: "number")
                    .font(.caption)
                    .foregroundColor(.secondary)
                if item.unit_price > 0 {
                    if let currency = currency {
                        Label("@ \(currency.currency_symbol)\(String(format: "%.2f", item.unit_price))", systemImage: "tag")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemGray6))
        )
    }
}

struct TotalRow: View {
    let label: String
    let amount: Double
    let currency: CurrencyInfo?
    var isTotal: Bool = false
    var isDue: Bool = false
    
    var body: some View {
        HStack {
            Text(label)
                .font(isTotal ? .headline : .body)
            Spacer()
            if let currency = currency {
                Text("\(currency.currency_symbol)\(String(format: "%.2f", amount))")
                    .font(isTotal ? .title3 : .body)
                    .fontWeight(isTotal ? .bold : .medium)
                    .foregroundColor(isDue && amount > 0 ? .red : .primary)
            }
        }
    }
}

struct StatusBadge: View {
    let status: String
    
    var body: some View {
        Text(status.capitalized)
            .font(.caption)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(statusColor)
            .foregroundColor(.white)
            .cornerRadius(4)
    }
    
    private var statusColor: Color {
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

