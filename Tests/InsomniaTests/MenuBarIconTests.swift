import AppKit
import Testing

@testable import Insomnia

@Suite struct MenuBarIconTests {
  @Test func aCurveStartsAndEndsWhereItSays() {
    let (start, end) = (NSPoint(x: 1, y: 2), NSPoint(x: 9, y: 4))
    let (first, second) = (NSPoint(x: 3, y: 8), NSPoint(x: 7, y: -3))
    #expect(curvePoint(start, first, second, end, at: 0) == start)
    #expect(curvePoint(start, first, second, end, at: 1) == end)
  }

  @Test func aCurveBentEvenlyPassesThreeQuartersOfTheWayToItsControls() {
    // Both of a lid's control points stand at the same height, and the lid peaks at 3/4 of it.
    let middle = curvePoint(
      NSPoint(x: 0, y: 0), NSPoint(x: 2, y: 8), NSPoint(x: 6, y: 8), NSPoint(x: 8, y: 0), at: 0.5)
    #expect(middle == NSPoint(x: 4, y: 6))
  }

  @Test func aPhaseStaysBetweenNoughtAndOne() {
    #expect(phase(0.75, from: 0.5, to: 1) == 0.5)
    #expect(phase(0.2, from: 0.5, to: 1) == 0)
    #expect(phase(3, from: 0.5, to: 1) == 1)
  }

  // The item must not push its neighbours about while the eye opens or shuts.
  @Test func everyFrameHasTheSameSize() {
    let sizes = Set(stride(from: 0.0, through: 1.0, by: 0.1).map { menuBarFrame(open: $0).size.width })
    #expect(sizes.count == 1)
    #expect(menuBarFrame(open: 0.5).isTemplate)
  }
}
