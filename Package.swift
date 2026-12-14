// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "markdown-html-render",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Markdown HTML Render", targets: ["Markdown HTML Render"]),
        .library(name: "Markdown HTML Render SwiftUI", targets: ["Markdown HTML Render SwiftUI"]),

    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/apple", branch: "main"),
        .package(url: "https://github.com/rule-codes/apple-docc", branch: "main"),
        .package(url: "https://github.com/rule-codes/commonmark", branch: "main"),
        .package(url: "https://github.com/rule-codes/html-render", branch: "main"),
        .package(url: "https://github.com/rule-codes/css", branch: "main"),
        .package(url: "https://github.com/rule-codes/css-html-render", branch: "main"),
        .package(url: "https://github.com/rule-codes/css-html-layout-render", branch: "main"),
        .package(url: "https://github.com/rule-codes/layout", branch: "main"),
        .package(url: "https://github.com/rule-codes/ownership", branch: "main"),
        .package(url: "https://github.com/rule-codes/renderer", branch: "main", traits: ["Byte"]),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),

    ],
    targets: [
        .target(
            name: "Markdown HTML Render",
            dependencies: [
                .product(name: "HTML Render", package: "html-render"),
                .product(name: "CSS HTML Rendering", package: "css-html-render"),
                .product(name: "CSS", package: "css"),
                .product(name: "CSS Theming", package: "css"),
                .product(name: "CSS HTML Layout Render", package: "css-html-layout-render"),
                .product(name: "Layout", package: "layout"),
                .product(name: "Apple", package: "apple"),
                .product(name: "Apple DocC", package: "apple-docc"),
                .product(name: "CommonMark", package: "commonmark"),
                .product(name: "Ownership", package: "ownership"),
                .product(name: "Renderer Document", package: "renderer"),
                .product(name: "Standard Library Extensions", package: "standard-library-extensions"),
            ]
        ),
        .target(
            name: "Markdown HTML Render SwiftUI",
            dependencies: [
                .target(name: "Markdown HTML Render"),
                .product(name: "HTML Render SwiftUI WebKit", package: "html-render"),
            ]
        ),

        .testTarget(
            name: "Markdown HTML Render Tests",
            dependencies: [
                .target(name: "Markdown HTML Render"),
                .product(name: "HTML Render Test Support", package: "html-render"),
            ],
            path: "Tests/Markdown HTML Render Tests"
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
