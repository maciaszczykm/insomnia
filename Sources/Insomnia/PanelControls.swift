// The panel's small parts: buttons, switches, a setting's line, a dropdown and its menu.

import AppKit
import SwiftUI

/// A small symbol button that lights up under the pointer.
struct IconButton: View {
  let symbol: String
  let help: String
  var destructive = false
  let action: () -> Void
  @ViewState private var hovered = false

  var body: some View {
    Button(action: action) {
      Image(systemName: symbol)
        .font(.system(size: 13))
        .foregroundStyle(hovered ? (destructive ? Palette.red : Palette.text) : Palette.muted)
        .frame(width: 26, height: 26)
        .background(
          hovered ? (destructive ? Palette.red.opacity(0.14) : Color.white.opacity(0.08)) : Color.clear,
          in: RoundedRectangle(cornerRadius: 7)
        )
        .contentShape(RoundedRectangle(cornerRadius: 7))
    }
    .buttonStyle(.plain)
    .onHover { hovered = $0 }
    .help(help)
  }
}

/// A switch, amber while it is on and active. It only shows: the line it stands on is the button.
struct Switch: View {
  let on: Bool
  var scale: CGFloat = 1
  var active = true

  var body: some View {
    let track = on ? (active ? Palette.amber : hex(0x4B4E5C)) : Palette.border
    let thumb = (on && active) ? Palette.panel : Palette.key
    Capsule().fill(track).frame(width: 30 * scale, height: 18 * scale)
      .overlay(alignment: on ? .trailing : .leading) {
        Circle().fill(thumb).frame(width: 14 * scale, height: 14 * scale)
          .padding(2 * scale)
      }
      .animation(turning, value: on)
  }
}

/// A setting's icon and name, with the keys it stands for, if any, written as key caps.
struct SettingLabel: View {
  let icon: String
  let title: String
  var keys: [String] = []

  var body: some View {
    HStack(spacing: 8) {
      Image(systemName: icon).font(.system(size: 11, weight: .medium)).foregroundStyle(Palette.key)
        .frame(width: 22, height: 22).background(Palette.surface, in: RoundedRectangle(cornerRadius: 6))
      Text(title).font(.system(size: 13)).foregroundStyle(Palette.text).lineLimit(1)
      HStack(spacing: 3) {
        ForEach(keys, id: \.self) { key in
          Text(key).font(.system(size: 11, weight: .medium)).foregroundStyle(Palette.key)
            .frame(minWidth: 18, minHeight: 18)
            .background(Palette.surface, in: RoundedRectangle(cornerRadius: 5))
            .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(Color.white.opacity(0.10), lineWidth: 0.5))
        }
      }
    }
  }
}

/// A setting's line and a switch. The whole line is the button. What the setting does in more
/// words shows when the pointer rests on it.
struct ToggleLine: View {
  let icon: String
  let title: String
  var keys: [String] = []
  var note: String? = nil
  let on: Bool
  let action: () -> Void
  @ViewState private var hovered = false

  var body: some View {
    Button(action: action) {
      HStack(spacing: 8) {
        SettingLabel(icon: icon, title: title, keys: keys)
        Spacer(minLength: 0)
        Switch(on: on)
      }
      .padding(.horizontal, 6).padding(.vertical, 5)
      .background(hovered ? Palette.rowHover : Color.clear, in: RoundedRectangle(cornerRadius: 8))
      .contentShape(RoundedRectangle(cornerRadius: 8))
    }
    .buttonStyle(.plain)
    .onHover { hovered = $0 }
    .help(note ?? "")
  }
}

/// A setting's line with a dropdown button, highlighted under the pointer.
struct DropdownRow: View {
  let icon: String
  let title: String
  let value: String
  var note: String? = nil
  let open: Bool
  let action: () -> Void
  @ViewState private var hovered = false

  var body: some View {
    HStack(spacing: 8) {
      SettingLabel(icon: icon, title: title)
      Spacer(minLength: 0)
      Button(action: action) {
        HStack(spacing: 5) {
          Text(value).font(.system(size: 12, weight: .medium)).foregroundStyle(Palette.text)
          Image(systemName: "chevron.up.chevron.down").font(.system(size: 9, weight: .semibold))
            .foregroundStyle(Palette.key)
        }
        .padding(.horizontal, 10).frame(height: DropdownMenu.itemHeight)
        .background(Palette.surface, in: RoundedRectangle(cornerRadius: 8))
        .contentShape(Rectangle())
      }
      .buttonStyle(.plain)
      .anchorPreference(key: DropdownAnchor.self, value: .bounds) { open ? $0 : nil }
    }
    .padding(.horizontal, 6).padding(.vertical, 4)
    .background(hovered ? Palette.rowHover : Color.clear, in: RoundedRectangle(cornerRadius: 8))
    .contentShape(RoundedRectangle(cornerRadius: 8))
    .onHover { hovered = $0 }
    .help(note ?? "")
  }
}

/// One of a dropdown's choices.
struct DropdownChoice {
  let label: String
  let on: Bool  // the one picked
  let choose: () -> Void
}

/// Where the open dropdown's button is, for its menu to be laid over it.
struct DropdownAnchor: PreferenceKey {
  static let defaultValue: Anchor<CGRect>? = nil
  static func reduce(value: inout Anchor<CGRect>?, nextValue: () -> Anchor<CGRect>?) { value = value ?? nextValue() }
}

/// A dropdown's open menu, in the panel's colours: the choices, a tick by the one picked.
struct DropdownMenu: View {
  static let itemHeight: CGFloat = 24
  static let inset: CGFloat = 3

  let choices: [DropdownChoice]
  let width: CGFloat  // at least its button's
  let close: () -> Void

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      ForEach(choices.indices, id: \.self) { index in
        DropdownItem(choice: choices[index]) {
          close()
          choices[index].choose()
        }
      }
    }
    .padding(Self.inset)
    .frame(minWidth: width)
    .fixedSize()
    .background(Palette.panel, in: RoundedRectangle(cornerRadius: 9))
    .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(Palette.border, lineWidth: 0.5))
    .shadow(color: .black.opacity(0.45), radius: 10, y: 4)
  }
}

/// One choice in a dropdown's menu, lit under the pointer.
struct DropdownItem: View {
  let choice: DropdownChoice
  let action: () -> Void
  @ViewState private var hovered = false

  var body: some View {
    Button(action: action) {
      HStack(spacing: 6) {
        Image(systemName: "checkmark").font(.system(size: 9, weight: .bold)).foregroundStyle(Palette.amber)
          .opacity(choice.on ? 1 : 0)
        Text(choice.label).font(.system(size: 12, weight: choice.on ? .medium : .regular))
          .foregroundStyle(choice.on ? Palette.text : Palette.key)
        Spacer(minLength: 0)
      }
      .padding(.leading, 8).padding(.trailing, 12).frame(height: DropdownMenu.itemHeight)
      .background(hovered ? Palette.lit : Color.clear, in: RoundedRectangle(cornerRadius: 6))
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .onHover { hovered = $0 }
  }
}
