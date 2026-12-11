// The settings, shown as a compact pane in place of the main controls.

import AppKit
import SwiftUI

/// The settings: a back header with the version, and one line per setting. What a setting does
/// in more words shows when the pointer rests on it.
struct SettingsView: View {
  let settings: PanelSettings
  let actions: PanelActions
  @ViewState private var backHovered = false
  @Environment(\.colorScheme) private var scheme

  var body: some View {
    let theme = Theme.forScheme(scheme)
    VStack(alignment: .leading, spacing: 2) {
      HStack(spacing: 8) {
        Button(action: actions.showSettings) {
          HStack(spacing: 4) {
            Image(systemName: "chevron.left").font(.system(size: 11, weight: .semibold))
            Text(tr("Settings")).font(.system(size: 13, weight: .semibold))
          }
          .foregroundStyle(backHovered ? theme.accent : theme.text)
          .padding(.horizontal, 4).padding(.vertical, 3)
          .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { backHovered = $0 }
        .help(tr("Close Settings"))
        Spacer(minLength: 0)
        if let version = appVersion() {
          Text("v\(version)").font(.system(size: 11, weight: .medium)).foregroundStyle(theme.label)
            .padding(.horizontal, 7).padding(.vertical, 2)
            .background(theme.surface, in: Capsule())
            .overlay(Capsule().strokeBorder(theme.surfaceBorder, lineWidth: 0.5))
        }
      }
      .padding(.horizontal, 2).padding(.bottom, 4)

      Rectangle().fill(theme.rule).frame(height: 0.5).padding(.bottom, 4)

      ToggleLine(
        icon: "person.crop.circle", title: tr("Open at login"), on: settings.login, action: actions.toggleLogin)
      ToggleLine(
        icon: "keyboard", title: tr("Shortcut"), keys: shortcutKeys,
        note: tr("Turns keeping awake on or off from any app"), on: settings.shortcut, action: actions.toggleShortcut)
      dropdown(
        "sunrise", tr("When opened"), note: tr("Whether Insomnia is on when it opens"), id: "opening")
      dropdown("circle.lefthalf.filled", tr("Appearance"), id: "appearance")
      dropdown("globe", tr("Language"), id: "language")
    }
    .padding(.top, 2).padding(.bottom, 2)
    .overlayPreferenceValue(DropdownAnchor.self) { anchor in
      if let anchor, let open = settings.dropdown {
        GeometryReader { space in
          let button = space[anchor]
          let items = choices(open)
          let picked = CGFloat(items.firstIndex(where: \.on) ?? 0)
          let menuHeight = CGFloat(items.count) * DropdownMenu.itemHeight + 2 * DropdownMenu.inset
          let idealY = button.minY - DropdownMenu.inset - picked * DropdownMenu.itemHeight
          let clampedY = min(max(idealY, 0), max(0, space.size.height - menuHeight + 24))
          ZStack(alignment: .topTrailing) {
            // A click anywhere else in the settings puts the menu away.
            Color.clear.contentShape(Rectangle()).onTapGesture { actions.openDropdown(nil) }
            // The menu lies over its button with the picked choice where the button's text is.
            DropdownMenu(choices: items, width: button.width) { actions.openDropdown(nil) }
              .offset(x: button.maxX - space.size.width, y: clampedY)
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
    if id == "appearance" {
      let themes: [(AppAppearance, String)] = [(.system, tr("System")), (.dark, tr("Dark")), (.light, tr("Light"))]
      return themes.map { appearance, label in
        DropdownChoice(label: label, on: settings.appearance == appearance) { actions.setAppearance(appearance) }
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
    return DropdownRow(
      icon: icon, title: title, value: choices(id).first(where: \.on)?.label ?? "", note: note, open: open
    ) {
      actions.openDropdown(open ? nil : id)
    }
  }
}
