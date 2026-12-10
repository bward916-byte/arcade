// swift-tools-version:5.9
import PackageDescription

let games = ["Dustfall3Art", "DunefallArt", "QuartzsiteArt", "FloorZeroArt", "FarHorizonArt", "BroadsideArt"]

let package = Package(
    name: "HandDrawnSprites",
    platforms: [.iOS(.v16)],
    products: [
        .library(name: "HandDrawnSprites", targets: ["HandDrawnSprites"]),
    ],
    targets: [
        .target(name: "SpriteCatalog"),
    ] + games.map { name in
        .target(name: name, dependencies: ["SpriteCatalog"], exclude: [], resources: [.copy("Res")],
                swiftSettings: [.unsafeFlags(["-suppress-warnings"])])
    } + [
        .target(name: "HandDrawnSprites", dependencies: [.target(name: "SpriteCatalog")] + games.map { .target(name: $0) }),
        .testTarget(name: "GalleryTests", dependencies: ["HandDrawnSprites"]),
    ]
)
