import Foundation
import Testing

@testable import Insomnia

/// These set the interface's language, which is one value for the whole process, so they run
/// one after another. Nothing outside this suite may depend on the language.
@Suite(.serialized) struct LanguageTests {
  func inLanguage(polish wanted: Bool, _ body: () -> Void) {
    let before = polish
    polish = wanted
    defer { polish = before }
    body()
  }

  @Test func textIsLookedUpByItsEnglish() {
    inLanguage(polish: false) { #expect(tr("Settings") == "Settings") }
    inLanguage(polish: true) { #expect(tr("Settings") == "Ustawienia") }
  }

  @Test func textWithNoTranslationStaysEnglish() {
    inLanguage(polish: true) { #expect(tr("Not in the table") == "Not in the table") }
  }

  @Test func everyTranslationSaysSomething() {
    for (english, polishText) in polishText {
      #expect(!polishText.trimmingCharacters(in: .whitespaces).isEmpty, "\(english) has an empty translation")
    }
  }

  @Test func whatInsomniaIsDoingIsWordedInTheLanguage() {
    let both = PanelState(awake: true, display: true)
    let macOnly = PanelState(awake: true, display: false)
    inLanguage(polish: false) {
      #expect(both.note == "Your Mac and its display stay awake")
      #expect(macOnly.note == "Your Mac stays awake, its display may sleep")
    }
    inLanguage(polish: true) {
      #expect(both.note == "Mac i jego ekran nie zasypiają")
      #expect(macOnly.note == "Mac nie zasypia, ekran może się wygasić")
    }
  }

  // While off, the display's switch changes nothing, and the panel says the same either way.
  @Test func offReadsTheSameWhateverTheDisplaySwitchSays() {
    for display in [true, false] {
      let off = PanelState(awake: false, display: display)
      inLanguage(polish: false) { #expect(off.note == "Your Mac sleeps as usual") }
      inLanguage(polish: true) { #expect(off.note == "Mac zasypia jak zwykle") }
    }
  }

  @Test func theEyeIsCaptionedInTheLanguage() {
    let (on, off) = (PanelState(awake: true, display: true), PanelState(awake: false, display: true))
    inLanguage(polish: false) {
      #expect(on.title == "Awake")
      #expect(off.title == "Off")
      #expect(on.hint == "Click to let your Mac sleep. Closing the lid still puts a MacBook to sleep.")
      #expect(off.hint == "Click to keep your Mac awake. Closing the lid still puts a MacBook to sleep.")
    }
    inLanguage(polish: true) {
      #expect(on.title == "Czuwa")
      #expect(off.title == "Wyłączona")
      #expect(on.hint == "Kliknij, aby Mac mógł zasnąć. Zamknięcie pokrywy nadal usypia MacBooka.")
      #expect(off.hint == "Kliknij, aby Mac nie zasypiał. Zamknięcie pokrywy nadal usypia MacBooka.")
    }
  }

  @Test func theMenuBarItemIsDescribedInTheLanguage() {
    inLanguage(polish: false) {
      #expect(menuBarFrame(open: 1).accessibilityDescription == "Insomnia, keeping the Mac awake")
      #expect(menuBarFrame(open: 0).accessibilityDescription == "Insomnia, off")
    }
    inLanguage(polish: true) {
      #expect(menuBarFrame(open: 1).accessibilityDescription == "Insomnia, Mac nie zasypia")
      #expect(menuBarFrame(open: 0).accessibilityDescription == "Insomnia, wyłączona")
    }
  }

  @Test func timedAwakeNoteIsWordedInTheLanguage() {
    let both = PanelState(awake: true, display: true, duration: .hour1, remaining: 43 * 60)
    let macOnly = PanelState(awake: true, display: false, duration: .hours2, remaining: 98 * 60)
    inLanguage(polish: false) {
      #expect(both.note == "43m left · Mac & display")
      #expect(macOnly.note == "1h 38m left · Mac only")
      #expect(formatRemaining(60 * 60) == "1h left")
      #expect(formatRemaining(10) == "1m left")
    }
    inLanguage(polish: true) {
      #expect(both.note == "pozostało 43m · Mac i ekran")
      #expect(macOnly.note == "pozostało 1h 38m · tylko Mac")
      #expect(formatRemaining(60 * 60) == "pozostało 1h")
      #expect(formatRemaining(10) == "pozostało 1m")
    }
  }

  @Test func statusPillIsWordedInTheLanguage() {
    let awakeBoth = PanelState(awake: true, display: true)
    let awakeMac = PanelState(awake: true, display: false)
    let timed = PanelState(awake: true, display: true, duration: .hour1, remaining: 43 * 60)
    let off = PanelState(awake: false, display: true)
    inLanguage(polish: false) {
      #expect(awakeBoth.statusPill == "Awake · Mac & display")
      #expect(awakeMac.statusPill == "Awake · Mac only")
      #expect(timed.statusPill == "Awake · 43m left")
      #expect(off.statusPill == "Off · Sleeps as usual")
    }
    inLanguage(polish: true) {
      #expect(awakeBoth.statusPill == "Czuwa · Mac i ekran")
      #expect(awakeMac.statusPill == "Czuwa · tylko Mac")
      #expect(timed.statusPill == "Czuwa · pozostało 43m")
      #expect(off.statusPill == "Wyłączona · Zasypia jak zwykle")
    }
  }
}
