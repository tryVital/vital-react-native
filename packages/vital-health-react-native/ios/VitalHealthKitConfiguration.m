#import "VitalHealthKitConfiguration.h"
#import <React/RCTBridgeModule.h>

#if __has_include(<vital_health_react_native/vital_health_react_native-Swift.h>)
#import <vital_health_react_native/vital_health_react_native-Swift.h>
#else
#import "vital_health_react_native-Swift.h"
#endif

@implementation VitalHealthKitConfiguration

+ (void)automaticConfiguration {
  [VitalHealthKitConfigurationBridge automaticConfiguration];
}

+ (void)configureWithBackgroundDeliveryEnabled:(BOOL)backgroundDeliveryEnabled numberOfDaysToBackFill:(int)numberOfDaysToBackFill enableLogs:(BOOL)enableLogs {
  [VitalHealthKitConfigurationBridge configureWithBackgroundDeliveryEnabled:backgroundDeliveryEnabled numberOfDaysToBackFill:numberOfDaysToBackFill logsEnabled:enableLogs];
}

@end
