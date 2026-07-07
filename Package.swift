// swift-tools-version: 6.3
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "keycloak-admin-client-swift",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "keycloak-admin-client-swift",
            targets: ["KeycloakAdminClient"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/swift-server/async-http-client.git", from: "1.34.0"),
        .package(url: "https://github.com/apple/swift-testing.git", from: "0.10.0"),
    ],
    targets: [
        .target(
            name: "KeycloakAdminClient",
            dependencies: [
                .product(name: "AsyncHTTPClient", package: "async-http-client")
            ],
            path: "Sources/KeycloakAdminClient"
        ),
        .testTarget(
            name: "KeycloakAdminClientTests",
            dependencies: [
                "KeycloakAdminClient",
                .product(name: "Testing", package: "swift-testing"),
                .product(name: "AsyncHTTPClient", package: "async-http-client"),
            ],
            path: "Tests/KeycloakAdminClientTests"
        ),
    ],
    swiftLanguageModes: [.v6]
)
