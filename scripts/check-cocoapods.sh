#!/bin/bash
# Builds a new app that uses CocoaPods with the plugin, and runs the integration test in it.
# The example app uses Swift Package Manager, so it can't cover this.
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "usage: $0 <simulator-udid>" >&2
  exit 2
fi
simulator="$1"
package="$(cd "$(dirname "$0")/../cohortwire" && pwd)"

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
app="$work/cocoapods_app"

flutter create --platforms=ios --org com.cohortwire.flutter --project-name cocoapods_app "$app" >/dev/null
cd "$app"

/usr/bin/sed -i '' $'s/^flutter:$/flutter:\\\n  config:\\\n    enable-swift-package-manager: false/' pubspec.yaml
grep -q 'enable-swift-package-manager: false' pubspec.yaml
flutter pub add "cohortwire:{\"path\":\"$package\"}" 'dev:integration_test:{"sdk":"flutter"}' >/dev/null

/usr/bin/sed -i '' -E 's/IPHONEOS_DEPLOYMENT_TARGET = [0-9.]+/IPHONEOS_DEPLOYMENT_TARGET = 15.0/' ios/Runner.xcodeproj/project.pbxproj
cat > ios/Podfile <<'EOF'
platform :ios, '15.0'
ENV['COCOAPODS_DISABLE_STATS'] = 'true'
project 'Runner', { 'Debug' => :debug, 'Profile' => :release, 'Release' => :release }

settings = File.read(File.join(__dir__, 'Flutter', 'Generated.xcconfig'))
flutter_root = settings[/^FLUTTER_ROOT=(.*)$/, 1].strip
require File.join(flutter_root, 'packages', 'flutter_tools', 'bin', 'podhelper')
flutter_ios_podfile_setup

target 'Runner' do
  use_frameworks!
  flutter_install_all_ios_pods __dir__
end

post_install do |installer|
  installer.pods_project.targets.each do |target|
    flutter_additional_ios_build_settings(target)
    # Flutter's own pod asks for an iOS version that Xcode 27 no longer builds for.
    target.build_configurations.each { |c| c.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '15.0' }
  end
end
EOF

cp -R "$package/example/integration_test" .
# An earlier xcodebuild test run can leave the simulator shut down.
xcrun simctl bootstatus "$simulator" -b >/dev/null
flutter test integration_test -d "$simulator"

# Without this, a Flutter change that turns Swift Package Manager back on would go unnoticed.
grep -q 'cohortwire (from' ios/Podfile.lock
