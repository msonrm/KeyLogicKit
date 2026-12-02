// swift-tools-version: 6.1
import PackageDescription

let package = Package(
    name: "KeyLogicKit",
    platforms: [.iOS(.v18)],
    products: [
        .library(name: "KeyLogicKit", targets: ["KeyLogicKit"]),
    ],
    traits: [
        .trait(name: "ZenzaiCPU", description: "Zenzai ニューラル変換（CPU）を有効にする"),
        .default(enabledTraits: ["ZenzaiCPU"]),
    ],
    dependencies: [
        .package(url: "https://github.com/azooKey/AzooKeyKanaKanjiConverter",
                 revision: "fddde10d346ed13b4ae0058327be38e8b26c8900",
                 traits: [
                     .trait(name: "ZenzaiCPU", condition: .when(traits: ["ZenzaiCPU"])),
                 ]),
    ],
    targets: [
        .target(
            name: "KeyLogicKit",
            dependencies: [
                .product(name: "KanaKanjiConverterModuleWithDefaultDictionary",
                         package: "AzooKeyKanaKanjiConverter")
            ],
            path: "Sources/KeyLogicKit",
            resources: [
                .copy("Resources/Keymaps")
            ],
            swiftSettings: [
                .interoperabilityMode(.Cxx)
            ]
        ),
        .testTarget(
            name: "KeyLogicKitTests",
            dependencies: ["KeyLogicKit"],
            path: "Tests/KeyLogicKitTests",
            swiftSettings: [
                .interoperabilityMode(.Cxx)
            ]
        ),
    ]
)
