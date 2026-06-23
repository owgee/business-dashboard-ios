# App Name & Icon Guide

## App Name: **Namna**

**Meaning**: "Way/Manner" in Swahili  
**Pronunciation**: Nahm-nah  
**Why**: Represents "the way" to manage your business - simple, memorable, and meaningful.

### Alternative Swahili Names (if you want to consider):
- **Jukwaa** - "Platform"
- **Mfumo** - "System"
- **Dashibodi** - "Dashboard" (direct translation)
- **Kituo** - "Hub/Station"

---

## Icon Design: Dashboard Grid

### Design Concept
A 3x3 grid of squares on a blue gradient background, representing:
- **Analytics/Dashboard** - The grid layout suggests data visualization
- **Organization** - Structured, professional appearance
- **Modern** - Clean, minimalist design

### Color Scheme
- **Background**: Deep blue gradient (professional, trustworthy)
- **Grid Squares**: White with varying opacity (creates depth)
- **Inner Details**: Subtle grid lines within each square

### Technical Specs
- **Size**: 1024x1024px (iOS standard)
- **Corner Radius**: ~22% (iOS standard rounded corners)
- **Format**: PNG with transparency

### Implementation
1. The `AppIconDesign.swift` file contains a SwiftUI preview of the icon
2. Export the design at 1024x1024px
3. Use an icon generator tool (like [AppIcon.co](https://www.appicon.co)) to create all required sizes:
   - 20pt @2x, @3x (40x40, 60x60)
   - 29pt @2x, @3x (58x58, 87x87)
   - 40pt @2x, @3x (80x80, 120x120)
   - 60pt @2x, @3x (120x120, 180x180)
   - 1024x1024 (App Store)

### To Update App Name in Xcode:
1. Open the project in Xcode
2. Select the project in the navigator
3. Go to the "General" tab
4. Update "Display Name" to "Namna"
5. Update "Bundle Identifier" if needed (e.g., `com.yourcompany.namna`)

### To Add Icon in Xcode:
1. In Xcode, select `Assets.xcassets` in the navigator
2. Select "AppIcon"
3. Drag and drop the generated icon sizes into the appropriate slots
4. Or use the `AppIconDesign.swift` preview to export the design

---

## Design Reference
See `AppIconDesign.swift` for a live SwiftUI preview of the icon design.

