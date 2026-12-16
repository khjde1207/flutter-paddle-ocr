// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "flutter_paddle_ocr_v5",
    platforms: [.iOS("15.0")],
    products: [
        .library(name: "flutter-paddle-ocr-v5", type: .static, targets: ["flutter_paddle_ocr_v5"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework")
    ],
    targets: [
        .target(
            name: "flutter_paddle_ocr_v5",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework"),
                "PaddleOcrNative"
            ],
            resources: [.process("PrivacyInfo.xcprivacy")]
        ),
        .target(
            name: "PaddleOcrNative",
            dependencies: ["opencv2", "onnxruntime"],
            cxxSettings: [.define("TARGET_IOS", to: "1")],
            linkerSettings: [
                .linkedFramework("CoreML"),
                .linkedFramework("Accelerate"),
                .linkedFramework("CoreGraphics"),
                .linkedFramework("ImageIO"),
                .linkedLibrary("c++"),
                .linkedLibrary("z")
            ]
        ),
        .binaryTarget(
            name: "opencv2",
            url: "https://github.com/khjde1207/flutter-paddle-ocr/releases/download/ios-binaries-v1/opencv2-4.10.0.xcframework.zip",
            checksum: "83bfa010f6837b3c7a2fd94cae4a8fef623ea92ffb56ec48c6fce9cf23c9f915"
        ),
        .binaryTarget(
            name: "onnxruntime",
            url: "https://github.com/khjde1207/flutter-paddle-ocr/releases/download/ios-binaries-v1/onnxruntime-ios-1.20.0.xcframework.zip",
            checksum: "d92cacf2ec95cddff5b4b87695b7772563cba0de6cfa28c81627ed2a8f9c399c"
        )
    ],
    cxxLanguageStandard: .cxx14
)
