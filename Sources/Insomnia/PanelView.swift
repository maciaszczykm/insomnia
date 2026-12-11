// The panel: the large eye that turns Insomnia on and off, the duration pills, the display's
// toggle, or the compact settings pane, and the footer: the app's name and its buttons.

import AppKit
import SwiftUI

/// Native macOS translucent backdrop for the live panel. Skipped in snapshots because
/// `ImageRenderer` cannot draw `NSViewRepresentable`.
struct VisualEffectBackground: NSViewRepresentable {
  func makeNSView(context: Context) -> NSVisualEffectView {
    let view = NSVisualEffectView()
    view.material = .hudWindow
    view.blendingMode = .behindWindow
    view.state = .active
    view.appearance = NSAppearance(named: .darkAqua)
    return view
  }

  func updateNSView(_ nsView: NSVisualEffectView, context: Context) {}
}

/// Subtle tactile press compression for the hero eye button.
struct EyePressStyle: ButtonStyle {
  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .scaleEffect(configuration.isPressed && panelMoves ? 0.97 : 1)
      .animation(panelMoves ? .easeOut(duration: 0.12) : nil, value: configuration.isPressed)
  }
}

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

/// The large eye that turns Insomnia on and off, with what it is doing written under it. While
/// the Mac is kept awake it is open and lit in an amber ring; during a timed session, the ring
/// becomes a live countdown arc.
struct AwakeEye: View {
  let state: PanelState
  let action: () -> Void
  @ViewState private var hovered = false
  @ViewState private var animFrom: CGFloat = 0
  @ViewState private var animTo: CGFloat = 0
  @ViewState private var animStart: Date? = nil
  private static let duration = 0.32

  /// The eye's openness (0 shut to 1 open) at `date`, smoothly eased while switching state.
  private func openness(at date: Date) -> CGFloat {
    guard let start = animStart else { return state.awake ? 1 : 0 }
    let t = min(max(date.timeIntervalSince(start) / Self.duration, 0), 1)
    let eased = t * t * (3 - 2 * t)
    return animFrom + (animTo - animFrom) * eased
  }

  var body: some View {
    Button(action: action) {
      VStack(spacing: 0) {
        TimelineView(.animation(paused: animStart == nil)) { context in
          EyeView(open: openness(at: context.date), side: 50)
        }
        .foregroundStyle(state.awake ? Palette.amber : hovered ? Palette.key : Palette.label)
        .animation(turning, value: state.awake)
        .frame(width: 92, height: 92)
        .background {
          ZStack {
            if hovered {
              Circle().fill(Palette.lit)
            } else {
              Circle().fill(Palette.eyeOffFill)
            }
            Circle().fill(Palette.eyeTint).opacity(state.awake ? 1 : 0)
          }
          .animation(turning, value: state.awake)
        }
        .overlay {
          ZStack {
            Circle().strokeBorder(Color.white.opacity(0.11), lineWidth: 1)
              .opacity(state.awake ? 0 : 1)
            if let progress = state.progress {
              ZStack {
                Circle().strokeBorder(Palette.amber.opacity(0.18), lineWidth: 2)
                Circle()
                  .trim(from: 0, to: progress)
                  .stroke(Palette.amber, style: StrokeStyle(lineWidth: 2.2, lineCap: .round))
                  .rotationEffect(.degrees(-90))
                  .padding(1.1)
              }
            } else {
              Circle().strokeBorder(Palette.eyeOutline, lineWidth: 1.5)
                .opacity(state.awake ? 1 : 0)
            }
          }
          .animation(turning, value: state.awake)
        }
        .modifier(Breathing(color: Palette.amber.opacity(0.35), radius: 8, on: state.awake))
        .scaleEffect(hovered && panelMoves ? 1.03 : 1)
        .animation(panelMoves ? .easeOut(duration: 0.15) : nil, value: hovered)
        .padding(.top, 12).padding(.bottom, 12)
        Text(state.title).font(.system(size: 16, weight: .semibold)).foregroundStyle(Palette.text)
        Text(state.note).font(.system(size: 11.5))
          .foregroundStyle(state.awake ? Palette.amberMuted : Palette.muted)
          .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
          .padding(.top, 2)
      }
      .frame(maxWidth: .infinity)
      .contentShape(Rectangle())
    }
    .buttonStyle(EyePressStyle())
    .onHover { hovered = $0 }
    .onChange(of: state.awake) { old, new in
      let target: CGFloat = new ? 1 : 0
      guard panelMoves else {
        animStart = nil
        animFrom = target
        animTo = target
        return
      }
      let now = Date()
      let current: CGFloat = animStart != nil ? openness(at: now) : (old ? 1 : 0)
      animFrom = current
      animTo = target
      animStart = now
      DispatchQueue.main.asyncAfter(deadline: .now() + Self.duration + 0.05) {
        if animStart == now { animStart = nil }
      }
    }
    .help(state.hint)
  }
}

/// Quick duration presets under the eye: indefinitely, or for a set span.
struct DurationBar: View {
  let state: PanelState
  let select: (AwakeDuration) -> Void

  var body: some View {
    HStack(spacing: 5) {
      ForEach(AwakeDuration.allCases, id: \.self) { duration in
        DurationPill(
          duration: duration, selected: state.duration == duration, awake: state.awake
        ) {
          select(duration)
        }
      }
    }
  }
}

private struct DurationPill: View {
  let duration: AwakeDuration
  let selected: Bool
  let awake: Bool
  let action: () -> Void
  @ViewState private var hovered = false

  private var helpText: String {
    switch duration {
    case .forever: tr("Keep awake indefinitely")
    case .minutes30: tr("Keep awake for 30 minutes")
    case .hour1: tr("Keep awake for 1 hour")
    case .hours2: tr("Keep awake for 2 hours")
    }
  }

  var body: some View {
    let lit = selected && awake
    let foreground = lit ? Palette.amber : (selected || hovered) ? Palette.text : Palette.label
    let background =
      lit
      ? Palette.amber.opacity(0.14)
      : selected ? Color.white.opacity(0.09) : hovered ? Palette.rowHover : Color.clear
    let stroke = lit ? Palette.amber.opacity(0.45) : selected ? Color.white.opacity(0.16) : Color.white.opacity(0.08)

    Button(action: action) {
      Text(duration.label)
        .font(.system(size: 11, weight: selected ? .semibold : .regular))
        .foregroundStyle(foreground)
        .padding(.horizontal, 10).frame(height: 22)
        .background(background, in: Capsule())
        .overlay { Capsule().strokeBorder(stroke, lineWidth: 1) }
        .contentShape(Capsule())
    }
    .buttonStyle(.plain)
    .onHover { hovered = $0 }
    .help(helpText)
  }
}

/// The display's switch, as a compact pill under the duration bar. Dimmed while Insomnia is off
/// so it is clear nothing is currently held awake.
struct DisplayChip: View {
  let state: PanelState
  let action: () -> Void
  @ViewState private var hovered = false

  var body: some View {
    let lit = state.awake && state.display
    Button(action: action) {
      HStack(spacing: 7) {
        Image(systemName: "display").font(.system(size: 11.5, weight: .medium))
          .foregroundStyle(lit ? Palette.amber : Palette.label)
        Text(tr("Keep display on")).font(.system(size: 12))
          .foregroundStyle(lit ? Palette.amberLight : Palette.key)
        Switch(on: state.display, scale: 0.78, active: state.awake)
      }
      .padding(.leading, 10).padding(.trailing, 6).frame(height: 28)
      .background(
        lit ? Palette.amber.opacity(0.11) : hovered ? Palette.rowHover : Color.white.opacity(0.04), in: Capsule()
      )
      .overlay {
        Capsule().strokeBorder(lit ? Palette.amber.opacity(0.40) : Color.white.opacity(0.10), lineWidth: 1)
      }
      .opacity(state.awake ? 1 : (hovered ? 0.85 : 0.52))
      .contentShape(Capsule())
    }
    .buttonStyle(.plain)
    .onHover { hovered = $0 }
    .help(tr("Off: the display may sleep and lock while the Mac stays awake"))
  }
}

/// Insomnia's eye and name, for the footer. Warm amber while awake, softer while off so it does
/// not compete with the muted off state. Under the pointer the eye blinks once.
struct InsomniaLogo: View {
  var awake = true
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
      awake
        ? AnyShapeStyle(
          LinearGradient(colors: [Palette.amber, Palette.amberLight], startPoint: .leading, endPoint: .trailing))
        : AnyShapeStyle(Palette.label)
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

  /// The panel's fill: dark translucent vibrancy live, opaque obsidian in snapshots.
  private var backdrop: some View {
    ZStack {
      if stillPanel {
        Palette.panelFill
      } else {
        VisualEffectBackground()
        Palette.panelVibrantFill
      }
      if state.awake && settings == nil {
        RadialGradient(colors: [Palette.amber.opacity(0.14), .clear], center: .top, startRadius: 0, endRadius: 210)
      }
    }
    .clipShape(RoundedRectangle(cornerRadius: 16))
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      if let settings {
        SettingsView(settings: settings, actions: actions).zIndex(1)
        Rectangle().fill(Palette.rule).frame(height: 0.5).padding(.top, 6)
        HStack(spacing: 6) {
          InsomniaLogo(awake: state.awake)
          Text("· \(state.title)").font(.system(size: 11.5)).foregroundStyle(Palette.muted)
          Spacer(minLength: 0)
          IconButton(symbol: "power", help: tr("Quit Insomnia"), destructive: true, action: actions.quit)
        }
        .padding(.leading, 6).padding(.trailing, 2).padding(.top, 6)
      } else {
        AwakeEye(state: state, action: actions.toggleAwake)
        DurationBar(state: state, select: actions.selectDuration)
          .frame(maxWidth: .infinity).padding(.top, 10)
        DisplayChip(state: state, action: actions.toggleDisplay)
          .frame(maxWidth: .infinity).padding(.top, 10).padding(.bottom, 6)

        Rectangle().fill(Palette.rule).frame(height: 0.5).padding(.top, 6)
        HStack(spacing: 10) {
          InsomniaLogo(awake: state.awake)
          Spacer(minLength: 0)
          HStack(spacing: 2) {
            IconButton(symbol: "gearshape", help: tr("Settings (⌘,)"), action: actions.showSettings)
            IconButton(symbol: "power", help: tr("Quit Insomnia"), destructive: true, action: actions.quit)
          }
        }
        .padding(.leading, 6).padding(.trailing, 2).padding(.top, 6)
      }
    }
    .padding(10)
    .frame(width: 264)
    .background { backdrop }
    .overlay {
      // The outline catches a little light along the top edge.
      RoundedRectangle(cornerRadius: 16).strokeBorder(
        LinearGradient(
          colors: [Color.white.opacity(0.20), Color.white.opacity(0.08)], startPoint: .top, endPoint: .bottom),
        lineWidth: 0.5)
    }
    // The lines look up their text themselves, and SwiftUI does not draw a view again while what it
    // is given stays the same. A new language therefore builds them all anew.
    .id(polish)
    .environment(\.colorScheme, .dark)
  }
}
