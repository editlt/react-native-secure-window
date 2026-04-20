#import "RNSecureWindowView.h"

@interface RNSecureWindowView ()
@property (nonatomic, strong) UITextField *secureField;
@property (nonatomic, assign) BOOL securityApplied;
@property (nonatomic, weak) CALayer *secureTargetLayer;
@property (nonatomic, weak) CALayer *nonSecureHostLayer;
@end

@implementation RNSecureWindowView

- (instancetype)initWithFrame:(CGRect)frame {
  if ((self = [super initWithFrame:frame])) {
    _secureField = [[UITextField alloc] init];
    _secureField.userInteractionEnabled = NO;
    _secureField.backgroundColor = [UIColor clearColor];
    _secureField.translatesAutoresizingMaskIntoConstraints = YES;
    [self addSubview:_secureField];

    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(handleCaptureChange)
                                                 name:UIScreenCapturedDidChangeNotification
                                               object:nil];
  }
  return self;
}

- (void)dealloc {
  [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)didMoveToWindow {
  [super didMoveToWindow];
  if (self.window == nil || self.securityApplied) return;
  __weak __typeof(self) weakSelf = self;
  dispatch_async(dispatch_get_main_queue(), ^{
    [weakSelf applySecureWithRetries:20];
  });
}

- (CALayer *)findSecureCanvasLayer {
  NSArray<CALayer *> *sublayers = self.secureField.layer.sublayers;
  if (sublayers.count == 0) return nil;

  for (CALayer *layer in sublayers) {
    UIView *view = nil;
    if ([layer.delegate isKindOfClass:[UIView class]]) {
      view = (UIView *)layer.delegate;
    }
    NSString *className = view ? NSStringFromClass([view class]) : NSStringFromClass([layer class]);
    if ([className containsString:@"CanvasView"] || [className containsString:@"TextLayoutCanvas"]) {
      return layer;
    }
  }

  if (@available(iOS 17.0, *)) {
    return sublayers.lastObject;
  }
  return sublayers.firstObject;
}

- (void)applySecureWithRetries:(NSInteger)retries {
  if (self.securityApplied) return;

  self.secureField.frame = self.bounds;
  self.secureField.secureTextEntry = YES;

  CALayer *target = [self findSecureCanvasLayer];
  CALayer *superLayer = self.layer.superlayer;
  if (target == nil || superLayer == nil) {
    if (retries > 0) {
      __weak __typeof(self) weakSelf = self;
      dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.05 * NSEC_PER_SEC)),
                     dispatch_get_main_queue(), ^{
        [weakSelf applySecureWithRetries:retries - 1];
      });
    }
    return;
  }

  self.nonSecureHostLayer = superLayer;
  self.secureTargetLayer = target;

  [superLayer addSublayer:self.secureField.layer];

  if ([self isBeingCaptured]) {
    [superLayer addSublayer:self.layer];
  } else {
    [target addSublayer:self.layer];
  }

  self.securityApplied = YES;
  [self setNeedsLayout];
}

- (BOOL)isBeingCaptured {
  @try {
    NSArray<UIScreen *> *screens = UIScreen.screens;
    for (UIScreen *screen in screens) {
      if (screen.isCaptured) return YES;
    }
  } @catch (__unused NSException *e) {
    return NO;
  }
  return NO;
}

- (void)handleCaptureChange {
  __weak __typeof(self) weakSelf = self;
  dispatch_async(dispatch_get_main_queue(), ^{
    [weakSelf reapplyParenting];
  });
}

- (void)reapplyParenting {
  if (!self.securityApplied) return;
  if ([self isBeingCaptured]) {
    if (self.nonSecureHostLayer) [self.nonSecureHostLayer addSublayer:self.layer];
  } else {
    if (self.secureTargetLayer) [self.secureTargetLayer addSublayer:self.layer];
  }
}

- (void)layoutSubviews {
  [super layoutSubviews];
  self.secureField.frame = self.bounds;
}

@end
