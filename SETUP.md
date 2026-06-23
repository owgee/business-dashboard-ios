# Quick Setup Guide - Run iOS App in Simulator

## Step-by-Step Instructions

### 1. Create Xcode Project

1. **Open Xcode** (must be Xcode 14+)

2. **Create New Project:**
   - `File` → `New` → `Project...`
   - Select **"App"** (iOS tab)
   - Click **Next**

3. **Configure:**
   - Product Name: `BusinessDashboard`
   - Team: (Select your Apple Developer team)
   - Organization Identifier: `com.yourcompany` (or your domain)
   - Interface: **SwiftUI** ⚠️
   - Language: **Swift**
   - Minimum iOS: **16.0** ⚠️
   - Uncheck "Use Core Data"
   - Click **Next**

4. **Save Location:**
   - Navigate to: `/Users/owdengodson/Documents/PROJECTS/business-dashboard-ios/`
   - **IMPORTANT:** Save it here, but Xcode will create a subfolder
   - Click **Create**

### 2. Add Swift Files to Project

1. **In Xcode Project Navigator** (left sidebar), you'll see:
   - `BusinessDashboardApp.swift` (default)
   - `ContentView.swift` (default)

2. **Delete the default files:**
   - Right-click each → `Delete` → `Move to Trash`

3. **Add our Swift files:**
   - In Finder, go to `/Users/owdengodson/Documents/PROJECTS/business-dashboard-ios/`
   - Select ALL `.swift` files:
     - `BusinessDashboardApp.swift`
     - `ContentView.swift`
     - `InvoiceListView.swift`
     - `InvoiceDetailView.swift`
     - `AuthService.swift`
     - `Invoice.swift`
     - `InvoiceDetail.swift`
     - `InvoiceSummary.swift`
   - **Drag them** into Xcode's Project Navigator (into the `BusinessDashboard` folder)
   - In the dialog:
     - ✅ Check "Copy items if needed"
     - ✅ Check "Add to targets: BusinessDashboard"
     - Click **Finish**

### 3. Configure App Transport Security (for localhost)

1. In Xcode, click on **`BusinessDashboard`** (blue project icon, top of left sidebar)

2. Select the **`BusinessDashboard`** target (under TARGETS)

3. Click **`Info`** tab

4. Expand **`App Transport Security Settings`** (or add it if missing):
   - Click **`+`** button
   - Select **`App Transport Security Settings`** (Dictionary)

5. Inside it, add:
   - **`Allow Arbitrary Loads`** = **YES** (Boolean)
   - **`Exception Domains`** (Dictionary)
     - Inside Exception Domains, add **`localhost`** (Dictionary)
       - Inside localhost: **`NSExceptionAllowsInsecureHTTPLoads`** = **YES** (Boolean)

### 4. Update API URLs (if needed)

**For iOS Simulator (default):**
- Files already use `http://localhost:8000/api` ✅
- No changes needed if testing in simulator

**For Physical iPhone/iPad:**
- Find your Mac's IP: Open Terminal, run:
  ```bash
  ifconfig | grep "inet " | grep -v 127.0.0.1
  ```
- Look for something like `192.168.1.100`
- Update these files:
  - `AuthService.swift` - line 15: Change `localhost` to your Mac's IP
  - `ContentView.swift` - line 18: Change `localhost` to your Mac's IP
  - `InvoiceListView.swift` - line 12: Change `localhost` to your Mac's IP
  - `InvoiceDetailView.swift` - line 18: Change `localhost` to your Mac's IP

### 5. Start Laravel Server

Open Terminal and run:
```bash
cd /Users/owdengodson/Documents/PROJECTS/crm.owden.site
php artisan serve
```

You should see: `Starting Laravel development server: http://127.0.0.1:8000`

### 6. Run the App!

1. **In Xcode:**
   - Select a simulator (top toolbar): Choose **iPhone 14 Pro** or similar
   - Press **⌘R** (or click the Play button ▶️)

2. **The app will:**
   - Launch in simulator
   - Show login screen
   - Use any valid email/password from your CRM database

3. **Test Flow:**
   - Login → See invoice summary
   - Tap "View All Invoices" → See list
   - Tap an invoice → See details
   - Tap "Resend Invoice" or "Send Payment Reminder" → See success message

## Troubleshooting

**"Could not connect to server"**
- Make sure Laravel server is running (`php artisan serve`)
- Check that port 8000 is not blocked

**"401 Unauthorized" or login fails**
- Verify email/password exists in your CRM database
- Check Laravel logs: `storage/logs/laravel.log`

**App crashes on launch**
- Make sure all Swift files are added to the target
- Check Xcode console for errors (bottom panel)

**Network errors on physical device**
- Update API URLs to use your Mac's IP address (not localhost)
- Make sure iPhone and Mac are on same WiFi network

## What's Implemented

✅ Login/Authentication  
✅ Invoice Summary Dashboard  
✅ Invoice List  
✅ Invoice Detail View  
✅ Resend Invoice  
✅ Send Payment Reminder  

## Next Steps (Optional)

The domain tracking features (Increments 14-17) can be added later if needed. The core invoice functionality is complete!

