// Where the app's settings are kept, and the two that say what it does.

import Foundation

let appIdentifier = "io.github.maciaszczykm.insomnia"

/// The app's settings. The `insomnia` command, run through its link, has no identifier of its
/// own, so it opens the app's settings by name; the app itself may not open its own that way.
let settings: UserDefaults =
  Bundle.main.bundleIdentifier == appIdentifier ? .standard : UserDefaults(suiteName: appIdentifier) ?? .standard

/// What a setting is read from: the app's settings, or a plain dictionary in the tests, which
/// then write nothing to this Mac.
protocol SettingsSource {
  func object(forKey key: String) -> Any?
}

extension UserDefaults: SettingsSource {}

extension Dictionary: SettingsSource where Key == String, Value == Any {
  func object(forKey key: String) -> Any? { self[key] }
}

/// Whether the Mac is kept awake. Off until turned on, and remembered between starts.
let keepAwakeKey = "KeepAwake"

func keepAwake(in source: SettingsSource = settings) -> Bool {
  source.object(forKey: keepAwakeKey) as? Bool ?? false
}

/// Whether the display is kept on as well while the Mac is kept awake. On unless turned off;
/// while off, the display may sleep and lock, and the Mac goes on working behind it.
let keepDisplayOnKey = "KeepDisplayOn"

func keepDisplayOn(in source: SettingsSource = settings) -> Bool {
  source.object(forKey: keepDisplayOnKey) as? Bool ?? true
}
