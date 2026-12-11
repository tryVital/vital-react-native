import VitalHealthKit

/// Forwards `VitalHealthKitConfiguration` (Objective-C) calls to VitalHealthKit.
///
/// The Vital iOS SDK is a Swift package linked through the `vital-core-react-native` pod, so its
/// Clang module is not visible to Objective-C sources in this pod. Swift sources can import it.
@objc(VitalHealthKitConfigurationBridge)
public final class VitalHealthKitConfigurationBridge: NSObject {
  @objc public static func automaticConfiguration() {
    VitalHealthKitClient.automaticConfiguration()
  }

  @objc public static func configure(
    backgroundDeliveryEnabled: Bool,
    numberOfDaysToBackFill: Int,
    logsEnabled: Bool
  ) {
    VitalHealthKitClient.configure(
      backgroundDeliveryEnabled: backgroundDeliveryEnabled,
      numberOfDaysToBackFill: numberOfDaysToBackFill,
      logsEnabled: logsEnabled
    )
  }
}
