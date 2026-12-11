// The eye: the menu bar item's image, open while the Mac is kept awake and shut while it is not.

import AppKit

/// Where `value` is between `start` and `end`, as 0 to 1.
func phase(_ value: CGFloat, from start: CGFloat, to end: CGFloat) -> CGFloat {
  min(max((value - start) / (end - start), 0), 1)
}

/// The point at `t`, from 0 to 1, along the curve from `start` to `end` bent by two control points.
func curvePoint(_ start: NSPoint, _ control1: NSPoint, _ control2: NSPoint, _ end: NSPoint, at t: CGFloat) -> NSPoint {
  let u = 1 - t
  let (a, b, c, d) = (u * u * u, 3 * u * u * t, 3 * u * t * t, t * t * t)
  return NSPoint(
    x: a * start.x + b * control1.x + c * control2.x + d * end.x,
    y: a * start.y + b * control1.y + c * control2.y + d * end.y)
}

/// Draws the eye across the width of `rect`, in the colour that is set. At `open` 1 it is wide
/// open: two lids around a pupil. As `open` falls the upper lid comes down over the pupil, and
/// at 0 it lies on the lower one, with lashes under it.
func drawEye(in rect: NSRect, open: CGFloat, lineWidth: CGFloat) {
  let open = min(max(open, 0), 1)
  let half = (rect.width - lineWidth) / 2
  let bow = half * 0.78  // how far a lid's control points stand off the line between the corners
  // A shut eye is all below that line, so it is drawn a little higher to stay in the middle.
  let centre = NSPoint(x: rect.midX, y: rect.midY + (1 - open) * bow * 0.3)
  let left = NSPoint(x: centre.x - half, y: centre.y)
  let right = NSPoint(x: centre.x + half, y: centre.y)
  func controls(_ height: CGFloat) -> (NSPoint, NSPoint) {
    (NSPoint(x: left.x + half * 0.42, y: centre.y + height), NSPoint(x: right.x - half * 0.42, y: centre.y + height))
  }
  let lower = controls(-bow)
  let upper = controls(bow * (2 * open - 1))

  let lids = NSBezierPath()
  lids.move(to: left)
  lids.curve(to: right, controlPoint1: upper.0, controlPoint2: upper.1)
  lids.curve(to: left, controlPoint1: lower.1, controlPoint2: lower.0)
  lids.close()
  lids.lineWidth = lineWidth
  lids.lineJoinStyle = .round

  // The pupil shows only between the lids.
  if open > 0 {
    NSGraphicsContext.saveGraphicsState()
    lids.addClip()
    let radius = half * 0.33
    NSBezierPath(ovalIn: NSRect(x: centre.x - radius, y: centre.y - radius, width: 2 * radius, height: 2 * radius))
      .fill()
    NSGraphicsContext.restoreGraphicsState()
  }
  lids.stroke()

  // The lashes grow out of the lower lid over the second half of the eye's shutting.
  let shut = phase(1 - open, from: 0.5, to: 1)
  guard shut > 0 else { return }
  let lashes = NSBezierPath()
  lashes.lineWidth = lineWidth
  lashes.lineCapStyle = .round
  let above = NSPoint(x: centre.x, y: centre.y + half * 0.6)  // they point away from here
  for t in [0.2, 0.5, 0.8] {
    let root = curvePoint(left, lower.0, lower.1, right, at: t)
    let away = NSPoint(x: root.x - above.x, y: root.y - above.y)
    let length = half * 0.36 * shut / hypot(away.x, away.y)
    lashes.move(to: root)
    lashes.line(to: NSPoint(x: root.x + away.x * length, y: root.y + away.y * length))
  }
  lashes.stroke()
}

/// The eye as an image of `size`, anywhere between shut (0) and open (1). A template, so that
/// whatever shows it gives it the colour.
func eyeImage(open: CGFloat, size: NSSize, lineWidth: CGFloat) -> NSImage {
  let image = NSImage(size: size, flipped: false) { rect in
    NSColor.black.set()
    drawEye(in: rect, open: open, lineWidth: lineWidth)
    return true
  }
  image.isTemplate = true
  return image
}

/// The menu bar item: the eye, open while the Mac is kept awake. In between, it is a frame of
/// the eye opening or shutting. Every frame has the same size, so the item never moves its
/// neighbours, and macOS colours it like the other menu bar items.
func menuBarFrame(open: CGFloat) -> NSImage {
  let image = eyeImage(open: open, size: NSSize(width: 17, height: 20), lineWidth: 1.3)
  image.accessibilityDescription = tr(open > 0.5 ? "Insomnia, keeping the Mac awake" : "Insomnia, off")
  return image
}
