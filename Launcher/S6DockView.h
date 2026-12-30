#import <UIKit/UIKit.h>

@interface S6DockView : UIView

@property (nonatomic, copy) void (^onAppTap)(NSString *bundleID);

- (void)configureWithApps:(NSArray<NSDictionary *> *)apps iconSize:(CGSize)iconSize;

@end