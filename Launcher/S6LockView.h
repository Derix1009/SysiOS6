#import <UIKit/UIKit.h>

@interface S6LockView : UIView

@property (nonatomic, copy) void (^onUnlock)(void);

- (void)updateClock;
- (void)resetSlider;

@end