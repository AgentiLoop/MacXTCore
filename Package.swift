// swift-tools-version: 6.0
// MacXTCore: the MacXT app around the machine (MacXTMachine) — the emulation thread, the
// session and its setup, the window, menus and display, the windowless runner and the disk
// tools. The machine itself is ../MacXTMachine.
import PackageDescription

let package = Package(
    name: "MacXTCore",
    platforms: [.macOS(.v14)],
    products: [.library(name: "MacXTCore", targets: ["MacXTCore"])],
    dependencies: [
        .package(url: "https://github.com/AgentiLoop/MacXTMachine.git", revision: "b2f187602abb1098467303fc1ca142141244cb88"),
        .package(url: "https://github.com/AgentiLoop/MacXTHost.git", revision: "aee4784fbf0fb442227c51620e9cae426d3909d9"),
        .package(url: "https://github.com/AgentiLoop/MacXTBoard.git", revision: "50795a25c065116fd7a43bc37a5abe755a9b9c9c"),
        .package(url: "https://github.com/AgentiLoop/MacXTChips.git", revision: "310a54cb5dced4cb7f7de6b69283eeab58f90305"),
        .package(url: "https://github.com/AgentiLoop/MacXTDimension.git", revision: "f2dd912f62fdd68bf9949565dff553637410cea8"),
        .package(url: "https://github.com/AgentiLoop/MacXTServices.git", revision: "ce3a32ce51e57f9f8345d4c6fcb7a905b5fb6f33"),
        .package(url: "https://github.com/AgentiLoop/MacXTPlus.git", revision: "b7394e3abded18de4995ebdb851a7a0192920452"),
        .package(url: "https://github.com/AgentiLoop/M68K.git", revision: "813e75bc7c7df76521a80451bf67f19895c31144"),
        .package(url: "https://github.com/AgentiLoop/i860Xp.git", revision: "b95b2fa5ce7b9afb639c3eb7fbaa152f3131064f")
    ],
    targets: [
        .target(name: "MacXTCore", dependencies: [
            .product(name: "MacXTMachine", package: "MacXTMachine"),
            .product(name: "M68K", package: "M68K"),
            .product(name: "i860Xp", package: "i860Xp"),
            .product(name: "EmulatorAudio", package: "MacXTHost"),
            .product(name: "EmulatorDisplay", package: "MacXTHost"),
            .product(name: "EmulatorMedia", package: "MacXTHost"),
            .product(name: "EmulatorMediaHost", package: "MacXTHost"),
            .product(name: "GuestScreen", package: "MacXTHost"),
            .product(name: "Intel82077", package: "MacXTChips"),
            .product(name: "NeXTOpticalController", package: "MacXTBoard"),
            .product(name: "MB8795Ethernet", package: "MacXTChips"),
            .product(name: "MC68HC68T1Clock", package: "MacXTChips"),
            .product(name: "SCSITargetKit", package: "MacXTChips"),
            .product(name: "NeXTdimension", package: "MacXTDimension"),
            .product(name: "UserModeNetwork", package: "MacXTServices"),
            .product(name: "GuestBrowserHost", package: "MacXTPlus"),
            .product(name: "GuestPatches", package: "MacXTPlus"),
            .product(name: "LANBridge", package: "MacXTPlus"),
            .product(name: "N11Clock", package: "MacXTPlus"),
            .product(name: "NVStore", package: "MacXTPlus"),
            .product(name: "PVBlock", package: "MacXTPlus"),
            .product(name: "PostScriptPrinting", package: "MacXTPlus"),
            .product(name: "SharedClipboard", package: "MacXTPlus"),
            .product(name: "SharedFolder", package: "MacXTPlus"),
            .product(name: "StartupDisk", package: "MacXTPlus"),
            .product(name: "SystemInfoHost", package: "MacXTPlus")
        ]),
        .testTarget(name: "MacXTCoreTests", dependencies: [
            "MacXTCore",
            .product(name: "EmulatorDisplay", package: "MacXTHost")
        ])
    ]
)
