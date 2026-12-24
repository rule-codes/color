// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "color",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Color", targets: ["Color"]),
        .library(name: "Color ECMA 48", targets: ["Color ECMA 48"]),
        .library(name: "Color W3C CSS", targets: ["Color W3C CSS"]),
    ],
    traits: [
        .trait(name: "Ecma48", description: "Color ECMA 48: a colour as an ECMA-48 terminal SGR colour, and back"),
        .trait(name: "W3cCss", description: "Color W3C CSS: a W3C CSS colour value as sRGB, and sRGB as a CSS colour value"),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/iec", branch: "main"),
        .package(url: "https://github.com/rule-codes/iec-61966", branch: "main"),
        .package(url: "https://github.com/rule-codes/iec-61966-2-1", branch: "main"),
        .package(url: "https://github.com/rule-codes/w3c", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-9899", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-11664-1", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-11664-3", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-11664-4", branch: "main"),
        .package(url: "https://github.com/rule-codes/bottosson-oklab", branch: "main"),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
        .package(url: "https://github.com/rule-codes/ecma-48", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/w3c-css",
            branch: "main",
            traits: [.trait(name: "IEC61966", condition: .when(traits: ["W3cCss"]))]
        ),
    ],
    targets: [
        .target(
            name: "Color",
            dependencies: [
                .product(name: "IEC", package: "iec"),
                .product(name: "IEC 61966", package: "iec-61966"),
                .product(name: "IEC 61966-2-1", package: "iec-61966-2-1"),
                .product(name: "ISO 9899", package: "iso-9899"),
                .product(name: "ISO 11664-1", package: "iso-11664-1"),
                .product(name: "ISO 11664-3", package: "iso-11664-3"),
                .product(name: "ISO 11664-4", package: "iso-11664-4"),
                .product(name: "Bottosson Oklab", package: "bottosson-oklab"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Standard Library Extensions", package: "standard-library-extensions"),
            ]
        ),
        .target(
            name: "Color ECMA 48",
            dependencies: [
                .target(name: "Color"),
                .product(name: "ECMA 48", package: "ecma-48", condition: .when(traits: ["Ecma48"])),
            ]
        ),
        .target(
            name: "Color W3C CSS",
            dependencies: [
                .target(name: "Color"),
                .product(name: "W3C", package: "w3c", condition: .when(traits: ["W3cCss"])),
                .product(name: "W3C CSS", package: "w3c-css", condition: .when(traits: ["W3cCss"])),
                .product(name: "W3C CSS Values", package: "w3c-css", condition: .when(traits: ["W3cCss"])),
                .product(name: "W3C CSS IEC 61966", package: "w3c-css", condition: .when(traits: ["W3cCss"])),
            ]
        ),
        .testTarget(
            name: "Color Tests",
            dependencies: [
                .target(name: "Color"),
                .target(name: "Color ECMA 48"),
                .product(name: "ECMA 48", package: "ecma-48", condition: .when(traits: ["Ecma48"])),
                .product(name: "ISO 11664-1", package: "iso-11664-1"),
                .product(name: "ISO 11664-3", package: "iso-11664-3"),
                .product(name: "ISO 11664-4", package: "iso-11664-4"),
                .product(name: "ISO 9899", package: "iso-9899"),
                .product(name: "Cardinal", package: "cardinal"),
            ]
        ),
        .testTarget(
            name: "Color W3C CSS Tests",
            dependencies: [
                .target(name: "Color"),
                .target(name: "Color W3C CSS"),
                .product(name: "W3C CSS", package: "w3c-css", condition: .when(traits: ["W3cCss"])),
                .product(name: "W3C CSS Values", package: "w3c-css", condition: .when(traits: ["W3cCss"])),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
