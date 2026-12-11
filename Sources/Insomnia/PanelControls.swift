// The panel's small parts: buttons, switches, a setting's line, a dropdown and its menu.

import AppKit
import SwiftUI

/// A small circular symbol button that lights up under the pointer.
struct IconButton: View {
  let symbol: String
  let help: String
  var destructive = false
  var size: CGFloat = 24
  var iconSize: CGFloat = 12
  let action: () -> Void
  @ViewState private var hovered = false
  @Environment(\.colorScheme) private var scheme

  var body: some View {
    let theme = Theme.forScheme(scheme)
    Button(action: action) {
      Image(systemName: symbol)
        .font(.system(size: iconSize, weight: .medium))
        .foregroundStyle(hovered ? (destructive ? theme.red : theme.text) : theme.muted)
        .frame(width: size, height: size)
        .background(hovered ? (destructive ? theme.redFill : theme.rowHover) : Color.clear, in: Circle())
        .contentShape(Circle())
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
  @Environment(\.colorScheme) private var scheme

  var body: some View {
    let theme = Theme.forScheme(scheme)
    let track = on ? (active ? theme.switchLitTrack : theme.switchMutedOnTrack) : theme.switchOffTrack
    let thumb = (on && active) ? theme.switchLitThumb : theme.switchThumb
    Capsule().fill(track).frame(width: 30 * scale, height: 18 * scale)
      .overlay(alignment: on ? .trailing : .leading) {
        Circle().fill(thumb).frame(width: 14 * scale, height: 14 * scale)
          .shadow(color: Color.black.opacity(theme.isLight ? 0.14 : 0.25), radius: 1, y: 0.5)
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
  @Environment(\.colorScheme) private var scheme

  var body: some View {
    let theme = Theme.forScheme(scheme)
    HStack(spacing: 8) {
      Image(systemName: icon).font(.system(size: 11, weight: .medium)).foregroundStyle(theme.key)
        .frame(width: 22, height: 22).background(theme.surface, in: RoundedRectangle(cornerRadius: 6))
        .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(theme.surfaceBorder, lineWidth: 0.5))
      Text(title).font(.system(size: 13)).foregroundStyle(theme.text).lineLimit(1)
      HStack(spacing: 3) {
        ForEach(keys, id: \.self) { key in
          Text(key).font(.system(size: 11, weight: .medium)).foregroundStyle(theme.key)
            .frame(minWidth: 18, minHeight: 18)
            .background(theme.surface, in: RoundedRectangle(cornerRadius: 5))
            .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(theme.surfaceBorder, lineWidth: 0.5))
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
  @Environment(\.colorScheme) private var scheme

  var body: some View {
    let theme = Theme.forScheme(scheme)
    Button(action: action) {
      HStack(spacing: 8) {
        SettingLabel(icon: icon, title: title, keys: keys)
        Spacer(minLength: 0)
        Switch(on: on)
      }
      .padding(.horizontal, 6).padding(.vertical, 5)
      .background(hovered ? theme.rowHover : Color.clear, in: RoundedRectangle(cornerRadius: 8))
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
  @Environment(\.colorScheme) private var scheme

  var body: some View {
    let theme = Theme.forScheme(scheme)
    HStack(spacing: 8) {
      SettingLabel(icon: icon, title: title)
      Spacer(minLength: 0)
      Button(action: action) {
        HStack(spacing: 5) {
          Text(value).font(.system(size: 12, weight: .medium)).foregroundStyle(theme.text)
          Image(systemName: "chevron.up.chevron.down").font(.system(size: 9, weight: .semibold))
            .foregroundStyle(theme.muted)
        }
        .padding(.horizontal, 10).frame(height: DropdownMenu.itemHeight)
        .background(theme.surface, in: RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(theme.surfaceBorder, lineWidth: 0.5))
        .contentShape(Rectangle())
      }
      .buttonStyle(.plain)
      .anchorPreference(key: DropdownAnchor.self, value: .bounds) { open ? $0 : nil }
    }
    .padding(.horizontal, 6).padding(.vertical, 4)
    .background(hovered ? theme.rowHover : Color.clear, in: RoundedRectangle(cornerRadius: 8))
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
  @Environment(\.colorScheme) private var scheme

  var body: some View {
    let theme = Theme.forScheme(scheme)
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
    .background(theme.menuBg, in: RoundedRectangle(cornerRadius: 9))
    .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(theme.menuBorder, lineWidth: 0.5))
    .shadow(color: .black.opacity(theme.isLight ? 0.16 : 0.45), radius: 10, y: 4)
  }
}

/// One choice in a dropdown's menu, lit under the pointer.
struct DropdownItem: View {
  let choice: DropdownChoice
  let action: () -> Void
  @ViewState private var hovered = false
  @Environment(\.colorScheme) private var scheme

  var body: some View {
    let theme = Theme.forScheme(scheme)
    Button(action: action) {
      HStack(spacing: 6) {
        Image(systemName: "checkmark").font(.system(size: 9, weight: .bold)).foregroundStyle(theme.accent)
          .opacity(choice.on ? 1 : 0)
        Text(choice.label).font(.system(size: 12, weight: choice.on ? .medium : .regular))
          .foregroundStyle(choice.on ? theme.text : theme.key)
        Spacer(minLength: 0)
      }
      .padding(.leading, 8).padding(.trailing, 12).frame(height: DropdownMenu.itemHeight)
      .background(hovered ? theme.rowHover : Color.clear, in: RoundedRectangle(cornerRadius: 6))
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .onHover { hovered = $0 }
  }
}
