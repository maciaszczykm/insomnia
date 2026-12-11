// The interface's language and its Polish text.

import AppKit

/// The language picked in the settings: "en", "pl", or nil to follow the Mac.
let languageKey = "Language"

var pickedLanguage: String? {
  let picked = settings.string(forKey: languageKey)
  return ["en", "pl"].contains(picked ?? "") ? picked : nil
}

/// The interface's language: the one picked in the settings, else Polish where the Mac's
/// languages, or the language chosen for Insomnia in System Settings, put it before English.
/// `--lang pl|en` decides it for a snapshot.
func currentLanguage() -> String {
  if let flag = CommandLine.arguments.firstIndex(of: "--lang"), CommandLine.arguments.count > flag + 1 {
    return CommandLine.arguments[flag + 1] == "pl" ? "pl" : "en"
  }
  return pickedLanguage ?? Bundle.preferredLocalizations(from: ["en", "pl"]).first ?? "en"
}

/// Whether the interface is in Polish. Set again when the language is changed in the settings.
var polish = currentLanguage() == "pl"

/// The interface's text in Polish, by its English text. The command line stays in English.
let polishText: [String: String] = [
  "Awake": "Czuwa",
  "Off": "Wyłączona",
  "Click to let your Mac sleep.": "Kliknij, aby Mac mógł zasnąć.",
  "Click to keep your Mac awake.": "Kliknij, aby Mac nie zasypiał.",
  "Your Mac and its display stay awake": "Mac i jego ekran nie zasypiają",
  "Your Mac stays awake, its display may sleep": "Mac nie zasypia, ekran może się wygasić",
  "Your Mac sleeps as usual": "Mac zasypia jak zwykle",
  "Sleeps as usual": "Zasypia jak zwykle",
  "Mac & display": "Mac i ekran",
  "Mac only": "tylko Mac",
  "Keep awake indefinitely": "Czuwaj bez limitu czasu",
  "Keep awake for 30 minutes": "Czuwaj przez 30 minut",
  "Keep awake for 1 hour": "Czuwaj przez 1 godzinę",
  "Keep awake for 2 hours": "Czuwaj przez 2 godziny",
  "Closing the lid still puts a MacBook to sleep.": "Zamknięcie pokrywy nadal usypia MacBooka.",
  "Keep display on": "Nie wygaszaj ekranu",
  "Off: the display may sleep and lock while the Mac stays awake":
    "Wyłączone: ekran może się wygasić i zablokować, a Mac dalej nie zasypia",
  "Settings": "Ustawienia",
  "Appearance": "Wygląd",
  "System": "Systemowy",
  "Dark": "Ciemny",
  "Light": "Jasny",
  "Language": "Język",
  "Auto": "Auto",
  "Open at login": "Otwieraj po zalogowaniu",
  "When opened": "Po otwarciu",
  "Whether Insomnia is on when it opens": "Czy Insomnia po otwarciu jest włączona",
  "As before": "Bez zmian",
  "On": "Włączona",
  "Shortcut": "Skrót",
  "Turns keeping awake on or off from any app": "Włącza lub wyłącza czuwanie z każdej aplikacji",
  "Another app may be using it.": "Być może używa go inna aplikacja.",
  "The Mac could not be kept awake.": "Nie udało się powstrzymać Maca przed uśpieniem.",
  "macOS refused the request.": "macOS odrzucił prośbę.",
  "Settings (⌘,)": "Ustawienia (⌘,)",
  "Close Settings": "Zamknij ustawienia",
  "Quit Insomnia": "Zakończ Insomnia",
  "Insomnia, keeping the Mac awake": "Insomnia, Mac nie zasypia",
  "Insomnia, off": "Insomnia, wyłączona",
]

/// `english` in the interface's language.
func tr(_ english: String) -> String { polish ? polishText[english] ?? english : english }
