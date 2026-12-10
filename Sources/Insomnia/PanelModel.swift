// What the panel shows and what its controls do.

import AppKit
import ServiceManagement

/// What Insomnia is doing, as the panel shows it.
struct PanelState: Equatable {
  var awake = keepAwake()
  var display = keepDisplayOn()

  /// Which of the two it is, in a word.
  var title: String { tr(awake ? "Awake" : "Off") }

  /// What a click on the eye would do, and what no click here does.
  var hint: String {
    tr(awake ? "Click to let your Mac sleep." : "Click to keep your Mac awake.") + " "
      + tr("Closing the lid still puts a MacBook to sleep.")
  }

  /// What that means for the Mac, in a line.
  var note: String {
    guard awake else { return tr("Your Mac sleeps as usual") }
    return tr(display ? "Your Mac and its display stay awake" : "Your Mac stays awake, its display may sleep")
  }
}

/// What the panel's controls do; the menu bar item supplies these.
struct PanelActions {
  var toggleAwake: () -> Void = {}
  var toggleDisplay: () -> Void = {}
  var showSettings: () -> Void = {}  // shows the settings, or hides them
  var toggleLogin: () -> Void = {}
  var toggleShortcut: () -> Void = {}
  var setWhenOpened: (Opening) -> Void = { _ in }
  var openDropdown: (String?) -> Void = { _ in }  // opens a setting's menu by its id, or puts it away
  var setLanguage: (String?) -> Void = { _ in }
  var quit: () -> Void = {}
}

/// The settings as the panel shows them.
struct PanelSettings {
  var login = SMAppService.mainApp.status == .enabled
  var shortcut = shortcutOn
  var opening = whenOpened()
  var language = pickedLanguage  // nil follows the Mac
  var dropdown: String? = nil  // the id of the setting whose menu is open
}
