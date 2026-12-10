// The panel: the large eye that turns Insomnia on and off, the display's chip, the settings if
// they are open, and the footer: the app's name and its two buttons.

import AppKit
import SwiftUI

/// The eye, anywhere between shut (0) and open (1), in the colour of its surroundings. Given
/// an animation, it opens or shuts frame by frame.
struct EyeView: View, Animatable {
  var open: CGFloat
  var side: CGFloat = 34

  var animatableData: CGFloat {
    get { open }
    set { open = newValue }
  }

  var body: some View {
    Image(nsImage: eyeImage(open: open, size: NSSize(width: side, height: side), lineWidth: side * 0.075))
      .renderingMode(.template)
  }
}

/// The large eye that turns Insomnia on and off, with what it is doing written under it. The
/// eye is the button. While the Mac is kept awake it is open and lit, in an amber ring.
struct AwakeEye: View {
  let state: PanelState
  let action: () -> Void
  @ViewState private var hovered = false

  var body: some View {
    Button(action: action) {
      VStack(spacing: 0) {
        EyeView(open: state.awake ? 1 : 0, side: 50)
          .animation(turning, value: state.awake)
          .foregroundStyle(state.awake ? Palette.amber : hovered ? Palette.key : Palette.muted)
          .frame(width: 92, height: 92)
          .background {
            if state.awake {
              Circle().fill(Palette.eyeTint)
            } else {
              Circle().fill(hovered ? Palette.lit : Palette.lit.opacity(0.6))
            }
          }
          .overlay {
            if state.awake {
              Circle().strokeBorder(Palette.eyeOutline, lineWidth: 1.5)
            } else {
              Circle().strokeBorder(Palette.border, lineWidth: 1)
            }
          }
          .modifier(Breathing(color: Palette.amber.opacity(0.35), radius: 7, on: state.awake))
          .scaleEffect(hovered && panelMoves ? 1.03 : 1)
          .animation(panelMoves ? .easeOut(duration: 0.15) : nil, value: hovered)
          .padding(.top, 14).padding(.bottom, 12)
        Text(state.title).font(.system(size: 16, weight: .semibold)).foregroundStyle(Palette.text)
        Text(state.note).font(.system(size: 11.5))
          .foregroundStyle(state.awake ? Palette.amberMuted : Palette.muted)
          .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
          .padding(.top, 2)
      }
      .frame(maxWidth: .infinity)
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .onHover { hovered = $0 }
    .help(state.hint)
  }
}

/// The display's switch, as a chip under the eye: ticked while the display is kept on too. It is
/// amber only while Insomnia is on, since until then it keeps nothing on.
struct DisplayChip: View {
  let state: PanelState
  let action: () -> Void
  @ViewState private var hovered = false

  var body: some View {
    let lit = state.awake && state.display
    Button(action: action) {
      HStack(spacing: 5) {
        Image(systemName: state.display ? "checkmark" : "plus").font(.system(size: 9, weight: .semibold))
        Image(systemName: "display").font(.system(size: 11, weight: .medium))
        Text(tr("Keep display on")).font(.system(size: 12))
      }
      .foregroundStyle(lit ? Palette.amber : hovered || state.display ? Palette.key : Palette.muted)
      .padding(.horizontal, 10).frame(height: 24)
      .background(lit ? Palette.amber.opacity(0.12) : hovered ? Palette.lit : Color.clear, in: Capsule())
      .overlay { Capsule().strokeBorder(lit ? Palette.amber.opacity(0.45) : Palette.border, lineWidth: 1) }
      .contentShape(Capsule())
    }
    .buttonStyle(.plain)
    .onHover { hovered = $0 }
    .help(tr("Off: the display may sleep and lock while the Mac stays awake"))
  }
}

/// Insomnia's eye and name, for the footer, in amber that lightens along the name. It is the app's
/// mark rather than its state, so it is the same whether Insomnia is on or off. Under the pointer
/// the eye blinks once. Nothing moves when Reduce Motion is on.
struct InsomniaLogo: View {
  @ViewState private var startedAt: Date? = nil  // set while the blink plays
  private static let duration = 0.45

  var body: some View {
    TimelineView(.animation(paused: startedAt == nil)) { context in
      let played = startedAt.map { min(max(context.date.timeIntervalSince($0) / Self.duration, 0), 1) } ?? 0
      HStack(spacing: 5) {
        EyeView(open: 1 - sin(.pi * played), side: 16)
        Text("Insomnia").font(.system(size: 13, weight: .medium))
      }
    }
    .foregroundStyle(
      LinearGradient(colors: [Palette.amber, Palette.amberLight], startPoint: .leading, endPoint: .trailing)
    )
    .contentShape(Rectangle())
    .onHover { inside in
      guard inside, startedAt == nil, panelMoves else { return }
      let start = Date()
      startedAt = start
      // It plays to its end even if the pointer leaves, then rests until the next visit.
      DispatchQueue.main.asyncAfter(deadline: .now() + Self.duration + 0.05) {
        if startedAt == start { startedAt = nil }
      }
    }
  }
}

struct PanelView: View {
  let state: PanelState
  let actions: PanelActions
  var settings: PanelSettings? = nil  // set while the settings are shown

  /// The panel's fill. While awake, a trace of amber falls from the top edge.
  private var backdrop: some View {
    ZStack {
      Palette.panelFill
      if state.awake {
        RadialGradient(colors: [Palette.amber.opacity(0.10), .clear], center: .top, startRadius: 0, endRadius: 220)
      }
    }
    .clipShape(RoundedRectangle(cornerRadius: 14))
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      AwakeEye(state: state, action: actions.toggleAwake)
      DisplayChip(state: state, action: actions.toggleDisplay)
        .frame(maxWidth: .infinity).padding(.top, 12).padding(.bottom, 6)

      Rectangle().fill(Palette.rule).frame(height: 0.5).padding(.top, 6)
      if let settings {
        SettingsView(settings: settings, actions: actions).zIndex(1)  // an open menu may reach over the footer
        Rectangle().fill(Palette.rule).frame(height: 0.5).padding(.top, 6)
      }
      HStack(spacing: 10) {
        InsomniaLogo()
        Spacer(minLength: 0)
        HStack(spacing: 2) {
          IconButton(
            symbol: settings == nil ? "gearshape" : "xmark",
            help: tr(settings == nil ? "Settings (⌘,)" : "Close Settings"), action: actions.showSettings)
          IconButton(symbol: "power", help: tr("Quit Insomnia"), action: actions.quit)
        }
      }
      .padding(.leading, 6).padding(.trailing, 2).padding(.top, 6)
    }
    .padding(8)
    .frame(width: 264)
    .background { backdrop }
    .overlay {
      // The outline catches a little light along the top edge.
      RoundedRectangle(cornerRadius: 14).strokeBorder(
        LinearGradient(colors: [Color.white.opacity(0.16), Palette.border], startPoint: .top, endPoint: .center),
        lineWidth: 0.5)
    }
    // The lines look up their text themselves, and SwiftUI does not draw a view again while what it
    // is given stays the same. A new language therefore builds them all anew.
    .id(polish)
    .environment(\.colorScheme, .dark)
  }
}
