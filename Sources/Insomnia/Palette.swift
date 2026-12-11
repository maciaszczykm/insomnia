// The panel's colours. It is always dark, whatever the system appearance.

import AppKit
import SwiftUI

/// A colour from its hex code, such as 0x15161A.
func hex(_ value: UInt32) -> Color {
  Color(
    red: Double((value >> 16) & 0xFF) / 255, green: Double((value >> 8) & 0xFF) / 255, blue: Double(value & 0xFF) / 255)
}

enum Palette {
  static let panel = hex(0x15161A)
  static let border = hex(0x2E3038)
  static let text = hex(0xECECF0)
  static let muted = hex(0x7C7E8A)
  static let key = hex(0xC9CAD6)
  static let label = hex(0x8B8D9A)
  static let lit = hex(0x24262E)  // a line under the pointer, an icon's plate, the eye's disc while off
  static let rule = Color.white.opacity(0.08)
  static let rowHover = Color.white.opacity(0.06)
  static let surface = Color.white.opacity(0.07)
  static let red = hex(0xF87171)
  // Amber is the colour of being awake: the open eye and its ring, a switch that is on.
  static let amber = hex(0xFBBF24)
  static let amberLight = hex(0xFDE68A)  // where the footer's name lightens to
  static let amberMuted = hex(0xB5AA92)  // the line under the eye while awake

  /// The panel's opaque fill for snapshots: a little lighter at the top.
  static let panelFill = LinearGradient(colors: [hex(0x1B1C22), hex(0x121317)], startPoint: .top, endPoint: .bottom)

  /// The panel's dark tint over native macOS vibrancy.
  static let panelVibrantFill = LinearGradient(
    colors: [hex(0x1C1D24).opacity(0.84), hex(0x121318).opacity(0.90)], startPoint: .top, endPoint: .bottom)

  /// The fill of the eye's disc while awake: a warm radial amber sheen.
  static let eyeTint = RadialGradient(
    stops: [
      .init(color: hex(0xFDE047).opacity(0.24), location: 0),
      .init(color: hex(0xF59E0B).opacity(0.14), location: 0.48),
      .init(color: hex(0x1C1812).opacity(0.78), location: 1),
    ],
    center: UnitPoint(x: 0.34, y: 0.24), startRadius: 2, endRadius: 56)

  /// The fill of the eye's disc while off: a subtle top sheen over obsidian.
  static let eyeOffFill = RadialGradient(
    colors: [Color.white.opacity(0.06), hex(0x24262E).opacity(0.65)],
    center: UnitPoint(x: 0.5, y: 0.22), startRadius: 2, endRadius: 54)

  /// The ring around the eye while awake: amber, fading towards the far side.
  static let eyeOutline = LinearGradient(
    colors: [amber.opacity(0.9), amber.opacity(0.32)], startPoint: .topLeading, endPoint: .bottomTrailing)
}
