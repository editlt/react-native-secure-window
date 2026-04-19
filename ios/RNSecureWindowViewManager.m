#import "RNSecureWindowViewManager.h"
#import "RNSecureWindowView.h"

@implementation RNSecureWindowViewManager

RCT_EXPORT_MODULE(RNSecureWindowView)

- (UIView *)view {
  return [[RNSecureWindowView alloc] init];
}

@end
