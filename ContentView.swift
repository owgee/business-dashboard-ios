//
//  ContentView.swift
//  Namna
//
//  Enhanced dashboard with comprehensive statistics
//  App Name: "Namna" (Swahili for "Way/Manner")
//

import SwiftUI

struct ContentView: View {
    @StateObject private var authService = AuthService()
    @State private var summary: DashboardSummary?
    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var showingLogin = false
    @State private var notificationCount = 0
    
    @State private var apiService: APIService?
    
    var body: some View {
        NavigationView {
            Group {
                if !authService.isAuthenticated {
                    LoginView(authService: authService) {
                        Task {
                            await fetchSummary()
                        }
                    }
                } else {
                    VStack(spacing: 20) {
                        if isLoading {
                            VStack(spacing: 20) {
                                ProgressView()
                                    .scaleEffect(1.2)
                                Text("Loading dashboard...")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                        } else if let errorMessage = errorMessage {
                            EmptyStateView(
                                icon: "exclamationmark.triangle.fill",
                                title: "Error Loading Dashboard",
                                message: errorMessage,
                                actionTitle: "Retry",
                                action: {
                                    Task {
                                        await fetchSummary()
                                    }
                                }
                            )
                        } else if let summary = summary {
                            ScrollView {
                                VStack(spacing: 24) {
                                    // Invoices Section
                                    SectionHeader(title: "Invoices", icon: "doc.text.fill", color: .blue)
                                    LazyVGrid(columns: [
                                        GridItem(.flexible(), spacing: 12),
                                        GridItem(.flexible(), spacing: 12)
                                    ], spacing: 12) {
                                        StatCard(title: "Total", value: "\(summary.invoices.total)", color: .blue, icon: "doc.text")
                                        StatCard(title: "Paid", value: "\(summary.invoices.paid)", color: .green, icon: "checkmark.circle.fill")
                                        StatCard(title: "Unpaid", value: "\(summary.invoices.unpaid)", color: .orange, icon: "clock.fill")
                                        StatCard(title: "Overdue", value: "\(summary.invoices.overdue)", color: .red, icon: "exclamationmark.triangle.fill")
                                    }
                                    .padding(.horizontal)
                                    
                                    // Payments Section
                                    SectionHeader(title: "Payments", icon: "creditcard.fill", color: .green)
                                    LazyVGrid(columns: [
                                        GridItem(.flexible(), spacing: 12),
                                        GridItem(.flexible(), spacing: 12)
                                    ], spacing: 12) {
                                        StatCard(title: "Total Revenue", value: summary.payments.formattedTotal, color: .green, icon: "dollarsign.circle.fill")
                                        StatCard(title: "This Month", value: summary.payments.formattedThisMonth, color: .green, icon: "calendar")
                                    }
                                    .padding(.horizontal)
                                    
                                    // Domains Section
                                    SectionHeader(title: "Domains", icon: "globe", color: .purple)
                                    LazyVGrid(columns: [
                                        GridItem(.flexible(), spacing: 12),
                                        GridItem(.flexible(), spacing: 12),
                                        GridItem(.flexible(), spacing: 12)
                                    ], spacing: 12) {
                                        StatCard(title: "Total", value: "\(summary.domains.total)", color: .purple, icon: "globe")
                                        StatCard(title: "Due Soon", value: "\(summary.domains.due_soon)", color: .orange, icon: "clock.fill")
                                        StatCard(title: "Overdue", value: "\(summary.domains.overdue)", color: .red, icon: "exclamationmark.triangle.fill")
                                    }
                                    .padding(.horizontal)
                                    
                                    // Hosting Section
                                    SectionHeader(title: "Hosting Accounts", icon: "server.rack", color: .orange)
                                    LazyVGrid(columns: [
                                        GridItem(.flexible(), spacing: 12),
                                        GridItem(.flexible(), spacing: 12),
                                        GridItem(.flexible(), spacing: 12)
                                    ], spacing: 12) {
                                        StatCard(title: "Accounts", value: "\(summary.hosting.total)", color: .orange, icon: "server.rack")
                                        StatCard(title: "Due Soon", value: "\(summary.hosting.due_soon)", color: .orange, icon: "clock.fill")
                                        StatCard(title: "Overdue", value: "\(summary.hosting.overdue)", color: .red, icon: "exclamationmark.triangle.fill")
                                    }
                                    .padding(.horizontal)
                                    
                                    // Clients Section
                                    SectionHeader(title: "Clients", icon: "person.2.fill", color: .blue)
                                    LazyVGrid(columns: [
                                        GridItem(.flexible(), spacing: 12),
                                        GridItem(.flexible(), spacing: 12)
                                    ], spacing: 12) {
                                        StatCard(title: "Total Clients", value: "\(summary.clients.total)", color: .blue, icon: "person.2.fill")
                                        StatCard(title: "New This Month", value: "\(summary.clients.new_this_month)", color: .green, icon: "person.badge.plus")
                                    }
                                    .padding(.horizontal)
                                
                                    // Quick Actions
                                    SectionHeader(title: "Quick Actions", icon: "bolt.fill", color: .blue)
                                    VStack(spacing: 10) {
                                        NavigationLink(destination: InvoiceListView(authService: authService)) {
                                            QuickActionButton(title: "View All Invoices", icon: "list.bullet", color: .blue)
                                        }
                                        
                                        NavigationLink(destination: DomainListView(authService: authService)) {
                                            QuickActionButton(title: "View Domains", icon: "globe", color: .purple)
                                        }
                                        
                                        NavigationLink(destination: PaymentsListView(authService: authService)) {
                                            QuickActionButton(title: "View Payments", icon: "creditcard.fill", color: .green)
                                        }
                                        
                                        NavigationLink(destination: ClientsListView(authService: authService)) {
                                            QuickActionButton(title: "View Clients", icon: "person.2.fill", color: .blue)
                                        }
                                        
                                        NavigationLink(destination: HostingListView(authService: authService)) {
                                            QuickActionButton(title: "View Hosting", icon: "server.rack", color: .orange)
                                        }
                                    }
                                    .padding(.horizontal)
                                    .padding(.bottom)
                                }
                            }
                        }
                    }
                    .task {
                        await fetchSummary()
                        await fetchNotificationCount()
                    }
                    .refreshable {
                        await fetchSummary()
                        await fetchNotificationCount()
                    }
                }
            }
            .navigationTitle("Dashboard")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    NavigationLink(destination: NotificationsListView(authService: authService)) {
                        ZStack(alignment: .topTrailing) {
                            Image(systemName: "bell.fill")
                                .foregroundColor(.primary)
                            if notificationCount > 0 {
                                Text("\(notificationCount)")
                                    .font(.caption2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                    .padding(4)
                                    .background(Color.red)
                                    .clipShape(Circle())
                                    .offset(x: 8, y: -8)
                            }
                        }
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink(destination: SettingsView(authService: authService)) {
                        Image(systemName: "gearshape.fill")
                            .foregroundColor(.primary)
                    }
                }
            }
        }
    }
    
    @MainActor
    private func fetchSummary() async {
        // Initialize API service if needed
        if apiService == nil {
            apiService = APIService(authService: authService)
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let decoded = try await apiService!.fetch(endpoint: "dashboard/summary", responseType: DashboardSummary.self)
            summary = decoded
            isLoading = false
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
        }
    }
    
    @MainActor
    private func fetchNotificationCount() async {
        if apiService == nil {
            apiService = APIService(authService: authService)
        }
        
        do {
            let response = try await apiService!.fetch(endpoint: "notifications", responseType: NotificationListResponse.self)
            notificationCount = response.unread_count
        } catch {
            // Silently fail - notifications are not critical
            notificationCount = 0
        }
    }
}

struct SectionHeader: View {
    let title: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(color)
                .frame(width: 24, height: 24)
            Text(title)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.primary)
            Spacer()
        }
        .padding(.horizontal)
        .padding(.top, 4)
    }
}

struct QuickActionButton: View {
    let title: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack {
            Image(systemName: icon)
            Text(title)
        }
        .font(.headline)
        .foregroundColor(.white)
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            LinearGradient(
                colors: [color, color.opacity(0.8)],
                startPoint: .leading,
                endPoint: .trailing
            )
        )
        .cornerRadius(12)
        .shadow(color: color.opacity(0.3), radius: 8, x: 0, y: 4)
    }
}

struct LoginView: View {
    @ObservedObject var authService: AuthService
    @State private var email = ""
    @State private var password = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    let onLoginSuccess: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Business Dashboard")
                .font(.largeTitle)
                .fontWeight(.bold)
                .padding(.bottom, 40)
            
            VStack(alignment: .leading, spacing: 15) {
                Text("Email")
                    .font(.headline)
                TextField("Enter your email", text: $email)
                    .textFieldStyle(.roundedBorder)
                    .autocapitalization(.none)
                    .keyboardType(.emailAddress)
                
                Text("Password")
                    .font(.headline)
                SecureField("Enter your password", text: $password)
                    .textFieldStyle(.roundedBorder)
            }
            .padding()
            
            if let errorMessage = errorMessage {
                Text(errorMessage)
                    .foregroundColor(.red)
                    .font(.caption)
            }
            
            Button(action: login) {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Text("Login")
                }
            }
            .buttonStyle(.borderedProminent)
            .disabled(isLoading || email.isEmpty || password.isEmpty)
            .padding()
        }
        .padding()
    }
    
    private func login() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                _ = try await authService.login(email: email, password: password)
                await MainActor.run {
                    isLoading = false
                    onLoginSuccess()
                }
            } catch {
                await MainActor.run {
                    isLoading = false
                    errorMessage = error.localizedDescription
                }
            }
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let color: Color
    var icon: String = "circle.fill"
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 32, height: 32)
                    .background(
                        Circle()
                            .fill(color.opacity(0.3))
                    )
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 6) {
                Text(value)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.primary)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                Text(title)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.secondary)
                    .textCase(.uppercase)
                    .tracking(0.5)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: color.opacity(0.1), radius: 8, x: 0, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(color.opacity(0.2), lineWidth: 1)
        )
    }
}

#Preview {
    ContentView()
}
