// Turning Insomnia on and off, and the menu bar's eye that shows which it is.

import AppKit

extension Keeper {
  /// A click on the menu bar item opens the panel. The other mouse button, or a click with ⌥
  /// or ⌃ held, turns Insomnia on or off at once.
  @objc func clicked() {
    let event = NSApp.currentEvent
    let direct =
      event?.type == .rightMouseDown || event?.modifierFlags.contains(.option) == true
      || event?.modifierFlags.contains(.control) == true
    if direct {
      hide()
      toggleAwake()
    } else {
      toggle()
    }
  }

  @objc func toggleAwake() {
    setAwake(!keepAwake())
  }

  func setAwake(_ awake: Bool) {
    settings.set(awake, forKey: keepAwakeKey)
    apply()
  }

  func toggleDisplay() {
    settings.set(!keepDisplayOn(), forKey: keepDisplayOnKey)
    apply()
  }

  /// Holds what the settings ask for, then shows it in the menu bar and the panel. If macOS
  /// refuses, Insomnia goes back to off and says so.
  func apply() {
    if !power.hold(wantedHold(awake: keepAwake(), display: keepDisplayOn())) {
      settings.set(false, forKey: keepAwakeKey)
      power.hold(nil)
      let alert = NSAlert()
      alert.messageText = tr("The Mac could not be kept awake.")
      alert.informativeText = tr("macOS refused the request.")
      NSApp.activate(ignoringOtherApps: true)
      alert.runModal()
    }
    animateEye(to: power.held == nil ? 0 : 1)
    render()
  }

  /// Plays the menu bar's eye towards shut (0) or open (1), one frame per tick. The change is
  /// instant when Reduce Motion is on.
  func animateEye(to target: CGFloat) {
    eyeAnimation?.invalidate()
    eyeAnimation = nil
    let draw = { [weak self] in
      guard let self else { return }
      self.statusItem.button?.image = menuBarFrame(open: self.eyeOpen)
    }
    guard eyeOpen != target, !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion else {
      eyeOpen = target
      return draw()
    }
    let duration = 0.3
    let rate = 1.0 / 60
    let timer = Timer(timeInterval: rate, repeats: true) { [weak self] timer in
      guard let self else { return timer.invalidate() }
      let step = CGFloat(rate / duration)
      self.eyeOpen = target > self.eyeOpen ? min(self.eyeOpen + step, target) : max(self.eyeOpen - step, target)
      draw()
      if self.eyeOpen == target {
        timer.invalidate()
        self.eyeAnimation = nil
      }
    }
    RunLoop.main.add(timer, forMode: .common)
    eyeAnimation = timer
  }
}
