#import <UIKit/UIKit.h>

@interface S6HomeView : UIView <UIScrollViewDelegate>

@property (nonatomic, copy) void (^onAppLaunch)(NSString *bundleID);

- (void)reloadInstalledApps;

@end