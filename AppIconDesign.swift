//
//  AppIconDesign.swift
//  Business Dashboard
//
//  Dashboard Grid Icon Design - Reference for app icon
//  This can be used to generate the actual icon assets
//

import SwiftUI

struct DashboardGridIcon: View {
    var size: CGFloat = 1024 // Standard iOS icon size
    var cornerRadius: CGFloat = 0.22 // iOS icon corner radius ratio
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [
                    Color(red: 0.2, green: 0.4, blue: 0.9),   // Deep blue
                    Color(red: 0.3, green: 0.5, blue: 0.95)    // Lighter blue
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            // Dashboard grid
            VStack(spacing: size * 0.08) {
                HStack(spacing: size * 0.08) {
                    GridSquare(color: .white.opacity(0.9), size: size * 0.25)
                    GridSquare(color: .white.opacity(0.7), size: size * 0.25)
                    GridSquare(color: .white.opacity(0.9), size: size * 0.25)
                }
                
                HStack(spacing: size * 0.08) {
                    GridSquare(color: .white.opacity(0.7), size: size * 0.25)
                    GridSquare(color: .white.opacity(0.9), size: size * 0.25)
                    GridSquare(color: .white.opacity(0.7), size: size * 0.25)
                }
                
                HStack(spacing: size * 0.08) {
                    GridSquare(color: .white.opacity(0.9), size: size * 0.25)
                    GridSquare(color: .white.opacity(0.7), size: size * 0.25)
                    GridSquare(color: .white.opacity(0.9), size: size * 0.25)
                }
            }
            .padding(size * 0.15)
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * cornerRadius))
    }
}

struct GridSquare: View {
    let color: Color
    let size: CGFloat
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.15)
                .fill(color)
            
            // Inner lines to show it's a chart/grid cell
            VStack(spacing: size * 0.08) {
                HStack(spacing: size * 0.08) {
                    Rectangle()
                        .fill(color.opacity(0.3))
                        .frame(width: size * 0.15, height: size * 0.15)
                    Rectangle()
                        .fill(color.opacity(0.3))
                        .frame(width: size * 0.15, height: size * 0.15)
                }
                HStack(spacing: size * 0.08) {
                    Rectangle()
                        .fill(color.opacity(0.3))
                        .frame(width: size * 0.15, height: size * 0.15)
                    Rectangle()
                        .fill(color.opacity(0.3))
                        .frame(width: size * 0.15, height: size * 0.15)
                }
            }
        }
        .frame(width: size, height: size)
    }
}

// Export view with save functionality
struct IconExportView: View {
    @State private var showingShareSheet = false
    @State private var exportImage: UIImage?
    
    var body: some View {
        VStack(spacing: 30) {
            Text("Namna App Icon")
                .font(.title)
                .fontWeight(.bold)
            
            // Icon preview
            DashboardGridIcon(size: 300)
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(20)
            
            VStack(spacing: 15) {
                Button(action: {
                    exportIcon(size: 1024)
                }) {
                    HStack {
                        Image(systemName: "square.and.arrow.down")
                        Text("Export 1024x1024 (App Store)")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }
                
                Button(action: {
                    exportIcon(size: 512)
                }) {
                    HStack {
                        Image(systemName: "square.and.arrow.down")
                        Text("Export 512x512")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue.opacity(0.8))
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }
            }
            .padding(.horizontal)
            
            Text("Tap export, then use the share button to save to Photos or Files")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding()
        }
        .padding()
        .sheet(isPresented: $showingShareSheet) {
            if let image = exportImage {
                ShareSheet(activityItems: [image])
            }
        }
    }
    
    private func exportIcon(size: CGFloat) {
        // For large sizes, render at scale to avoid memory issues
        let scale: CGFloat = size > 512 ? 2.0 : 1.0
        let renderSize = size / scale
        
        let iconView = DashboardGridIcon(size: renderSize)
        let renderer = ImageRenderer(content: iconView)
        renderer.scale = scale // Use scale to get higher resolution
        
        // Give it a moment to render
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            if let uiImage = renderer.uiImage {
                // If we rendered at smaller size with scale, resize to exact size
                if scale > 1.0 {
                    let resized = resizeImage(uiImage, to: CGSize(width: size, height: size))
                    exportImage = resized
                } else {
                    exportImage = uiImage
                }
                showingShareSheet = true
            }
        }
    }
    
    private func resizeImage(_ image: UIImage, to size: CGSize) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
    }
}

// Share sheet helper
struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(
            activityItems: activityItems,
            applicationActivities: nil
        )
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// Preview for design reference
struct AppIconDesign_Previews: PreviewProvider {
    static var previews: some View {
        // Export view for easy access
        IconExportView()
        
        // Original previews
        // VStack(spacing: 40) {
        //     // Large icon preview
        //     DashboardGridIcon(size: 200)
        //     
        //     // Small icon preview (home screen size)
        //     DashboardGridIcon(size: 60)
        // }
        // .padding()
        // .background(Color.gray.opacity(0.1))
    }
}

