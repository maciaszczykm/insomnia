import Foundation
import Testing

@testable import Insomnia

@Suite struct SettingsTests {
  @Test func aNewInstallIsOffWithTheDisplayKeptOn() {
    let nothingSet: [String: Any] = [:]
    #expect(!keepAwake(in: nothingSet))
    #expect(keepDisplayOn(in: nothingSet))
  }

  @Test func whatWasSetIsReadBack() {
    let set: [String: Any] = [keepAwakeKey: true, keepDisplayOnKey: false]
    #expect(keepAwake(in: set))
    #expect(!keepDisplayOn(in: set))
  }

  // What is not a yes or a no, such as a setting written by hand, counts as not set.
  @Test func aSettingOfTheWrongKindIsLeftOut() {
    let odd: [String: Any] = [keepAwakeKey: "yes", keepDisplayOnKey: "no"]
    #expect(!keepAwake(in: odd))
    #expect(keepDisplayOn(in: odd))
  }

  // The app's settings must not be the test runner's own, or the command could not find them.
  @Test func theIdentifierIsTheOneInTheInfoPlist() throws {
    let plist = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
      .deletingLastPathComponent().appendingPathComponent("Info.plist")
    let info = try #require(NSDictionary(contentsOf: plist))
    #expect(info["CFBundleIdentifier"] as? String == appIdentifier)
  }
}
