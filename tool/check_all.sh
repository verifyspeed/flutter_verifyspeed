#!/bin/sh
# Runs the automatic checks and stops at the first failure.
# Usage: tool/check_all.sh [dart|android|ios]   (without a part: all of them)
# No check creates a verification.
# Do not run two parts at the same time: they share generated files of the example.
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
temp=$(mktemp -d)

trap 'rm -rf "$temp"' EXIT

step() {
    echo
    echo "== $1"
}

check_dart() {
    step "Get the packages"
    cd "$root"
    flutter pub get
    (cd example && flutter pub get)

    step "Format"
    dart format --output=none --set-exit-if-changed \
        lib test example/lib example/test

    step "Analyze"
    flutter analyze

    step "Dart tests"
    flutter test
    (cd example && flutter test)

    step "Package"
    # Uncommitted changes are a warning too, so warnings are only allowed with them.
    allowed=""
    [ -z "$(git status --porcelain)" ] || allowed="--ignore-warnings"
    # shellcheck disable=SC2086
    dart pub publish --dry-run $allowed > "$temp/package.txt" 2>&1 || {
        cat "$temp/package.txt"
        exit 1
    }
    grep "Total compressed archive size" "$temp/package.txt"
}

check_android() {
    step "Android release build"
    cd "$root/example"
    flutter build apk --release
}

check_ios() {
    step "iOS release build with Swift Package Manager"
    cd "$root/example"
    flutter build ios --release --no-codesign

    step "iOS release build with CocoaPods"
    # A new app, because the example only uses Swift Package Manager.
    cd "$temp"
    flutter create --platforms=ios --project-name=pods_app pods_app > /dev/null
    cd pods_app
    sed -i '' 's/^flutter:$/flutter:\
  config:\
    enable-swift-package-manager: false/' pubspec.yaml
    sed -i '' 's/IPHONEOS_DEPLOYMENT_TARGET = [0-9.]*/IPHONEOS_DEPLOYMENT_TARGET = 15.0/' \
        ios/Runner.xcodeproj/project.pbxproj
    flutter pub add flutter_verifyspeed --path "$root" > /dev/null
    flutter build ios --release --no-codesign
    grep "flutter_verifyspeed_plugin" ios/Podfile.lock > /dev/null
}

case "${1:-all}" in
    dart) check_dart ;;
    android) check_android ;;
    ios) check_ios ;;
    all)
        check_dart
        check_android
        check_ios
        ;;
    *)
        echo "Usage: tool/check_all.sh [dart|android|ios]" >&2
        exit 1
        ;;
esac

echo
echo "All checks passed"
