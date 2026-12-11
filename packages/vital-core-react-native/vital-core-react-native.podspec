require "json"
require_relative "ios/vital_spm_workaround"

package = JSON.parse(File.read(File.join(__dir__, "package.json")))

Pod::Spec.new do |s|
  s.name         = "vital-core-react-native"
  s.version      = package["version"]
  s.summary      = package["description"]
  s.homepage     = package["homepage"]
  s.license      = package["license"]
  s.authors      = package["author"]

  s.platforms    = { :ios => "14.0" }
  s.source       = { :git => "https://github.com/tryVital/vital-react-native.git", :tag => "#{s.version}" }

  s.source_files = "ios/**/*.{h,m,mm,swift}"

  # The Vital iOS SDK is distributed through Swift Package Manager.
  # `spm_dependency` is provided by React Native's CocoaPods scripts (React Native 0.75+).
  #
  # vital-core-react-native is the only pod that links the `vital-ios` Swift package.
  # vital-health-react-native and vital-devices-react-native register their products
  # (VitalHealthKit, VitalDevices) onto this pod, so that VitalCore is linked exactly once.
  spm_dependency(s,
    url: "https://github.com/tryVital/vital-ios.git",
    requirement: { kind: "upToNextMinorVersion", minimumVersion: "1.10.0" },
    products: ["VitalCore"]
  )

  install_modules_dependencies(s)
end
