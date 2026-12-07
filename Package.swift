// swift-tools-version: 5.9
import PackageDescription

// One executable: the menu bar app, which is also the `insomnia` command. `build.sh` wraps it
// into Insomnia.app; a package on its own does not make an app bundle.
let package = Package(
  name: "Insomnia",
  platforms: [.macOS(.v14)],
  targets: [
    .executableTarget(name: "Insomnia"),
    .testTarget(name: "InsomniaTests", dependencies: ["Insomnia"]),
  ]
)
