#import <UIKit/UIKit.h>

@interface S6IconManager : NSObject

+ (instancetype)sharedManager;

- (UIImage *)iconForBundleID:(NSString *)bundleID
                     appName:(NSString *)appName
                fallbackIcon:(UIImage *)systemIcon
                        size:(CGSize)size
                  applyGloss:(BOOL)applyGloss;

- (UIView *)classicBadgeWithText:(NSString *)text;

@end