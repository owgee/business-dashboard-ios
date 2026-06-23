# Business Dashboard iOS App

Lightweight iOS app for business management that connects to the Laravel CRM.

## Quick Start - Run in Simulator/Device

### Option 1: Create New Xcode Project (Recommended)

1. **Open Xcode** (Xcode 14+ required for iOS 16+)

2. **Create New Project:**

   - File → New → Project
   - Choose **"App"** template
   - Click Next

3. **Configure Project:**

   - Product Name: `BusinessDashboard`
   - Team: Select your team
   - Organization Identifier: `com.yourcompany` (or your domain)
   - Interface: **SwiftUI**
   - Language: **Swift**
   - Minimum iOS: **16.0**
   - Uncheck "Use Core Data" and "Include Tests" (optional)
   - Click Next

4. **Save Location:**

   - Navigate to `/Users/owdengodson/Documents/PROJECTS/business-dashboard-ios/`
   - **IMPORTANT:** Uncheck "Create Git repository" if you don't want one
   - Click Create

5. **Replace Default Files:**

   - Delete the default `ContentView.swift` and `BusinessDashboardApp.swift` from Xcode
   - In Finder, copy all `.swift` files from this directory into the Xcode project
   - Drag them into Xcode's Project Navigator (left sidebar)
   - Make sure "Copy items if needed" is checked
   - Add to target: `BusinessDashboard`

6. **Configure Info.plist for Localhost:**

   - The `Info.plist` in this directory has `NSAppTransportSecurity` settings
   - In Xcode, open `Info.plist` and add:
     - Key: `App Transport Security Settings` (Dictionary)
     - Inside it: `Allow Arbitrary Loads` = YES
     - And: `Exception Domains` (Dictionary) → `localhost` (Dictionary) → `NSExceptionAllowsInsecureHTTPLoads` = YES

7. **Update API URL for Simulator:**

   - For iOS Simulator, use `http://localhost:8000`
   - For Physical Device, use your Mac's IP address (e.g., `http://192.168.1.100:8000`)
   - Update the `baseURL` in `AuthService.swift` and `apiURL` in `ContentView.swift`

8. **Run:**
   - Select a simulator (iPhone 14 Pro or similar)
   - Press ⌘R or click the Play button
   - The app should launch!

### Option 2: Use Swift Package (Alternative)

If you prefer, you can create the project manually and just copy the Swift files.

## Project Structure

```
BusinessDashboard/
├── BusinessDashboardApp.swift    # App entry point
├── ContentView.swift              # Main view with summary & login
├── InvoiceListView.swift          # Invoice list
├── InvoiceDetailView.swift        # Invoice detail
├── AuthService.swift              # Authentication service
├── Invoice.swift                  # Invoice list model
├── InvoiceDetail.swift            # Invoice detail model
├── InvoiceSummary.swift           # Summary model
└── Info.plist                     # App configuration
```

## API Configuration

**For iOS Simulator:**

- Base URL: `http://localhost:8000/api`

**For Physical Device:**

- Find your Mac's IP: `ifconfig | grep "inet " | grep -v 127.0.0.1`
- Base URL: `http://YOUR_MAC_IP:8000/api`
- Update in `AuthService.swift` and all view files

## Testing

1. **Start Laravel Server:**

   ```bash
   cd /Users/owdengodson/Documents/PROJECTS/crm.owden.site
   php artisan serve
   ```

2. **Login Credentials:**

   - Use any valid user email/password from your CRM database
   - The app will authenticate and fetch invoice data

3. **Test Flow:**
   - Launch app → Login screen
   - Enter credentials → See invoice summary
   - Tap "View All Invoices" → See list
   - Tap an invoice → See details

## Troubleshooting

- **"Could not connect" error:** Make sure Laravel server is running on port 8000
- **401 Unauthorized:** Check that login credentials are correct
- **Network errors on device:** Update API URLs to use your Mac's IP address, not localhost
