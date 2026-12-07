// The keyboard shortcut that turns keeping awake on or off from any app: ⌃⌥I, while it is turned on.

import Carbon.HIToolbox

/// Whether ⌃⌥I works. Off unless turned on: it takes the keys from every other app.
let shortcutKey = "Shortcut"

var shortcutOn: Bool { settings.bool(forKey: shortcutKey) }

/// The shortcut as the settings name it: whole, and key by key.
let shortcutTitle = "⌃⌥I"
let shortcutKeys = ["⌃", "⌥", "I"]

private var hotKey: EventHotKeyRef?
private var hotKeyHandler: EventHandlerRef?
private var hotKeyAction: (() -> Void)?  // main thread only

/// Has ⌃⌥I run `action` from any app, or stops it with nil. Returns false if macOS would not
/// give the keys to Insomnia. Carbon's hot keys need no Accessibility permission.
@discardableResult
func setShortcut(_ action: (() -> Void)?) -> Bool {
  if let hotKey { UnregisterEventHotKey(hotKey) }
  hotKey = nil
  hotKeyAction = action
  guard action != nil else { return true }
  if hotKeyHandler == nil {
    var pressed = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
    // Carbon calls this on the main thread, where the action belongs.
    let status = InstallEventHandler(
      GetApplicationEventTarget(),
      { _, _, _ in
        hotKeyAction?()
        return noErr
      }, 1, &pressed, nil, &hotKeyHandler)
    guard status == noErr else { return false }
  }
  let id = EventHotKeyID(signature: 0x494E_534D, id: 1)  // "INSM"
  let status = RegisterEventHotKey(
    UInt32(kVK_ANSI_I), UInt32(controlKey | optionKey), id, GetApplicationEventTarget(), 0, &hotKey)
  if status != noErr { hotKey = nil }
  return status == noErr
}
