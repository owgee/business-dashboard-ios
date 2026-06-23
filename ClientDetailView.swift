//
//  ClientDetailView.swift
//  Business Dashboard
//
//  Client detail view showing client information, invoices, payments, and projects
//

import SwiftUI

struct ClientDetailView: View {
    @ObservedObject var authService: AuthService
    let clientId: Int
    
    @State private var clientDetail: ClientDetail?
    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var selectedTab: DetailTab = .info
    
    @State private var apiService: APIService?
    
    enum DetailTab: String, CaseIterable {
        case info = "Info"
        case invoices = "Invoices"
        case payments = "Payments"
        case projects = "Projects"
    }
    
    var body: some View {
        VStack(spacing: 0) {
            if isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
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
                            await fetchClientDetail()
                        }
                    }
                    .buttonStyle(.bordered)
                }
                .padding()
            } else if let detail = clientDetail {
                // Header with client info
                ClientHeaderView(client: detail.client)
                    .padding()
                    .background(Color(.systemGroupedBackground))
                
                // Tab Picker
                Picker("Tab", selection: $selectedTab) {
                    ForEach(DetailTab.allCases, id: \.self) { tab in
                        Text(tab.rawValue).tag(tab)
                    }
                }
                .pickerStyle(.segmented)
                .padding()
                
                // Content based on selected tab
                ScrollView {
                    switch selectedTab {
                    case .info:
                        ClientInfoView(client: detail.client, statistics: detail.statistics)
                    case .invoices:
                        ClientInvoicesView(invoices: detail.invoices)
                    case .payments:
                        ClientPaymentsView(payments: detail.payments)
                    case .projects:
                        if let projects = detail.projects {
                            ClientProjectsView(projects: projects)
                        } else {
                            Text("No projects available")
                                .foregroundColor(.secondary)
                                .padding()
                        }
                    }
                }
            }
        }
        .navigationTitle(clientDetail?.client.displayName ?? "Client")
        .navigationBarTitleDisplayMode(.large)
        .task {
            await fetchClientDetail()
        }
        .refreshable {
            await fetchClientDetail()
        }
    }
    
    @MainActor
    private func fetchClientDetail() async {
        if apiService == nil {
            apiService = APIService(authService: authService)
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            clientDetail = try await apiService!.fetch(endpoint: "clients/\(clientId)", responseType: ClientDetail.self)
            isLoading = false
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
        }
    }
}

struct ClientHeaderView: View {
    let client: ClientDetailInfo
    
    var body: some View {
        HStack(spacing: 16) {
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
                                colors: [Color.blue.opacity(0.7), Color.purple.opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    Text(String(client.name.prefix(1)).uppercased())
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }
            }
            .frame(width: 70, height: 70)
            .clipShape(Circle())
            .overlay(
                Circle()
                    .stroke(Color(.systemGray5), lineWidth: 2)
            )
            
            VStack(alignment: .leading, spacing: 6) {
                Text(client.displayName)
                    .font(.title2)
                    .fontWeight(.bold)
                
                if let email = client.email {
                    Label(email, systemImage: "envelope")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                if let mobile = client.mobile {
                    Label(mobile, systemImage: "phone")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                HStack(spacing: 4) {
                    Circle()
                        .fill(statusColor)
                        .frame(width: 8, height: 8)
                    Text(client.status.capitalized)
                        .font(.caption)
                        .fontWeight(.semibold)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(statusColor.opacity(0.15))
                .foregroundColor(statusColor)
                .cornerRadius(6)
            }
            
            Spacer()
        }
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

struct ClientInfoView: View {
    let client: ClientDetailInfo
    let statistics: ClientStatistics
    
    var body: some View {
        VStack(spacing: 16) {
            // Statistics Cards
            VStack(spacing: 12) {
                HStack(spacing: 12) {
                    ClientStatCard(
                        title: "Invoices",
                        value: "\(statistics.invoices.total)",
                        subtitle: "\(statistics.invoices.paid) paid",
                        color: .blue,
                        icon: "doc.text.fill"
                    )
                    
                    ClientStatCard(
                        title: "Unpaid",
                        value: "\(statistics.invoices.unpaid)",
                        subtitle: "\(statistics.invoices.overdue) overdue",
                        color: .red,
                        icon: "exclamationmark.triangle.fill"
                    )
                }
                
                HStack(spacing: 12) {
                    ClientStatCard(
                        title: "Total Paid",
                        value: statistics.payments.formattedTotal,
                        subtitle: "\(statistics.payments.total_count) payments",
                        color: .green,
                        icon: "dollarsign.circle.fill"
                    )
                    
                    ClientStatCard(
                        title: "This Month",
                        value: statistics.payments.formattedThisMonth,
                        subtitle: "Revenue",
                        color: .purple,
                        icon: "calendar"
                    )
                }
            }
            .padding(.horizontal)
            
            // Contact Information
            if client.email != nil || client.mobile != nil || !client.fullAddress.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Contact Information")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    VStack(spacing: 8) {
                        if let email = client.email {
                            InfoRow(icon: "envelope", title: "Email", value: email)
                        }
                        
                        if let mobile = client.mobile {
                            InfoRow(icon: "phone", title: "Phone", value: mobile)
                        }
                        
                        if let website = client.website {
                            InfoRow(icon: "globe", title: "Website", value: website)
                        }
                        
                        if !client.fullAddress.isEmpty {
                            InfoRow(icon: "mappin.circle", title: "Address", value: client.fullAddress)
                        }
                    }
                    .padding()
                    .background(Color(.secondarySystemGroupedBackground))
                    .cornerRadius(10)
                    .padding(.horizontal)
                }
            }
        }
        .padding(.vertical)
    }
}

struct ClientStatCard: View {
    let title: String
    let value: String
    let subtitle: String
    let color: Color
    let icon: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(color)
                Spacer()
            }
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(subtitle)
                .font(.caption2)
                .foregroundColor(color)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(10)
    }
}

struct InfoRow: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(.secondary)
                .frame(width: 20)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(value)
                    .font(.subheadline)
                    .foregroundColor(.primary)
            }
            
            Spacer()
        }
    }
}

struct ClientInvoicesView: View {
    let invoices: [ClientInvoice]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if invoices.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "doc.text")
                        .font(.largeTitle)
                        .foregroundColor(.secondary)
                    Text("No invoices")
                        .font(.headline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding()
            } else {
                ForEach(invoices) { invoice in
                    ClientInvoiceRowView(invoice: invoice)
                }
            }
        }
        .padding(.horizontal)
        .padding(.bottom)
    }
}

struct ClientInvoiceRowView: View {
    let invoice: ClientInvoice
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(invoice.invoice_number)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
                
                HStack(spacing: 4) {
                    Circle()
                        .fill(invoice.statusColor)
                        .frame(width: 6, height: 6)
                    Text(invoice.status.capitalized)
                        .font(.caption)
                        .fontWeight(.bold)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(invoice.statusColor.opacity(0.15))
                .foregroundColor(invoice.statusColor)
                .cornerRadius(6)
            }
            
            HStack {
                Text(invoice.formattedTotal)
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                
                Spacer()
                
                if invoice.outstanding > 0 {
                    Text("Outstanding: \(String(format: "%.2f", invoice.outstanding))")
                        .font(.caption)
                        .foregroundColor(.orange)
                }
            }
            
            if let dueDate = invoice.due_date {
                HStack {
                    Label(dueDate, systemImage: "calendar")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    if invoice.isOverdue {
                        Text("Overdue")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(.red)
                    }
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(10)
    }
}

struct ClientPaymentsView: View {
    let payments: [ClientPayment]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if payments.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "dollarsign.circle")
                        .font(.largeTitle)
                        .foregroundColor(.secondary)
                    Text("No payments")
                        .font(.headline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding()
            } else {
                ForEach(payments) { payment in
                    ClientPaymentRowView(payment: payment)
                }
            }
        }
        .padding(.horizontal)
        .padding(.bottom)
    }
}

struct ClientPaymentRowView: View {
    let payment: ClientPayment
    
    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text(payment.formattedAmount)
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                
                if let invoiceNumber = payment.invoice.invoice_number {
                    Text("Invoice: \(invoiceNumber)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Text(payment.formattedDate)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            HStack(spacing: 4) {
                Circle()
                    .fill(payment.status == "complete" ? Color.green : Color.orange)
                    .frame(width: 8, height: 8)
                Text(payment.status.capitalized)
                    .font(.caption)
                    .fontWeight(.semibold)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background((payment.status == "complete" ? Color.green : Color.orange).opacity(0.15))
            .foregroundColor(payment.status == "complete" ? Color.green : Color.orange)
            .cornerRadius(6)
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(10)
    }
}

struct ClientProjectsView: View {
    let projects: [ClientProject]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if projects.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "folder")
                        .font(.largeTitle)
                        .foregroundColor(.secondary)
                    Text("No projects")
                        .font(.headline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding()
            } else {
                ForEach(projects) { project in
                    ProjectRowView(project: project)
                }
            }
        }
        .padding(.horizontal)
        .padding(.bottom)
    }
}

struct ProjectRowView: View {
    let project: ClientProject
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(project.project_name)
                .font(.headline)
                .foregroundColor(.primary)
            
            HStack {
                HStack(spacing: 4) {
                    Circle()
                        .fill(project.statusColor)
                        .frame(width: 6, height: 6)
                    Text(project.status.capitalized)
                        .font(.caption)
                        .fontWeight(.bold)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(project.statusColor.opacity(0.15))
                .foregroundColor(project.statusColor)
                .cornerRadius(6)
                
                Spacer()
                
                if let deadline = project.deadline {
                    Label(deadline, systemImage: "calendar")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(10)
    }
}

