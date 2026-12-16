// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "flutter_paddle_ocr_v5",
    platforms: [.iOS("13.0")],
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
        .binaryTarget(name: "opencv2", path: "Frameworks/opencv2.xcframework"),
        .binaryTarget(name: "onnxruntime", path: "Frameworks/onnxruntime.xcframework")
    ],
    cxxLanguageStandard: .cxx14
)
