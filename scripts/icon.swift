// Draws Insomnia's app icon and writes assets/AppIcon.icns.
// Usage: swift scripts/icon.swift [<preview.png>]
// The icon is the menu bar's eye, wide open, in amber on a night-blue plate.

import AppKit

/// The open eye across the width of `rect`: two lids around a pupil, as the menu bar draws it.
func drawEye(in rect: NSRect, lineWidth: CGFloat) {
  let half = (rect.width - lineWidth) / 2
  let bow = half * 0.78
  let centre = NSPoint(x: rect.midX, y: rect.midY)
  let left = NSPoint(x: centre.x - half, y: centre.y)
  let right = NSPoint(x: centre.x + half, y: centre.y)
  func controls(_ height: CGFloat) -> (NSPoint, NSPoint) {
    (NSPoint(x: left.x + half * 0.42, y: centre.y + height), NSPoint(x: right.x - half * 0.42, y: centre.y + height))
  }
  let lower = controls(-bow)
  let upper = controls(bow)
  let lids = NSBezierPath()
  lids.move(to: left)
  lids.curve(to: right, controlPoint1: upper.0, controlPoint2: upper.1)
  lids.curve(to: left, controlPoint1: lower.1, controlPoint2: lower.0)
  lids.close()
  lids.lineWidth = lineWidth
  lids.lineJoinStyle = .round
  lids.stroke()
  let radius = half * 0.33
  NSBezierPath(ovalIn: NSRect(x: centre.x - radius, y: centre.y - radius, width: 2 * radius, height: 2 * radius))
    .fill()
}

/// The icon at `pixels` square, drawn on the standard macOS grid: a rounded square inset in the canvas.
func drawIcon(pixels: Int) -> NSBitmapImageRep {
  let bitmap = NSBitmapImageRep(
    bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels, bitsPerSample: 8, samplesPerPixel: 4,
    hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
  NSGraphicsContext.saveGraphicsState()
  NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
  defer { NSGraphicsContext.restoreGraphicsState() }

  // Everything below is laid out on a 1024 point canvas.
  let transform = NSAffineTransform()
  transform.scale(by: CGFloat(pixels) / 1024)
  transform.concat()

  let plate = NSBezierPath(roundedRect: NSRect(x: 100, y: 100, width: 824, height: 824), xRadius: 185, yRadius: 185)
  NSGradient(
    starting: NSColor(srgbRed: 0.22, green: 0.23, blue: 0.40, alpha: 1),
    ending: NSColor(srgbRed: 0.08, green: 0.08, blue: 0.16, alpha: 1))!
    .draw(in: plate, angle: -90)

  // The eye in the panel's amber.
  NSColor(srgbRed: 0.98, green: 0.75, blue: 0.14, alpha: 1).set()
  drawEye(in: NSRect(x: 222, y: 222, width: 580, height: 580), lineWidth: 46)
  return bitmap
}

func write(_ bitmap: NSBitmapImageRep, to url: URL) throws {
  try bitmap.representation(using: .png, properties: [:])!.write(to: url)
}

let assets = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
  .appendingPathComponent("assets")
let iconset = FileManager.default.temporaryDirectory.appendingPathComponent("AppIcon.iconset")
try? FileManager.default.removeItem(at: iconset)
try FileManager.default.createDirectory(at: iconset, withIntermediateDirectories: true)
for points in [16, 32, 128, 256, 512] {
  try write(drawIcon(pixels: points), to: iconset.appendingPathComponent("icon_\(points)x\(points).png"))
  try write(drawIcon(pixels: points * 2), to: iconset.appendingPathComponent("icon_\(points)x\(points)@2x.png"))
}

let iconutil = Process()
iconutil.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
iconutil.arguments = ["-c", "icns", iconset.path, "-o", assets.appendingPathComponent("AppIcon.icns").path]
try iconutil.run()
iconutil.waitUntilExit()

if CommandLine.arguments.count > 1 {
  try write(drawIcon(pixels: 512), to: URL(fileURLWithPath: CommandLine.arguments[1]))
}
