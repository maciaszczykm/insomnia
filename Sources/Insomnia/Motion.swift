// The panel's motion: the eye that opens and shuts, and the light around it that breathes.
// The footer's blink is with its logo, in PanelView.swift.

import AppKit
import SwiftUI

/// Set for snapshots, which are still pictures: everything is drawn as it comes to rest.
var stillPanel = false

/// Whether the panel may move: not in a snapshot, and not when Reduce Motion is on.
var panelMoves: Bool { !stillPanel && !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion }

/// How the eye and the switch move when Insomnia is turned on or off; nil where nothing may move.
var turning: Animation? { panelMoves ? .easeInOut(duration: 0.28) : nil }

/// A light around a view that swells and fades slowly. Without motion it is a steady light.
struct Breathing: ViewModifier {
  let color: Color
  var radius: CGFloat = 3
  var on = true
  @ViewState private var swollen = false

  func body(content: Content) -> some View {
    if on {
      content
        .shadow(color: color.opacity(swollen ? 0.85 : 0.6), radius: swollen ? radius * 1.5 : radius)
        .onAppear {
          guard panelMoves else { return }
          withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) { swollen = true }
        }
    } else {
      content
    }
  }
}
