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
            url: "https://github.com/khjde1207/flutter-paddle-ocr/releases/download/ios-binaries-v2/opencv2-4.10.0.xcframework.zip",
            checksum: "f8ff76b24a5eeb2d1755a0851ebf843e99af6b39fb1058a0d20600cb2e29a361"
        ),
        .binaryTarget(
            name: "onnxruntime",
            url: "https://github.com/khjde1207/flutter-paddle-ocr/releases/download/ios-binaries-v2/onnxruntime-ios-1.20.0.xcframework.zip",
            checksum: "669fef098f2790b67a04b73d3f7989162aeeada1f377717cb42507565593047f"
        )
    ],
    cxxLanguageStandard: .cxx14
)
