require "json"

package = JSON.parse(File.read(File.join(__dir__, "package.json")))

Pod::Spec.new do |s|
  s.name         = "vital-devices-react-native"
  s.version      = package["version"]
  s.summary      = package["description"]
  s.homepage     = package["homepage"]
  s.license      = { :type => "Adept Labs Enterprise Edition", :file => "LICENSE" }
  s.authors      = package["author"]

  s.platforms    = { :ios => "14.0" }
  s.source       = { :git => "https://github.com/tryVital/vital-react-native.git", :tag => "#{s.version}" }

  s.source_files = "ios/**/*.{h,m,mm,swift}"

  s.dependency "vital-core-react-native"

  # The Vital iOS SDK is distributed through Swift Package Manager.
  # `spm_dependency` is provided by React Native's CocoaPods scripts (React Native 0.75+).
  #
  # VitalDevices is linked through the vital-core-react-native pod, which owns the `vital-ios`
  # Swift package. Linking it here instead would embed a second copy of VitalCore.
  spm_dependency(Struct.new(:name).new("vital-core-react-native"),
    url: "https://github.com/tryVital/vital-ios.git",
    requirement: { kind: "upToNextMinorVersion", minimumVersion: "1.10.0" },
    products: ["VitalDevices"]
  )

  # Make the Swift package modules visible to this pod, which does not link them directly.
  s.pod_target_xcconfig = {
    "SWIFT_INCLUDE_PATHS" => "$(inherited) \"${SYMROOT}/${CONFIGURATION}${EFFECTIVE_PLATFORM_NAME}\""
  }

  install_modules_dependencies(s)
end
