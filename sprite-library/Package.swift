// swift-tools-version:5.9
import PackageDescription

let games = ["Dustfall3Art", "DunefallArt", "QuartzsiteArt", "FloorZeroArt", "FarHorizonArt", "BroadsideArt"]
/// Games whose pictures ship alongside their code.
let withArt: Set<String> = ["FloorZeroArt", "BroadsideArt"]

let package = Package(
    name: "HandDrawnSprites",
    platforms: [.iOS(.v16)],
    products: [
        .library(name: "HandDrawnSprites", targets: ["HandDrawnSprites"]),
    ],
    targets: [
        .target(name: "SpriteCatalog"),
    ] + games.map { name in
        .target(name: name, dependencies: ["SpriteCatalog"], resources: withArt.contains(name) ? [.process("Res")] : nil,
                swiftSettings: [.unsafeFlags(["-suppress-warnings"])])
    } + [
        .target(name: "HandDrawnSprites", dependencies: [.target(name: "SpriteCatalog")] + games.map { .target(name: $0) }),
        .testTarget(name: "GalleryTests", dependencies: ["HandDrawnSprites"]),
    ]
)
