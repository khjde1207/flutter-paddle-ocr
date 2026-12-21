#!/usr/bin/env bash
# Maintainer build for new release assets. SwiftPM downloads published archives.
set -euo pipefail

ios="$(cd "$(dirname "$0")" && pwd)"
out="$ios/flutter_paddle_ocr_v5/Frameworks"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

verify() {
  printf '%s  %s\n' "$1" "$2" | shasum -a 256 -c -
}

if [[ "$(uname -s)" != Darwin ]]; then
  echo "Building the OpenCV XCFramework requires macOS and Xcode." >&2
  exit 1
fi
# Normalize platform metadata for Xcode and App Store validation.
curl -fL --retry 3 -o "$work/onnxruntime.zip" https://github.com/csukuangfj/onnxruntime-libs/releases/download/v1.28.2/onnxruntime-ios-static-xcframework-1.28.2.xcframework.zip
verify 2c2299acbb461d26d4bac4bc85985d40e7c7177ed6072703ae0846d88b0b4599 "$work/onnxruntime.zip"
unzip -q "$work/onnxruntime.zip" -d "$work"
bash "$ios/normalize_framework_metadata.sh" "$work/onnxruntime.xcframework"

xcrun --sdk iphoneos --show-sdk-path
xcrun --sdk iphonesimulator --show-sdk-path
cmake --version

curl -fL --retry 3 https://codeload.github.com/opencv/opencv/tar.gz/refs/tags/4.10.0 -o "$work/opencv.tar.gz"
verify b2171af5be6b26f7a06b1229948bbb2bdaa74fcf5cd097e0af6378fce50a6eb9 "$work/opencv.tar.gz"
tar -xzf "$work/opencv.tar.gz" -C "$work"
src="$work/opencv-4.10.0"
exclude=()
for dir in "$src"/modules/*; do
  case "${dir##*/}" in
    core|imgproc|imgcodecs) ;;
    *) exclude+=(--without "${dir##*/}") ;;
  esac
done

# OpenCV 4.10 uses older CMake policies in its bundled third-party projects.
export CMAKE_POLICY_VERSION_MINIMUM="${CMAKE_POLICY_VERSION_MINIMUM:-3.5}"
python3 "$src/platforms/apple/build_xcframework.py" -o "$work/build" \
  --build_only_specified_archs --iphoneos_archs arm64 \
  --iphonesimulator_archs arm64,x86_64 --iphoneos_deployment_target 15.0 \
  --disable-bitcode --disable AVFOUNDATION --disable IPP "${exclude[@]}"

cv="$work/build/opencv2.xcframework"
for slice in ios-arm64 ios-arm64_x86_64-simulator; do
  framework="$cv/$slice/opencv2.framework"
  # Xcode requires a shallow framework bundle on iOS.
  (
    cd "$framework"
    if [[ -d Versions/Current ]]; then
      unlink Headers
      unlink Modules
      unlink Resources
      unlink opencv2
      mv Versions/Current/{Headers,opencv2} .
      if [[ -d Versions/Current/Modules ]]; then mv Versions/Current/Modules .; fi
      mv Versions/Current/Resources/* .
      rm -rf Versions
    fi
    plutil -replace CFBundleExecutable -string opencv2 Info.plist
  )
  modules="$framework/Headers/opencv_modules.hpp"
  for module in CORE IMGPROC IMGCODECS; do
    grep -q "^#define HAVE_OPENCV_$module$" "$modules"
  done
  if grep '^#define HAVE_OPENCV_' "$modules" | grep -Ev '_(CORE|IMGPROC|IMGCODECS)$'; then
    echo "Unexpected OpenCV module in $slice" >&2
    exit 1
  fi
  xcrun nm -arch all -u "$framework/opencv2" > "$work/symbols"
  if grep -E 'AVCapture|CvVideoCamera|CvPhotoCamera' "$work/symbols"; then
    echo "Camera references found in $slice" >&2
    exit 1
  fi
done

bash "$ios/normalize_framework_metadata.sh" "$cv"

mkdir -p "$out"
(cd "$work/build" && zip -qry "$work/opencv2-4.10.0.xcframework.zip" opencv2.xcframework)
mv "$work/opencv2-4.10.0.xcframework.zip" "$out/"
(cd "$work" && zip -Xqry "onnxruntime-ios-1.28.2.xcframework.zip" onnxruntime.xcframework)
mv "$work/onnxruntime-ios-1.28.2.xcframework.zip" "$out/"
cp "$src/LICENSE" "$out/OpenCV-LICENSE.txt"
shasum -a 256 "$out"/*.xcframework.zip
