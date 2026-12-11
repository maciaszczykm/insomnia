// What the panel shows and what its controls do.

import AppKit
import ServiceManagement

/// What Insomnia is doing, as the panel shows it.
struct PanelState: Equatable {
  var awake = keepAwake()
  var display = keepDisplayOn()
  var duration: AwakeDuration = .forever
  var remaining: TimeInterval? = nil  // set while awake with a timed duration

  /// Fraction of the timed duration remaining, from 0 to 1, or nil when not timed.
  var progress: Double? {
    guard awake, let remaining, let total = duration.seconds, total > 0 else { return nil }
    return min(max(remaining / total, 0), 1)
  }

  /// Which of the two it is, in a word.
  var title: String { tr(awake ? "Awake" : "Off") }

  /// What a click on the eye would do, and what no click here does.
  var hint: String {
    tr(awake ? "Click to let your Mac sleep." : "Click to keep your Mac awake.") + " "
      + tr("Closing the lid still puts a MacBook to sleep.")
  }

  /// Short status line shown in the pill beneath the eye.
  var statusPill: String {
    guard awake else { return "\(title) · \(tr("Sleeps as usual"))" }
    if let remaining, duration.seconds != nil {
      return "\(title) · \(formatRemaining(remaining))"
    }
    return "\(title) · \(tr(display ? "Mac & display" : "Mac only"))"
  }

  /// What that means for the Mac, in a line.
  var note: String {
    guard awake else { return tr("Your Mac sleeps as usual") }
    if let remaining, duration.seconds != nil {
      let scope = tr(display ? "Mac & display" : "Mac only")
      return "\(formatRemaining(remaining)) · \(scope)"
    }
    return tr(display ? "Your Mac and its display stay awake" : "Your Mac stays awake, its display may sleep")
  }
}

/// What the panel's controls do; the menu bar item supplies these.
struct PanelActions {
  var toggleAwake: () -> Void = {}
  var toggleDisplay: () -> Void = {}
  var selectDuration: (AwakeDuration) -> Void = { _ in }
  var showSettings: () -> Void = {}  // shows the settings, or hides them
  var toggleLogin: () -> Void = {}
  var toggleShortcut: () -> Void = {}
  var setWhenOpened: (Opening) -> Void = { _ in }
  var setAppearance: (AppAppearance) -> Void = { _ in }
  var openDropdown: (String?) -> Void = { _ in }  // opens a setting's menu by its id, or puts it away
  var setLanguage: (String?) -> Void = { _ in }
  var quit: () -> Void = {}
}

/// The settings as the panel shows them.
struct PanelSettings {
  var login = SMAppService.mainApp.status == .enabled
  var shortcut = shortcutOn
  var opening = whenOpened()
  var appearance = appAppearance()
  var language = pickedLanguage  // nil follows the Mac
  var dropdown: String? = nil  // the id of the setting whose menu is open
}
