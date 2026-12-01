import Foundation
import AppKit
import CoreGraphics

let inputPath = "/Users/york/.gemini/antigravity/brain/9915a2c2-d631-41aa-8e13-b6a824eaa032/.user_uploaded/media_1787193131149.jpg"
guard let nsImage = NSImage(contentsOfFile: inputPath),
      let cgImage = nsImage.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
    print("Failed to load source image")
    exit(1)
}

let srcW = cgImage.width
let srcH = cgImage.height

guard let colorSpace = CGColorSpace(name: CGColorSpace.sRGB),
      let srcCtx = CGContext(
        data: nil,
        width: srcW,
        height: srcH,
        bitsPerComponent: 8,
        bytesPerRow: srcW * 4,
        space: colorSpace,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
      ) else {
    exit(1)
}

srcCtx.draw(cgImage, in: CGRect(x: 0, y: 0, width: srcW, height: srcH))
guard let srcBitmap = srcCtx.makeImage() else { exit(1) }

// Crop strictly to the inner blue/cyan gradient card (inside the silver bevel border)
let cropRect = CGRect(x: 333, y: 99, width: 354, height: 367)
guard let croppedInner = srcBitmap.cropping(to: cropRect) else {
    print("Failed to crop inner blue card")
    exit(1)
}

// Master 1024x1024
let masterSize = 1024
guard let masterCtx = CGContext(
    data: nil,
    width: masterSize,
    height: masterSize,
    bitsPerComponent: 8,
    bytesPerRow: masterSize * 4,
    space: colorSpace,
    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
) else { exit(1) }

masterCtx.interpolationQuality = .high

// Apply macOS standard squircle clip path
let cornerRadius = CGFloat(masterSize) * 0.224
let iconRect = CGRect(x: 0, y: 0, width: masterSize, height: masterSize)
let path = CGPath(roundedRect: iconRect, cornerWidth: cornerRadius, cornerHeight: cornerRadius, transform: nil)

masterCtx.addPath(path)
masterCtx.clip()

// Draw the inner blue image filling the 1024x1024 canvas
masterCtx.draw(croppedInner, in: iconRect)

guard let masterImage = masterCtx.makeImage() else { exit(1) }

// Save master PNG
let masterRep = NSBitmapImageRep(cgImage: masterImage)
let masterData = masterRep.representation(using: .png, properties: [:])!
let masterPath = "/Users/york/work_repository/iRightMouse/build/icon_1024.png"
try masterData.write(to: URL(fileURLWithPath: masterPath))

// Create .iconset directory
let iconsetDir = "/Users/york/work_repository/iRightMouse/build/AppIcon.iconset"
try? FileManager.default.removeItem(atPath: iconsetDir)
try FileManager.default.createDirectory(atPath: iconsetDir, withIntermediateDirectories: true)

let sizes: [(name: String, size: Int)] = [
    ("icon_16x16.png", 16),
    ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32),
    ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128),
    ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256),
    ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512),
    ("icon_512x512@2x.png", 1024)
]

for item in sizes {
    guard let ctx = CGContext(
        data: nil,
        width: item.size,
        height: item.size,
        bitsPerComponent: 8,
        bytesPerRow: item.size * 4,
        space: colorSpace,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ) else { continue }
    
    ctx.interpolationQuality = .high
    let r = CGRect(x: 0, y: 0, width: item.size, height: item.size)
    let cRadius = CGFloat(item.size) * 0.224
    let p = CGPath(roundedRect: r, cornerWidth: cRadius, cornerHeight: cRadius, transform: nil)
    ctx.addPath(p)
    ctx.clip()
    
    ctx.draw(masterImage, in: r)
    
    if let img = ctx.makeImage() {
        let rep = NSBitmapImageRep(cgImage: img)
        if let data = rep.representation(using: .png, properties: [:]) {
            let outPath = "\(iconsetDir)/\(item.name)"
            try data.write(to: URL(fileURLWithPath: outPath))
        }
    }
}

print("✅ Iconset generated successfully with pure blue gradient!")
