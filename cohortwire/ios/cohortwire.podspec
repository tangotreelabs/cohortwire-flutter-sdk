Pod::Spec.new do |s|
  s.name = 'cohortwire'
  s.version = '0.2.0'
  s.summary = 'Cohortwire SDK for Flutter apps.'
  s.homepage = 'https://cohortwire.com'
  s.license = { :type => 'Commercial', :file => '../LICENSE' }
  s.author = { 'TangoTree labs LLP' => 'support@tangotreelabs.com' }
  s.source = { :path => '.' }
  s.source_files = 'cohortwire/Sources/cohortwire/**/*.swift'
  # Bundled, because CocoaPods doesn't download anything for a pod installed from a local path,
  # which is how Flutter installs plugins.
  s.vendored_frameworks = 'Frameworks/CohortwireSDK.xcframework'
  s.dependency 'Flutter'
  s.platform = :ios, '15.0'
  s.swift_version = '5.0'
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES' }
end
