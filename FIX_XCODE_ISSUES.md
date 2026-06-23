# Fix Xcode Question Marks (?) and Build Errors

## Quick Fix Steps

### 1. Remove Default Item.swift File

The `Item.swift` file is a default SwiftData file that's not needed and might cause conflicts.

**In Xcode:**
1. In Project Navigator (left sidebar), find `Item.swift`
2. Right-click → **Delete**
3. Choose **"Move to Trash"** (not "Remove Reference")

### 2. Check File Target Membership

Make sure all Swift files are added to the target:

1. Select **each Swift file** in Project Navigator (one at a time):
   - `BusinessDashboardApp.swift`
   - `ContentView.swift`
   - `AuthService.swift`
   - `Invoice.swift`
   - `InvoiceDetail.swift`
   - `InvoiceDetailView.swift`
   - `InvoiceListView.swift`
   - `InvoiceSummary.swift`

2. In the **File Inspector** (right sidebar, first tab):
   - Under **"Target Membership"**
   - ✅ Check **"BusinessDashboard"** (should be checked)
   - If unchecked, check it

### 3. Clean Build Folder

1. In Xcode menu: **Product** → **Clean Build Folder** (or press **⌘⇧K**)
2. Wait for it to finish

### 4. Check for Duplicate Files

If you see question marks, there might be duplicate file references:

1. In Project Navigator, look for files with **red text** or **question marks**
2. Right-click the file → **Delete**
3. Choose **"Remove Reference"** (not "Move to Trash")
4. Then re-add the file:
   - Right-click the `BusinessDashboard` folder (blue folder icon)
   - **Add Files to "BusinessDashboard"...**
   - Navigate to: `/Users/owdengodson/Documents/PROJECTS/business-dashboard-ios/BusinessDashboard/BusinessDashboard/`
   - Select the file
   - ✅ Check "Copy items if needed"
   - ✅ Check "Add to targets: BusinessDashboard"
   - Click **Add**

### 5. Verify Project Structure

Your project should look like this in Xcode:

```
BusinessDashboard (project)
├── BusinessDashboard (target)
│   ├── BusinessDashboardApp.swift ✅
│   ├── ContentView.swift ✅
│   ├── AuthService.swift ✅
│   ├── Invoice.swift ✅
│   ├── InvoiceDetail.swift ✅
│   ├── InvoiceDetailView.swift ✅
│   ├── InvoiceListView.swift ✅
│   ├── InvoiceSummary.swift ✅
│   ├── Assets.xcassets
│   └── Info.plist
├── BusinessDashboardTests
└── BusinessDashboardUITests
```

### 6. Check Build Errors

1. Open the **Issue Navigator** (⌘5) or look at the bottom panel
2. Read the error messages
3. Common issues:

**Error: "Cannot find 'X' in scope"**
- File might not be added to target (see step 2)

**Error: "Duplicate symbol"**
- You have duplicate files (see step 4)

**Error: "No such module 'SwiftUI'"**
- Make sure you're building for iOS 16.0+ (check target settings)

### 7. Fix Info.plist for Localhost

1. Select **BusinessDashboard** project (blue icon, top of sidebar)
2. Select **BusinessDashboard** target
3. Go to **Info** tab
4. Add **App Transport Security Settings**:
   - Click **+** button
   - Add: `App Transport Security Settings` (Dictionary)
   - Inside it, add: `Allow Arbitrary Loads` = **YES**
   - Add: `Exception Domains` (Dictionary)
     - Inside it, add: `localhost` (Dictionary)
       - Inside localhost: `NSExceptionAllowsInsecureHTTPLoads` = **YES**

### 8. Try Building Again

1. Press **⌘B** to build (don't run yet)
2. Fix any errors that appear
3. Once build succeeds, press **⌘R** to run

## If Still Having Issues

### Option A: Start Fresh (Recommended if nothing works)

1. **Close Xcode**
2. **Delete the project folder:**
   ```bash
   rm -rf /Users/owdengodson/Documents/PROJECTS/business-dashboard-ios/BusinessDashboard
   ```
3. **Recreate project** following SETUP.md
4. **This time, be careful:**
   - When adding files, make sure "Add to targets" is checked
   - Delete Item.swift immediately after creating project

### Option B: Check Specific Error

Run this command and share the output:
```bash
cd /Users/owdengodson/Documents/PROJECTS/business-dashboard-ios/BusinessDashboard
xcodebuild -project BusinessDashboard.xcodeproj -scheme BusinessDashboard -destination 'platform=iOS Simulator,name=iPhone 15' clean build 2>&1 | grep -i error
```

## Common Error Messages & Fixes

**"Value of type 'X' has no member 'Y'"**
- Usually means a file isn't being compiled (not in target)

**"Ambiguous use of 'X'"**
- Duplicate definitions (check for duplicate files)

**"Cannot find type 'X' in scope"**
- File with that type isn't in target membership

**"Command CompileSwift failed"**
- Syntax error in one of the Swift files
- Check the error message for which file and line

