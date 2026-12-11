// The panel's Warm Amber Glass colours for Dark and Light appearances.

import AppKit
import SwiftUI

/// A colour from its hex code, such as 0x15161A.
func hex(_ value: UInt32) -> Color {
  Color(
    red: Double((value >> 16) & 0xFF) / 255, green: Double((value >> 8) & 0xFF) / 255, blue: Double(value & 0xFF) / 255)
}

/// Colour tokens for the active appearance (Warm Amber Glass in Dark or Light).
struct Theme {
  let isLight: Bool
  let text: Color
  let muted: Color
  let key: Color
  let label: Color
  let rule: Color
  let rowHover: Color
  let surface: Color
  let surfaceBorder: Color
  let menuBg: Color
  let menuBorder: Color
  let red: Color
  let redFill: Color

  // Amber awake tokens
  let accent: Color
  let accentBright: Color
  let accentMuted: Color
  let eyeAwake: Color
  let eyeOff: Color
  let orbBorderAwake: Color
  let orbBorderOff: Color
  let arcTrack: Color
  let glowColor: Color
  let washColor: Color

  // Status pill & controls
  let statusBgAwake: Color
  let statusBorderAwake: Color
  let statusBgOff: Color
  let statusBorderOff: Color
  let dotAwake: Color
  let dotOff: Color

  let durActiveAwakeBg: Color
  let durActiveAwakeBorder: Color
  let durActiveAwakeText: Color
  let durActiveOffBg: Color
  let durActiveOffBorder: Color

  let dispLitBg: Color
  let dispLitBorder: Color
  let dispLitText: Color
  let dispLitIcon: Color
  let dispBg: Color
  let dispBorder: Color

  let switchLitTrack: Color
  let switchLitThumb: Color
  let switchMutedOnTrack: Color
  let switchOffTrack: Color
  let switchThumb: Color

  let panelOpaqueFill: LinearGradient
  let panelVibrantFill: LinearGradient
  let panelRim: LinearGradient
  let orbAwakeFill: RadialGradient
  let orbOffFill: RadialGradient
  let orbHoverOffFill: Color

  static func forScheme(_ scheme: ColorScheme) -> Theme {
    scheme == .light ? .light : .dark
  }

  static let dark = Theme(
    isLight: false,
    text: hex(0xF4F4F8),
    muted: Color.white.opacity(0.56),
    key: hex(0xD4D5E0),
    label: hex(0x8E91A0),
    rule: Color.white.opacity(0.12),
    rowHover: Color.white.opacity(0.08),
    surface: Color.white.opacity(0.08),
    surfaceBorder: Color.white.opacity(0.14),
    menuBg: hex(0x181920),
    menuBorder: Color.white.opacity(0.16),
    red: hex(0xFCA5A5),
    redFill: hex(0xF87171).opacity(0.20),
    accent: hex(0xFBBF24),
    accentBright: hex(0xFDE68A),
    accentMuted: hex(0xFEF3C7),
    eyeAwake: hex(0xFDE68A),
    eyeOff: hex(0x9CA3AF),
    orbBorderAwake: hex(0xFCD34D),
    orbBorderOff: Color.white.opacity(0.18),
    arcTrack: hex(0xFCD34D).opacity(0.28),
    glowColor: hex(0xFBBF24).opacity(0.36),
    washColor: hex(0xFBBF24).opacity(0.20),
    statusBgAwake: hex(0xFBBF24).opacity(0.14),
    statusBorderAwake: hex(0xFDE047).opacity(0.34),
    statusBgOff: Color.white.opacity(0.07),
    statusBorderOff: Color.white.opacity(0.12),
    dotAwake: hex(0xFBBF24),
    dotOff: hex(0x6B7280),
    durActiveAwakeBg: hex(0xFBBF24).opacity(0.20),
    durActiveAwakeBorder: hex(0xFDE047).opacity(0.45),
    durActiveAwakeText: hex(0xFDE68A),
    durActiveOffBg: Color.white.opacity(0.13),
    durActiveOffBorder: Color.white.opacity(0.20),
    dispLitBg: hex(0xFBBF24).opacity(0.12),
    dispLitBorder: hex(0xFDE047).opacity(0.38),
    dispLitText: hex(0xFEF3C7),
    dispLitIcon: hex(0xFCD34D),
    dispBg: Color.white.opacity(0.06),
    dispBorder: Color.white.opacity(0.12),
    switchLitTrack: hex(0xFBBF24),
    switchLitThumb: hex(0x16171E),
    switchMutedOnTrack: Color.white.opacity(0.30),
    switchOffTrack: Color.white.opacity(0.16),
    switchThumb: .white,
    panelOpaqueFill: LinearGradient(
      colors: [hex(0x22242E), hex(0x111218)], startPoint: .topLeading, endPoint: .bottomTrailing),
    panelVibrantFill: LinearGradient(
      colors: [hex(0x22242E).opacity(0.72), hex(0x101117).opacity(0.82)], startPoint: .topLeading,
      endPoint: .bottomTrailing),
    panelRim: LinearGradient(
      colors: [Color.white.opacity(0.28), Color.white.opacity(0.10)], startPoint: .top, endPoint: .bottom),
    orbAwakeFill: RadialGradient(
      stops: [
        .init(color: Color.white.opacity(0.24), location: 0),
        .init(color: hex(0xFBBF24).opacity(0.18), location: 0.42),
        .init(color: hex(0x12100E).opacity(0.48), location: 1),
      ],
      center: UnitPoint(x: 0.30, y: 0.22), startRadius: 2, endRadius: 56),
    orbOffFill: RadialGradient(
      stops: [
        .init(color: Color.white.opacity(0.12), location: 0),
        .init(color: Color.white.opacity(0.03), location: 0.58),
        .init(color: Color.black.opacity(0.24), location: 1),
      ],
      center: UnitPoint(x: 0.32, y: 0.22), startRadius: 2, endRadius: 54),
    orbHoverOffFill: Color.white.opacity(0.12)
  )

  static let light = Theme(
    isLight: true,
    text: hex(0x18181B),
    muted: hex(0x64748B),
    key: hex(0x27272A),
    label: hex(0x64748B),
    rule: Color.black.opacity(0.10),
    rowHover: Color.black.opacity(0.06),
    surface: Color.white.opacity(0.62),
    surfaceBorder: Color.black.opacity(0.09),
    menuBg: hex(0xFAF9F6),
    menuBorder: Color.black.opacity(0.12),
    red: hex(0xDC2626),
    redFill: hex(0xEF4444).opacity(0.13),
    accent: hex(0xD97706),
    accentBright: hex(0xB45309),
    accentMuted: hex(0x78350F),
    eyeAwake: hex(0x92400E),
    eyeOff: hex(0x71717A),
    orbBorderAwake: hex(0xD97706),
    orbBorderOff: Color.black.opacity(0.14),
    arcTrack: hex(0xD97706).opacity(0.28),
    glowColor: hex(0xD97706).opacity(0.24),
    washColor: hex(0xFBBF24).opacity(0.28),
    statusBgAwake: hex(0xFBBF24).opacity(0.20),
    statusBorderAwake: hex(0xD97706).opacity(0.32),
    statusBgOff: Color.black.opacity(0.05),
    statusBorderOff: Color.black.opacity(0.09),
    dotAwake: hex(0xD97706),
    dotOff: hex(0xA1A1AA),
    durActiveAwakeBg: hex(0xFBBF24).opacity(0.22),
    durActiveAwakeBorder: hex(0xD97706).opacity(0.34),
    durActiveAwakeText: hex(0x92400E),
    durActiveOffBg: Color.white.opacity(0.88),
    durActiveOffBorder: Color.black.opacity(0.09),
    dispLitBg: hex(0xFBBF24).opacity(0.18),
    dispLitBorder: hex(0xD97706).opacity(0.32),
    dispLitText: hex(0x78350F),
    dispLitIcon: hex(0xD97706),
    dispBg: Color.white.opacity(0.52),
    dispBorder: Color.black.opacity(0.08),
    switchLitTrack: hex(0xD97706),
    switchLitThumb: .white,
    switchMutedOnTrack: hex(0xA1A1AA),
    switchOffTrack: hex(0xD4D4D8),
    switchThumb: .white,
    panelOpaqueFill: LinearGradient(
      colors: [hex(0xFFFFFF), hex(0xF4F2ED)], startPoint: .topLeading, endPoint: .bottomTrailing),
    panelVibrantFill: LinearGradient(
      colors: [Color.white.opacity(0.74), hex(0xF8F6F2).opacity(0.82)], startPoint: .topLeading,
      endPoint: .bottomTrailing),
    panelRim: LinearGradient(
      colors: [Color.white.opacity(0.95), Color.black.opacity(0.10)], startPoint: .top, endPoint: .bottom),
    orbAwakeFill: RadialGradient(
      stops: [
        .init(color: Color.white.opacity(0.88), location: 0),
        .init(color: hex(0xFDE68A).opacity(0.82), location: 0.42),
        .init(color: hex(0xF59E0B).opacity(0.42), location: 1),
      ],
      center: UnitPoint(x: 0.30, y: 0.22), startRadius: 2, endRadius: 56),
    orbOffFill: RadialGradient(
      stops: [
        .init(color: Color.white.opacity(0.92), location: 0),
        .init(color: hex(0xE4E4E7).opacity(0.68), location: 1),
      ],
      center: UnitPoint(x: 0.32, y: 0.22), startRadius: 2, endRadius: 54),
    orbHoverOffFill: Color.white.opacity(0.82)
  )
}
