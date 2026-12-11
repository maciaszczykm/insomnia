// The app's delegate: what it keeps, and how it starts. What it does is in the Keeper+ files.

import AppKit
import SwiftUI

/// The panel's window. A borderless window refuses the keyboard unless told otherwise.
final class PanelWindow: NSPanel {
  override var canBecomeKey: Bool { true }
}

/// What the `insomnia` command sends to the running app, as distributed notifications.
let turnOnNotification = Notification.Name("\(appIdentifier).on")
let turnOffNotification = Notification.Name("\(appIdentifier).off")

/// What the command opens the app with when it was not running and is to keep the Mac awake.
let turnOnArgument = "--turn-on"

final class Keeper: NSObject, NSApplicationDelegate, NSWindowDelegate {
  var statusItem: NSStatusItem!
  var window: PanelWindow?  // set while the panel is open
  var hosting: NSHostingView<PanelView>?
  var monitors: [Any] = []
  var settingsShown = false  // while the panel shows the settings
  var dropdown: String?  // the id of the setting whose menu is open
  var lastClose = Date.distantPast
  let power = PowerHold()
  var awakeDuration: AwakeDuration = .forever
  var awakeUntil: Date?  // set while awake for a timed duration
  var awakeTimer: Timer?  // fires at awakeUntil to turn Insomnia off
  var panelRefreshTimer: Timer?  // refreshes countdown while the panel is open
  var eyeOpen: CGFloat = 0  // 0 while the menu bar's eye is shut, 1 while it is open
  var eyeAnimation: Timer?

  func applicationDidFinishLaunching(_ notification: Notification) {
    // Positions count from the right edge of the screen, so a large one puts the icon left of the
    // other menu bar icons. Only set once: after that macOS remembers where the user drags it.
    let positionKey = "NSStatusItem Preferred Position Insomnia"
    if UserDefaults.standard.object(forKey: positionKey) == nil {
      UserDefaults.standard.set(10_000, forKey: positionKey)
    }
    statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    statusItem.autosaveName = "Insomnia"
    statusItem.button?.image = menuBarFrame(open: 0)
    statusItem.button?.target = self
    statusItem.button?.action = #selector(clicked)
    statusItem.button?.sendAction(on: [.leftMouseDown, .rightMouseDown])

    // As the settings say: by default awake again if it was on when it last quit.
    setAwake(
      awakeAtStart(whenOpened(), left: keepAwake(), askedOn: CommandLine.arguments.contains(turnOnArgument)))

    if shortcutOn { setShortcut { [weak self] in self?.toggleAwake() } }

    // `insomnia on` and `insomnia off` in a terminal reach the running app this way.
    for (name, awake) in [(turnOnNotification, true), (turnOffNotification, false)] {
      DistributedNotificationCenter.default().addObserver(
        forName: name, object: nil, queue: .main
      ) { [weak self] _ in
        self?.setAwake(awake)
      }
    }
  }
}
