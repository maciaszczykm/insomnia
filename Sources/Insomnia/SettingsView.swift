// The settings, which open in the panel above its footer.

import AppKit
import SwiftUI

/// The settings: one line per setting, led by its icon. What a setting does in more words shows
/// when the pointer rests on it.
struct SettingsView: View {
  let settings: PanelSettings
  let actions: PanelActions

  var body: some View {
    VStack(alignment: .leading, spacing: 2) {
      Text(tr("Settings")).font(.system(size: 11, weight: .medium)).foregroundStyle(Palette.label)
        .padding(.bottom, 4)
      ToggleLine(
        icon: "person.crop.circle", title: tr("Open at login"), on: settings.login, action: actions.toggleLogin)
      ToggleLine(
        icon: "keyboard", title: tr("Shortcut"), keys: shortcutKeys,
        note: tr("Turns keeping awake on or off from any app"), on: settings.shortcut, action: actions.toggleShortcut)
      dropdown(
        "sunrise", tr("When opened"), note: tr("Whether Insomnia is on when it opens"), id: "opening")
      dropdown("globe", tr("Language"), id: "language")
      Text(["Insomnia", appVersion()].compactMap { $0 }.joined(separator: " "))
        .font(.system(size: 11)).foregroundStyle(Palette.muted).padding(.top, 6)
    }
    .padding(.horizontal, 6).padding(.top, 10).padding(.bottom, 2)
    .overlayPreferenceValue(DropdownAnchor.self) { anchor in
      if let anchor, let open = settings.dropdown {
        GeometryReader { space in
          let button = space[anchor]
          let items = choices(open)
          let picked = CGFloat(items.firstIndex(where: \.on) ?? 0)
          ZStack(alignment: .topTrailing) {
            // A click anywhere else in the settings puts the menu away.
            Color.clear.contentShape(Rectangle()).onTapGesture { actions.openDropdown(nil) }
            // The menu lies over its button with the picked choice where the button's text is.
            DropdownMenu(choices: items, width: button.width) { actions.openDropdown(nil) }
              .offset(
                x: button.maxX - space.size.width,
                y: button.minY - DropdownMenu.inset - picked * DropdownMenu.itemHeight)
          }
        }
      }
    }
  }

  /// What a dropdown offers, by its id.
  private func choices(_ id: String) -> [DropdownChoice] {
    if id == "opening" {
      let openings: [(Opening, String)] = [(.asLeft, tr("As before")), (.on, tr("On")), (.off, tr("Off"))]
      return openings.map { opening, label in
        DropdownChoice(label: label, on: settings.opening == opening) { actions.setWhenOpened(opening) }
      }
    }
    // Each language is named in itself, so that either can be found from the other.
    return [(nil, tr("Auto")), ("en", "English"), ("pl", "Polski")].map { language, label in
      DropdownChoice(label: label, on: settings.language == language) { actions.setLanguage(language) }
    }
  }

  /// A setting's line with the choice picked, which opens a menu of the others.
  private func dropdown(_ icon: String, _ title: String, note: String? = nil, id: String) -> some View {
    let open = settings.dropdown == id
    return HStack(spacing: 8) {
      SettingLabel(icon: icon, title: title)
      Spacer(minLength: 0)
      Button(action: { actions.openDropdown(open ? nil : id) }) {
        HStack(spacing: 5) {
          Text(choices(id).first(where: \.on)?.label ?? "").font(.system(size: 12, weight: .medium))
            .foregroundStyle(Palette.text)
          Image(systemName: "chevron.up.chevron.down").font(.system(size: 9, weight: .semibold))
            .foregroundStyle(Palette.key)
        }
        .padding(.horizontal, 10).frame(height: DropdownMenu.itemHeight)
        .background(Palette.lit, in: RoundedRectangle(cornerRadius: 8))
        .contentShape(Rectangle())
      }
      .buttonStyle(.plain)
      .anchorPreference(key: DropdownAnchor.self, value: .bounds) { open ? $0 : nil }
    }
    .padding(.vertical, 3).contentShape(Rectangle())
    .help(note ?? "")
  }
}
