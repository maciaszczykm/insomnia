# Insomnia

[![CI](https://github.com/maciaszczykm/insomnia/actions/workflows/ci.yml/badge.svg)](https://github.com/maciaszczykm/insomnia/actions/workflows/ci.yml)

Keep your Mac from going to sleep. Insomnia is a macOS menu bar app with one button: while it is
on, the Mac stays awake, and its display too if you want. The eye in the menu bar is open while
it is on and shut while it is off.

<p align="center">
  <img src="assets/menubar.png" width="92" alt="Insomnia's menu bar item on a light and a dark menu bar: an open eye while it is on, then a shut eye with lashes while it is off">
</p>

<p align="center">
  <img src="assets/demo.png" width="296" alt="The Insomnia panel, alternating between off, a large shut eye over the line Your Mac sleeps as usual, and on, a large open amber eye in a ring over the line Your Mac and its display stay awake, each with Keep display on under it">
</p>

## Install

On macOS 14 or later, with [Homebrew](https://brew.sh):

```bash
brew install --cask maciaszczykm/tap/insomnia
```

This puts Insomnia in your Applications folder, built for Apple silicon and Intel, and adds the
`insomnia` command. Open it like any other app; to have it start with your Mac, turn on **Open at
login** in its settings (the gear button). `brew upgrade` brings new versions.

Give the cask's whole name, as above: `insomnia` alone is another app in Homebrew, an API
client, which also installs as `Insomnia.app`. The two cannot be in the Applications folder
together.

Insomnia is not notarized by Apple, which a downloaded app normally has to be before macOS opens
it. The cask takes the download's quarantine mark off so that it opens. If you would rather not
rely on that, [build it yourself](#build-from-source).

## Features

- Keeps the Mac awake while it is turned on: click the eye in the menu bar, then the large eye
  in the panel, or pick a timed preset (**∞**, **30m**, **1h**, **2h**) to turn off automatically
  with a live countdown ring.
- Turns on or off without opening the panel: click the eye with the other mouse button, or with
  ⌥ or ⌃ held.
- Keeps the display on as well, or leaves it to sleep and lock while the Mac goes on working
  behind it: **Keep display on**, under the duration pills.
- Shows which it is in the menu bar: the eye is open while the Mac is kept awake, and shut,
  with lashes, while it is not.
- Remembers what it was doing. If it was on when it quit, it is on again when it starts. Or have
  it always open on, or always off: **When opened** in its settings.
- Turns on or off from any app with ⌃⌥I, once that is turned on in its settings.
- Works from a terminal: `insomnia on`, `insomnia off`, `insomnia status`.
- Speaks English and Polish, and supports **System**, **Dark**, and **Light** appearance in its
  settings (the gear button), which also show its version.

In the open panel, space or return turns Insomnia on or off, ⌘, opens the settings and escape
closes it.

## What it does and does not stop

Insomnia asks macOS not to sleep, the way `caffeinate` and video players do. That stops the sleep
that comes when nobody has used the Mac for a while. It changes none of your settings: when
Insomnia is turned off, quits or crashes, the Mac sleeps as it did before.

It does not stop the sleep you ask for yourself:

- **Closing the lid** still puts a MacBook to sleep, unless it is plugged in with a display
  attached.
- **Sleep** in the Apple menu and the power button work as always.
- A battery that runs out still turns the Mac off.

With **Keep display on** turned off, the display may go dark and the Mac may lock, as your
settings say; what was running keeps running.

`just assertions` in this repository, or `pmset -g assertions`, shows what macOS is being asked
by whom. Insomnia's line reads "Insomnia is turned on".

## Requirements

- macOS 14 or later

## Build from source

With the Xcode Command Line Tools, build the app into a folder of your choice:

```bash
./build.sh ~/Applications
```

This builds the Swift package and wraps it into `Insomnia.app` there. For the `insomnia` command,
link the app's binary into a folder on your `PATH`:

```bash
ln -s ~/Applications/Insomnia.app/Contents/MacOS/Insomnia /usr/local/bin/insomnia
```

## Working on it

The chores are recipes in the `justfile`; [just](https://just.systems) runs them, and `just` on
its own lists them. They use a copy of the app built into `.build/app`, apart from an installed
one.

| | |
|---|---|
| `just run` | Build, and open this copy in place of the running Insomnia |
| `just stop` | Quit it and go back to the installed copy |
| `just test` | Run the tests |
| `just format` | Put the Swift code in the project's style; `just lint` only checks it |
| `just security` | Check for security mistakes; see [SECURITY.md](SECURITY.md) |
| `just assertions` | Print what macOS is asked to keep awake, and by whom |
| `just snapshot <file.png> [options]` | Render the panel to a picture, to check its look |
| `just screenshot` | Redo `assets/screenshot.png`, the panel's picture |
| `just demo` | Redo the animation above |
| `just snapshot-label <file.png> [--sample]` | Render the menu bar item to a picture, to check its look |
| `just menubar` | Redo the menu bar picture above |
| `just social` | Redo `assets/social.png`, the picture GitHub shows for a shared link |
| `just notes [version]` | Print a version's release notes from `CHANGELOG.md`; `just check-notes` checks every version has some |
| `just release <version>` | Tag a version; GitHub then builds the download and updates the cask |

`swift scripts/icon.swift` redraws the app icon.

## Command line

```
insomnia on | off | toggle            keep the Mac awake, stop, or switch between the two
insomnia status                       print on or off
insomnia shell-init                   print zsh completion
insomnia --help | -h | --version      print these forms, or the version
```

The command tells the menu bar app what to do, since that is what holds the Mac awake.
`insomnia on` opens the app if it is not running, and turns it on whatever **When opened** says. `insomnia status` prints `off` while the app is
not running, whatever it was doing when it quit.

To keep the Mac awake for as long as one command runs and no longer, macOS has its own:
`caffeinate make`.

For completion, add this to `.zshrc` after `compinit`:

```zsh
(( $+commands[insomnia] )) && eval "$(insomnia shell-init)"
```

## What it touches

Insomnia makes no network requests, reads no files of other apps, starts no other program and
asks for no permissions. It keeps its few settings (on or off, the display's switch, what
it does when opened, the shortcut, the language) in its own preferences, `io.github.maciaszczykm.insomnia`.

## License

[MIT](LICENSE). Insomnia comes with no warranty; you use it at your own risk.
