// Showing, hiding and redrawing the panel, and its keys.

import AppKit
import SwiftUI

extension Keeper {
  func toggle() {
    if window != nil { return hide() }
    // A click on the icon while the panel is open may close it first; do not open it again.
    if Date().timeIntervalSince(lastClose) > 0.25 { show() }
  }

  func show() {
    guard let button = statusItem.button, let anchor = button.window else { return }
    settingsShown = false
    dropdown = nil

    let hosting = NSHostingView(rootView: makePanelView())
    let size = hosting.fittingSize
    let window = PanelWindow(
      contentRect: NSRect(origin: .zero, size: size), styleMask: [.borderless, .nonactivatingPanel],
      backing: .buffered, defer: false)
    window.isOpaque = false
    window.backgroundColor = .clear
    window.hasShadow = true
    window.level = .popUpMenu
    window.collectionBehavior = [.transient, .ignoresCycle, .fullScreenAuxiliary]
    window.isReleasedWhenClosed = false
    window.contentView = hosting
    window.delegate = self
    self.window = window
    applyWindowAppearance()

    // Under the icon, left edges aligned, and kept on the screen.
    var origin = NSPoint(x: anchor.frame.minX, y: anchor.frame.minY - 5 - size.height)
    if let screen = anchor.screen?.visibleFrame {
      origin.x = max(screen.minX + 8, min(origin.x, screen.maxX - size.width - 8))
    }
    // The panel fades in while it settles down into place.
    let settles = panelMoves
    let frame = NSRect(origin: origin, size: size)
    window.setFrame(settles ? frame.offsetBy(dx: 0, dy: 6) : frame, display: true)
    window.alphaValue = settles ? 0 : 1
    self.window = window
    self.hosting = hosting
    window.makeKeyAndOrderFront(nil)
    if settles {
      NSAnimationContext.runAnimationGroup { context in
        context.duration = 0.2
        context.timingFunction = CAMediaTimingFunction(name: .easeOut)
        window.animator().alphaValue = 1
        window.animator().setFrame(frame, display: true)
      }
    }
    DispatchQueue.main.async { button.highlight(true) }
    syncPanelRefreshTimer()

    // A click anywhere outside the panel closes it. Clicks in other apps only reach a global monitor.
    if let monitor = NSEvent.addGlobalMonitorForEvents(
      matching: [.leftMouseDown, .rightMouseDown], handler: { [weak self] _ in self?.hide() })
    {
      monitors.append(monitor)
    }
    if let monitor = NSEvent.addLocalMonitorForEvents(
      matching: [.keyDown],
      handler: { [weak self] event in
        guard let self, event.window === self.window else { return event }
        return self.handleKey(event) ? nil : event
      })
    {
      monitors.append(monitor)
    }
  }

  func hide() {
    guard let window else { return }
    self.window = nil  // first: closing makes the window give up the keyboard, which calls back here
    hosting = nil
    monitors.forEach(NSEvent.removeMonitor)
    monitors = []
    panelRefreshTimer?.invalidate()
    panelRefreshTimer = nil
    lastClose = Date()
    window.orderOut(nil)
    statusItem.button?.highlight(false)
  }

  func windowDidResignKey(_ notification: Notification) {
    hide()
  }

  /// Redraws the panel, if it is open, keeping its top left corner in place if its height changes.
  func render() {
    guard let window, let hosting else { return }
    hosting.rootView = makePanelView()
    let size = hosting.fittingSize
    if size != window.frame.size {
      window.setFrame(
        NSRect(x: window.frame.minX, y: window.frame.maxY - size.height, width: size.width, height: size.height),
        display: true)
      window.invalidateShadow()
    }
  }

  /// Keeps the countdown label and progress ring fresh while the panel is open on a timed session.
  func syncPanelRefreshTimer() {
    panelRefreshTimer?.invalidate()
    panelRefreshTimer = nil
    guard window != nil, awakeUntil != nil else { return }
    let timer = Timer(timeInterval: 15, repeats: true) { [weak self] _ in
      self?.render()
    }
    RunLoop.main.add(timer, forMode: .common)
    panelRefreshTimer = timer
  }

  /// Applies the user's chosen appearance (system, dark, or light) to the open panel window.
  func applyWindowAppearance() {
    guard let window else { return }
    switch appAppearance() {
    case .system: window.appearance = nil
    case .dark: window.appearance = NSAppearance(named: .darkAqua)
    case .light: window.appearance = NSAppearance(named: .aqua)
    }
  }

  func makePanelView() -> PanelView {
    let awake = power.held != nil
    let remaining = awake ? awakeUntil.map { max(0, $0.timeIntervalSinceNow) } : nil
    return PanelView(
      state: PanelState(awake: awake, display: keepDisplayOn(), duration: awakeDuration, remaining: remaining),
      actions: PanelActions(
        toggleAwake: { [weak self] in self?.toggleAwake() },
        toggleDisplay: { [weak self] in self?.toggleDisplay() },
        selectDuration: { [weak self] duration in self?.selectDuration(duration) },
        showSettings: { [weak self] in self?.showSettings() },
        toggleLogin: { [weak self] in self?.toggleLogin() },
        toggleShortcut: { [weak self] in self?.toggleShortcut() },
        setWhenOpened: { [weak self] opening in self?.setWhenOpened(opening) },
        setAppearance: { [weak self] appearance in self?.setAppearance(appearance) },
        openDropdown: { [weak self] id in self?.openDropdown(id) },
        setLanguage: { [weak self] language in self?.setLanguage(language) },
        quit: { NSApp.terminate(nil) }),
      appearance: appAppearance(),
      settings: settingsShown ? PanelSettings(dropdown: dropdown) : nil)
  }

  /// The panel's keys: space or return to turn Insomnia on or off, ⌘, for the settings, escape
  /// to close. Returns whether the key was used.
  func handleKey(_ event: NSEvent) -> Bool {
    let command = event.modifierFlags.contains(.command)
    switch event.keyCode {
    case 53:  // escape puts an open menu away first, then the settings, then the panel
      if dropdown != nil { openDropdown(nil) } else if settingsShown { showSettings() } else { hide() }
    case 36, 76, 49:  // return, enter, space
      toggleAwake()
    default:
      let key = event.charactersIgnoringModifiers ?? ""
      if command, key == "," {
        showSettings()
      } else if command, key == "q" {
        NSApp.terminate(nil)
      } else {
        return false
      }
    }
    return true
  }
}
