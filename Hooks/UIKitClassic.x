#import <UIKit/UIKit.h>

static UIImage *S6ClassicNavBarImage(CGFloat height) {
    CGSize size = CGSizeMake(2.0, height);
    UIGraphicsBeginImageContextWithOptions(size, YES, 0);
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();

    CGFloat colors[] = {
        0.70, 0.78, 0.86, 1.0,
        0.52, 0.63, 0.75, 1.0,
        0.43, 0.54, 0.68, 1.0,
        0.31, 0.43, 0.58, 1.0
    };
    CGFloat locs[] = {0.0, 0.49, 0.50, 1.0};
    CGGradientRef grad = CGGradientCreateWithColorComponents(cs, colors, locs, 4);
    CGContextDrawLinearGradient(ctx, grad, CGPointMake(0, 0), CGPointMake(0, height), 0);

    CGContextSetRGBFillColor(ctx, 0.17, 0.25, 0.35, 1.0);
    CGContextFillRect(ctx, CGRectMake(0, height - 1.0, 2.0, 1.0));

    CGGradientRelease(grad);
    CGColorSpaceRelease(cs);
    UIImage *img = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return [img resizableImageWithCapInsets:UIEdgeInsetsMake(0, 0, 1, 0)];
}

static UIImage *S6ClassicTabBarImage(void) {
    CGSize size = CGSizeMake(2.0, 49.0);
    UIGraphicsBeginImageContextWithOptions(size, YES, 0);
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();

    CGFloat colors[] = {
        0.22, 0.22, 0.22, 1.0,
        0.13, 0.13, 0.13, 1.0,
        0.05, 0.05, 0.05, 1.0,
        0.02, 0.02, 0.02, 1.0
    };
    CGFloat locs[] = {0.0, 0.49, 0.50, 1.0};
    CGGradientRef grad = CGGradientCreateWithColorComponents(cs, colors, locs, 4);
    CGContextDrawLinearGradient(ctx, grad, CGPointMake(0, 0), CGPointMake(0, 49.0), 0);

    CGContextSetRGBFillColor(ctx, 0.35, 0.35, 0.35, 1.0);
    CGContextFillRect(ctx, CGRectMake(0, 0, 2.0, 1.0));

    CGGradientRelease(grad);
    CGColorSpaceRelease(cs);
    UIImage *img = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return [img resizableImageWithCapInsets:UIEdgeInsetsMake(1, 0, 0, 0)];
}

%group UIKitClassicGroup

%hook UINavigationBar

- (void)layoutSubviews {
    %orig;
    UIImage *bg = S6ClassicNavBarImage(44.0);
    NSShadow *shadow = [[NSShadow alloc] init];
    shadow.shadowColor = [UIColor colorWithWhite:0.0 alpha:0.55];
    shadow.shadowOffset = CGSizeMake(0, -1.0);
    NSDictionary *attrs = @{ NSForegroundColorAttributeName: [UIColor whiteColor], NSShadowAttributeName: shadow };

#if __IPHONE_OS_VERSION_MAX_ALLOWED >= 130000
    if (@available(iOS 13.0, *)) {
        UINavigationBarAppearance *app = [[UINavigationBarAppearance alloc] init];
        [app configureWithOpaqueBackground];
        app.backgroundImage = bg;
        app.titleTextAttributes = attrs;
        self.standardAppearance = app;
        self.scrollEdgeAppearance = app;
    } else
#endif
    {
        [self setBackgroundImage:bg forBarMetrics:UIBarMetricsDefault];
        self.titleTextAttributes = attrs;
    }
    self.tintColor = [UIColor whiteColor];
}

%end

%hook UITabBar

- (void)layoutSubviews {
    %orig;
    UIImage *tabBg = S6ClassicTabBarImage();
#if __IPHONE_OS_VERSION_MAX_ALLOWED >= 130000
    if (@available(iOS 13.0, *)) {
        UITabBarAppearance *app = [[UITabBarAppearance alloc] init];
        [app configureWithOpaqueBackground];
        app.backgroundImage = tabBg;
        self.standardAppearance = app;
    } else
#endif
    {
        [self setBackgroundImage:tabBg];
    }
    self.tintColor = [UIColor colorWithRed:0.20 green:0.65 blue:1.0 alpha:1.0];
}

%end

%hook UISwitch

- (void)didMoveToWindow {
    %orig;
    self.onTintColor = [UIColor colorWithRed:0.0 green:0.49 blue:0.96 alpha:1.0];
    self.layer.shadowColor = [UIColor blackColor].CGColor;
    self.layer.shadowOffset = CGSizeMake(0, 1);
    self.layer.shadowOpacity = 0.25;
    self.layer.shadowRadius = 1.0;
}

%end

%end

void S6InitUIKitClassicHooks(void) {
    %init(UIKitClassicGroup);
}