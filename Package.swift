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
        .package(url: "https://github.com/AgentiLoop/MacXTMachine.git", revision: "46b211f808987ed53569350b4b88bb133884212d"),
        .package(url: "https://github.com/AgentiLoop/MacXTHost.git", revision: "aee4784fbf0fb442227c51620e9cae426d3909d9"),
        .package(url: "https://github.com/AgentiLoop/MacXTBoard.git", revision: "4455442c63a04528eebebd800ecf2ae0af9b6e2f"),
        .package(url: "https://github.com/AgentiLoop/MacXTChips.git", revision: "9f67dbe979aed545b72bc3b1c4bc6112a1505b03"),
        .package(url: "https://github.com/AgentiLoop/MacXTDimension.git", revision: "89126cc910b5f6627b3ba047b397c9381b7a3200"),
        .package(url: "https://github.com/AgentiLoop/MacXTServices.git", revision: "84dbea3a2dbaadf346681e57d17a87d6ae1e4260"),
        .package(url: "https://github.com/AgentiLoop/MacXTPlus.git", revision: "2c072d6b9e180c68f7149f4d961e13e42e4f88b8"),
        .package(url: "https://github.com/AgentiLoop/M68K.git", revision: "813e75bc7c7df76521a80451bf67f19895c31144"),
        .package(url: "https://github.com/AgentiLoop/i860Xp.git", revision: "bde1bb4319ad6b7426797573cda5495eb2b86a9f")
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
