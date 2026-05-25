// swift-tools-version: 5.9
import PackageDescription

var products: [Product] = [
    .library(name: "GoodebotCore", targets: ["GoodebotCore"]),
    .executable(name: "goodebot-cli", targets: ["GoodebotWindowsCLI"])
]

var targets: [Target] = [
    .target(
        name: "GoodebotCore",
        path: "Sources/GoodebotCore"
    ),
    .executableTarget(
        name: "GoodebotWindowsCLI",
        dependencies: ["GoodebotCore"],
        path: "Sources/GoodebotWindowsCLI"
    )
]

#if os(macOS)
products.append(.executable(name: "Goodebot", targets: ["GoodebotMacUI"]))
products.append(.executable(name: "Goodebrain", targets: ["GoodebrainMacUI"]))
targets.append(
    .executableTarget(
        name: "GoodebotMacUI",
        dependencies: ["GoodebotCore"],
        path: "Sources/GoodebotMacUI",
        resources: [.process("Resources")]
    )
)
targets.append(
    .executableTarget(
        name: "GoodebrainMacUI",
        dependencies: ["GoodebotCore"],
        path: "Sources/GoodebrainMacUI"
    )
)
#endif

let package = Package(
    name: "Goodebot",
    platforms: [
        .macOS(.v14)
    ],
    products: products,
    targets: targets
)
