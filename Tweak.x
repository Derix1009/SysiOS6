#import <UIKit/UIKit.h>
#import "S6HomeView.h"
#import "S6LockView.h"

extern void S6InitUIKitClassicHooks(void);
extern void S6InitSoundHooks(void);

@interface UIApplication (SysiOS6Private)
- (BOOL)launchApplicationWithIdentifier:(NSString *)identifier suspended:(BOOL)suspended;
@end

static UIWindow *s6Window = nil;
static S6HomeView *s6HomeView = nil;
static S6LockView *s6LockView = nil;

static void S6ShowLockScreen(void) {
    if (!s6LockView && s6Window) {
        s6LockView = [[S6LockView alloc] initWithFrame:s6Window.bounds];
        s6LockView.onUnlock = ^{
            [UIView animateWithDuration:0.35 animations:^{
                s6LockView.alpha = 0.0;
            } completion:^(BOOL finished) {
                s6LockView.hidden = YES;
                [s6LockView resetSlider];
            }];
        };
        [s6Window addSubview:s6LockView];
    }
    s6LockView.alpha = 1.0;
    s6LockView.hidden = NO;
    [s6LockView updateClock];
}

%group SpringBoardGroup

%hook SpringBoard

- (void)applicationDidFinishLaunching:(id)application {
    %orig;
    CGRect bounds = [UIScreen mainScreen].bounds;
    s6Window = [[UIWindow alloc] initWithFrame:bounds];
    s6Window.windowLevel = UIWindowLevelNormal + 1;

    UIViewController *vc = [[UIViewController alloc] init];
    s6HomeView = [[S6HomeView alloc] initWithFrame:bounds];
    s6HomeView.onAppLaunch = ^(NSString *bundleID) {
        UIApplication *app = [UIApplication sharedApplication];
        if ([app respondsToSelector:@selector(launchApplicationWithIdentifier:suspended:)]) {
            [app launchApplicationWithIdentifier:bundleID suspended:NO];
        }
    };
    vc.view = s6HomeView;
    s6Window.rootViewController = vc;
    [s6Window makeKeyAndVisible];

    [[NSNotificationCenter defaultCenter] addObserverForName:@"SBScreenLockDidLockNotification"
                                                      object:nil
                                                       queue:[NSOperationQueue mainQueue]
                                                  usingBlock:^(NSNotification *note) {
        S6ShowLockScreen();
    }];
}

%end

%end

%ctor {
    S6InitSoundHooks();
    S6InitUIKitClassicHooks();

    if ([[NSBundle mainBundle].bundleIdentifier isEqualToString:@"com.apple.springboard"]) {
        %init(SpringBoardGroup);
    }
}