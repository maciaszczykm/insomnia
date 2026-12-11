// The panel: Warm Amber Glass (Dark & Light) with top-right action pill, large eye orb with
// inline status pill, floating duration pills, display toggle, or compact settings pane.

import AppKit
import SwiftUI

/// Native macOS translucent backdrop for the live panel. Skipped in snapshots because
/// `ImageRenderer` cannot draw `NSViewRepresentable`.
struct VisualEffectBackground: NSViewRepresentable {
  let appearance: AppAppearance

  func makeNSView(context: Context) -> NSVisualEffectView {
    let view = NSVisualEffectView()
    view.material = .popover
    view.blendingMode = .behindWindow
    view.state = .active
    applyAppearance(to: view)
    return view
  }

  func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
    applyAppearance(to: nsView)
  }

  private func applyAppearance(to view: NSVisualEffectView) {
    switch appearance {
    case .system: view.appearance = nil
    case .dark: view.appearance = NSAppearance(named: .darkAqua)
    case .light: view.appearance = NSAppearance(named: .aqua)
    }
  }
}

/// Subtle tactile press compression for the hero eye button.
struct EyePressStyle: ButtonStyle {
  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .scaleEffect(configuration.isPressed && panelMoves ? 0.96 : 1)
      .animation(panelMoves ? .easeOut(duration: 0.12) : nil, value: configuration.isPressed)
  }
}

/// The eye, anywhere between shut (0) and open (1), in the colour of its surroundings.
struct EyeView: View, Animatable {
  var open: CGFloat
  var side: CGFloat = 34

  var animatableData: CGFloat {
    get { open }
    set { open = newValue }
  }

  var body: some View {
    Image(nsImage: eyeImage(open: open, size: NSSize(width: side, height: side), lineWidth: side * 0.056))
      .renderingMode(.template)
  }
}

/// The large eye orb that turns Insomnia on and off, paired with a compact inline status pill.
/// Timed mode uses the exact same 1.75pt ring thickness and diameter over a warm amber track so
/// switching between ∞ and timed feels seamless.
struct AwakeEye: View {
  let state: PanelState
  let action: () -> Void
  @ViewState private var hovered = false
  @ViewState private var animFrom: CGFloat = 0
  @ViewState private var animTo: CGFloat = 0
  @ViewState private var animStart: Date? = nil
  @Environment(\.colorScheme) private var scheme
  private static let duration = 0.32

  /// The eye's openness (0 shut to 1 open) at `date`, smoothly eased while switching state.
  private func openness(at date: Date) -> CGFloat {
    guard let start = animStart else { return state.awake ? 1 : 0 }
    let t = min(max(date.timeIntervalSince(start) / Self.duration, 0), 1)
    let eased = t * t * (3 - 2 * t)
    return animFrom + (animTo - animFrom) * eased
  }

  var body: some View {
    let theme = Theme.forScheme(scheme)
    Button(action: action) {
      VStack(spacing: 0) {
        TimelineView(.animation(paused: animStart == nil)) { context in
          EyeView(open: openness(at: context.date), side: 56)
        }
        .foregroundStyle(state.awake ? theme.eyeAwake : hovered ? theme.text : theme.eyeOff)
        .animation(turning, value: state.awake)
        .frame(width: 94, height: 94)
        .background {
          ZStack {
            if hovered {
              Circle().fill(theme.orbHoverOffFill)
            } else {
              Circle().fill(theme.orbOffFill)
            }
            Circle().fill(theme.orbAwakeFill).opacity(state.awake ? 1 : 0)
          }
          .animation(turning, value: state.awake)
        }
        .overlay {
          ZStack {
            Circle().strokeBorder(theme.orbBorderOff, lineWidth: 1.25)
              .opacity(state.awake ? 0 : 1)
            if let progress = state.progress {
              ZStack {
                Circle().strokeBorder(theme.arcTrack, lineWidth: 1.75)
                Circle()
                  .trim(from: 0, to: progress)
                  .stroke(theme.orbBorderAwake, style: StrokeStyle(lineWidth: 1.75, lineCap: .round))
                  .rotationEffect(.degrees(-90))
                  .padding(0.875)
              }
            } else {
              Circle().strokeBorder(theme.orbBorderAwake, lineWidth: 1.75)
                .opacity(state.awake ? 1 : 0)
            }
          }
          .animation(turning, value: state.awake)
        }
        .modifier(Breathing(color: theme.glowColor, radius: 9, on: state.awake))
        .scaleEffect(hovered && panelMoves ? 1.03 : 1)
        .animation(panelMoves ? .easeOut(duration: 0.15) : nil, value: hovered)
        .padding(.top, 18).padding(.bottom, 14)

        // Inline status pill
        HStack(spacing: 6) {
          Circle()
            .fill(state.awake ? theme.dotAwake : theme.dotOff)
            .frame(width: 6, height: 6)
            .shadow(color: state.awake ? theme.dotAwake.opacity(0.75) : .clear, radius: 3)
          Text(state.statusPill)
            .font(.system(size: 11.5, weight: .medium))
            .foregroundStyle(state.awake ? theme.accentMuted : theme.muted)
        }
        .padding(.horizontal, 12).frame(height: 24)
        .background(state.awake ? theme.statusBgAwake : theme.statusBgOff, in: Capsule())
        .overlay {
          Capsule().strokeBorder(state.awake ? theme.statusBorderAwake : theme.statusBorderOff, lineWidth: 1)
        }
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

/// Minimal floating duration presets: only the selected preset floats in a glass capsule.
struct DurationBar: View {
  let state: PanelState
  let select: (AwakeDuration) -> Void

  var body: some View {
    HStack(spacing: 6) {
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
  @Environment(\.colorScheme) private var scheme

  private var helpText: String {
    switch duration {
    case .forever: tr("Keep awake indefinitely")
    case .minutes30: tr("Keep awake for 30 minutes")
    case .hour1: tr("Keep awake for 1 hour")
    case .hours2: tr("Keep awake for 2 hours")
    }
  }

  var body: some View {
    let theme = Theme.forScheme(scheme)
    let lit = selected && awake
    let foreground = lit ? theme.durActiveAwakeText : (selected || hovered) ? theme.text : theme.muted
    let background =
      lit
      ? theme.durActiveAwakeBg
      : selected ? theme.durActiveOffBg : hovered ? theme.rowHover : Color.clear
    let stroke = lit ? theme.durActiveAwakeBorder : selected ? theme.durActiveOffBorder : Color.clear

    Button(action: action) {
      Text(duration.label)
        .font(.system(size: 11.5, weight: selected ? .semibold : .medium))
        .foregroundStyle(foreground)
        .padding(.horizontal, 11).frame(height: 24)
        .background(background, in: Capsule())
        .overlay { Capsule().strokeBorder(stroke, lineWidth: 1) }
        .contentShape(Capsule())
    }
    .buttonStyle(.plain)
    .onHover { hovered = $0 }
    .help(helpText)
  }
}

/// Full-width pill toggle for keeping the display on. Dimmed while Insomnia is off so it is clear
/// nothing is currently held awake.
struct DisplayChip: View {
  let state: PanelState
  let action: () -> Void
  @ViewState private var hovered = false
  @Environment(\.colorScheme) private var scheme

  var body: some View {
    let theme = Theme.forScheme(scheme)
    let lit = state.awake && state.display
    Button(action: action) {
      HStack(spacing: 8) {
        Image(systemName: "display").font(.system(size: 12, weight: .medium))
          .foregroundStyle(lit ? theme.dispLitIcon : theme.muted)
        Text(tr("Keep display on")).font(.system(size: 12))
          .foregroundStyle(lit ? theme.dispLitText : theme.key)
        Spacer(minLength: 0)
        Switch(on: state.display, scale: 0.82, active: state.awake)
      }
      .padding(.leading, 12).padding(.trailing, 8).frame(height: 34)
      .background(lit ? theme.dispLitBg : hovered ? theme.rowHover : theme.dispBg, in: Capsule())
      .overlay {
        Capsule().strokeBorder(lit ? theme.dispLitBorder : theme.dispBorder, lineWidth: 1)
      }
      .opacity(state.awake ? 1 : (hovered ? 0.85 : 0.52))
      .contentShape(Capsule())
    }
    .buttonStyle(.plain)
    .onHover { hovered = $0 }
    .help(tr("Off: the display may sleep and lock while the Mac stays awake"))
  }
}

/// Insomnia's eye and name, shown in the Settings footer. Under the pointer the eye blinks once.
struct InsomniaLogo: View {
  var awake = true
  @ViewState private var startedAt: Date? = nil  // set while the blink plays
  @Environment(\.colorScheme) private var scheme
  private static let duration = 0.45

  var body: some View {
    let theme = Theme.forScheme(scheme)
    TimelineView(.animation(paused: startedAt == nil)) { context in
      let played = startedAt.map { min(max(context.date.timeIntervalSince($0) / Self.duration, 0), 1) } ?? 0
      HStack(spacing: 5) {
        EyeView(open: 1 - sin(.pi * played), side: 16)
        Text("Insomnia").font(.system(size: 12.5, weight: .medium))
      }
    }
    .foregroundStyle(awake ? theme.accentBright : theme.muted)
    .contentShape(Rectangle())
    .onHover { inside in
      guard inside, startedAt == nil, panelMoves else { return }
      let start = Date()
      startedAt = start
      DispatchQueue.main.asyncAfter(deadline: .now() + Self.duration + 0.05) {
        if startedAt == start { startedAt = nil }
      }
    }
  }
}

/// Top-right floating glass pill grouping Settings and Quit with clean spacing around the divider
/// so circular hover plates never overlap the hairline.
struct TopActionPill: View {
  let actions: PanelActions
  @Environment(\.colorScheme) private var scheme

  var body: some View {
    let theme = Theme.forScheme(scheme)
    HStack(spacing: 4) {
      IconButton(symbol: "gearshape", help: tr("Settings (⌘,)"), size: 24, iconSize: 11.5, action: actions.showSettings)
      Rectangle().fill(theme.rule).frame(width: 0.5, height: 12)
      IconButton(
        symbol: "power", help: tr("Quit Insomnia"), destructive: true, size: 24, iconSize: 11.5, action: actions.quit)
    }
    .padding(3)
    .background(theme.surface, in: Capsule())
    .overlay(Capsule().strokeBorder(theme.surfaceBorder, lineWidth: 0.75))
  }
}

struct PanelView: View {
  let state: PanelState
  let actions: PanelActions
  var appearance: AppAppearance = appAppearance()
  var forcedScheme: ColorScheme? = nil  // overrides system scheme in snapshots or explicit dark/light
  var settings: PanelSettings? = nil  // set while the settings are shown

  private var resolvedScheme: ColorScheme? {
    if let forcedScheme { return forcedScheme }
    switch appearance {
    case .system: return nil
    case .dark: return .dark
    case .light: return .light
    }
  }

  var body: some View {
    PanelContent(state: state, actions: actions, appearance: appearance, settings: settings)
      .id(polish)
      .modifier(OptionalColorScheme(scheme: resolvedScheme))
  }
}

private struct OptionalColorScheme: ViewModifier {
  let scheme: ColorScheme?

  func body(content: Content) -> some View {
    if let scheme {
      content.environment(\.colorScheme, scheme)
    } else {
      content
    }
  }
}

private struct PanelContent: View {
  let state: PanelState
  let actions: PanelActions
  let appearance: AppAppearance
  let settings: PanelSettings?
  @Environment(\.colorScheme) private var scheme

  private var backdrop: some View {
    let theme = Theme.forScheme(scheme)
    return ZStack {
      if stillPanel {
        theme.panelOpaqueFill
      } else {
        VisualEffectBackground(appearance: appearance)
        theme.panelVibrantFill
      }
      if state.awake && settings == nil {
        RadialGradient(colors: [theme.washColor, .clear], center: .top, startRadius: 0, endRadius: 210)
      }
    }
    .clipShape(RoundedRectangle(cornerRadius: 20))
  }

  var body: some View {
    let theme = Theme.forScheme(scheme)
    ZStack(alignment: .topTrailing) {
      VStack(alignment: .leading, spacing: 0) {
        if let settings {
          SettingsView(settings: settings, actions: actions).zIndex(1)
          Rectangle().fill(theme.rule).frame(height: 0.5).padding(.top, 6)
          HStack(spacing: 6) {
            InsomniaLogo(awake: state.awake)
            Text("· \(state.title)").font(.system(size: 11.5)).foregroundStyle(theme.muted)
            Spacer(minLength: 0)
            IconButton(symbol: "power", help: tr("Quit Insomnia"), destructive: true, action: actions.quit)
          }
          .padding(.leading, 6).padding(.trailing, 2).padding(.top, 6)
        } else {
          AwakeEye(state: state, action: actions.toggleAwake)
          DurationBar(state: state, select: actions.selectDuration)
            .frame(maxWidth: .infinity).padding(.top, 12)
          DisplayChip(state: state, action: actions.toggleDisplay)
            .padding(.top, 10)
        }
      }
      .padding(14)

      if settings == nil {
        TopActionPill(actions: actions)
          .padding(.top, 12).padding(.trailing, 12)
      }
    }
    .frame(width: 272)
    .background { backdrop }
    .overlay {
      RoundedRectangle(cornerRadius: 20).strokeBorder(theme.panelRim, lineWidth: 0.75)
    }
  }
}
