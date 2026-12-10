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
  static let rule = hex(0x2A2C33)
  static let red = hex(0xF87171)
  // Amber is the colour of being awake: the open eye and its ring, a switch that is on.
  static let amber = hex(0xFBBF24)
  static let amberLight = hex(0xFDE68A)  // where the footer's name lightens to
  static let amberMuted = hex(0xA89E85)  // the line under the eye while awake

  /// The panel's own fill: a little lighter at the top.
  static let panelFill = LinearGradient(colors: [hex(0x1B1C22), hex(0x121317)], startPoint: .top, endPoint: .bottom)

  /// The fill of the eye's disc while awake: amber that fades from its top left to the far side.
  static let eyeTint = LinearGradient(
    stops: [
      .init(color: hex(0x4A3C1A), location: 0), .init(color: hex(0x2F2816), location: 0.55),
      .init(color: hex(0x221F18), location: 1),
    ],
    startPoint: .topLeading, endPoint: .bottomTrailing)

  /// The ring around the eye while awake: amber, fading towards the far side.
  static let eyeOutline = LinearGradient(
    colors: [amber, amber.opacity(0.3)], startPoint: .topLeading, endPoint: .bottomTrailing)
}
