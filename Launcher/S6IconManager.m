#import "S6IconManager.h"

#define ICONS_BASE_PATH @"/Library/Application Support/SysiOS6/Icons"

@interface S6IconManager ()
@property (nonatomic, strong) NSDictionary<NSString *, NSString *> *bundleToIconName;
@property (nonatomic, strong) NSCache<NSString *, UIImage *> *cache;
@end

@implementation S6IconManager

+ (instancetype)sharedManager {
    static S6IconManager *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[S6IconManager alloc] init];
    });
    return instance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _cache = [[NSCache alloc] init];
        _bundleToIconName = @{
            @"com.apple.mobilephone":       @"Phone",
            @"com.apple.MobileSMS":         @"Messages",
            @"com.apple.mobilesafari":      @"Safari",
            @"com.apple.Music":             @"Music",
            @"com.apple.mobilemail":        @"Mail",
            @"com.apple.Preferences":       @"Settings",
            @"com.apple.mobileslideshow":   @"Photos",
            @"com.apple.camera":            @"Camera",
            @"com.apple.weather":           @"Weather",
            @"com.apple.mobilecal":         @"Calendar",
            @"com.apple.mobilenotes":       @"Notes",
            @"com.apple.reminders":         @"Reminders",
            @"com.apple.mobiletimer":       @"Clock",
            @"com.apple.Maps":              @"Maps",
            @"com.apple.videos":            @"Videos",
            @"com.apple.tv":                @"Videos",
            @"com.apple.stocks":            @"Stocks",
            @"com.apple.MobileStore":       @"iTunes",
            @"com.apple.AppStore":          @"App Store",
            @"com.apple.Passbook":          @"Passbook",
            @"com.apple.gamecenter":        @"Game Center",
            @"com.apple.facetime":          @"FaceTime",
            @"com.apple.calculator":        @"Calculator",
            @"com.apple.compass":           @"Compass",
            @"com.apple.VoiceMemos":        @"Voice Memos",
            @"com.apple.mobileaddressbook": @"Contacts",
            @"com.apple.Fitness":           @"Fitness",
            @"com.apple.freeform":          @"Freeform",
            @"com.apple.clips":             @"Clips",
            @"com.apple.Magnifier":         @"Magnifier",
            @"com.saurik.Cydia":            @"Cydia",
            @"com.google.ios.youtube":      @"YouTube"
        };
    }
    return self;
}

- (UIImage *)findRawIconNamed:(NSString *)name {
    if (!name.length) return nil;
    BOOL isPad = ([UIDevice currentDevice].userInterfaceIdiom == UIUserInterfaceIdiomPad);
    NSArray *searchDirs = isPad
        ? @[@"iPad", @"Apple", @"ThirdParty", @"iPhone", @""]
        : @[@"iPhone", @"Apple", @"ThirdParty", @"iPad", @""];

    NSFileManager *fm = [NSFileManager defaultManager];
    NSString *targetLower = [[name stringByAppendingString:@".png"] lowercaseString];

    for (NSString *dir in searchDirs) {
        NSString *fullDir = dir.length ? [ICONS_BASE_PATH stringByAppendingPathComponent:dir] : ICONS_BASE_PATH;
        NSDirectoryEnumerator *enumerator = [fm enumeratorAtPath:fullDir];
        NSString *file;
        while ((file = [enumerator nextObject])) {
            if ([[file.lastPathComponent lowercaseString] isEqualToString:targetLower]) {
                UIImage *img = [UIImage imageWithContentsOfFile:[fullDir stringByAppendingPathComponent:file]];
                if (img) return img;
            }
        }
    }
    return nil;
}

- (UIImage *)iconForBundleID:(NSString *)bundleID
                     appName:(NSString *)appName
                fallbackIcon:(UIImage *)systemIcon
                        size:(CGSize)size
                  applyGloss:(BOOL)applyGloss {
    NSString *cacheKey = [NSString stringWithFormat:@"%@_%dx%d_%d", bundleID, (int)size.width, (int)size.height, applyGloss];
    UIImage *cached = [self.cache objectForKey:cacheKey];
    if (cached) return cached;

    NSString *mappedName = self.bundleToIconName[bundleID];
    UIImage *raw = [self findRawIconNamed:mappedName];
    if (!raw && appName.length) {
        raw = [self findRawIconNamed:appName];
    }

    BOOL isFromRepo = (raw != nil);
    if (!raw) raw = systemIcon;
    if (!raw) return nil;

    UIGraphicsBeginImageContextWithOptions(size, NO, [UIScreen mainScreen].scale);
    CGContextRef ctx = UIGraphicsGetCurrentContext();

    CGRect rect = CGRectMake(0, 0, size.width, size.height);
    CGFloat radius = size.width * 0.175;
    UIBezierPath *clipPath = [UIBezierPath bezierPathWithRoundedRect:rect cornerRadius:radius];
    [clipPath addClip];

    [raw drawInRect:rect];

    if (applyGloss && !isFromRepo) {
        CGContextSaveGState(ctx);
        CGRect glossRect = CGRectMake(-size.width * 0.25, -size.height * 0.48,
                                      size.width * 1.5, size.height * 0.96);
        UIBezierPath *glossPath = [UIBezierPath bezierPathWithOvalInRect:glossRect];
        [glossPath addClip];

        CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
        CGFloat colors[] = { 1.0, 1.0, 1.0, 0.52, 1.0, 1.0, 1.0, 0.12 };
        CGGradientRef grad = CGGradientCreateWithColorComponents(cs, colors, NULL, 2);
        CGContextDrawLinearGradient(ctx, grad, CGPointMake(0, 0), CGPointMake(0, size.height * 0.5), 0);
        CGGradientRelease(grad);
        CGColorSpaceRelease(cs);
        CGContextRestoreGState(ctx);
    }

    [[UIColor colorWithWhite:1.0 alpha:0.15] setStroke];
    clipPath.lineWidth = 1.0;
    [clipPath stroke];

    UIImage *result = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();

    if (result) [self.cache setObject:result forKey:cacheKey];
    return result;
}

- (UIView *)classicBadgeWithText:(NSString *)text {
    if (!text.length || [text isEqualToString:@"0"]) return nil;

    UIFont *font = [UIFont boldSystemFontOfSize:13.0];
    CGSize textSize = [text sizeWithAttributes:@{NSFontAttributeName: font}];
    CGFloat height = 22.0;
    CGFloat width = MAX(height, textSize.width + 14.0);

    UIView *container = [[UIView alloc] initWithFrame:CGRectMake(0, 0, width, height)];
    container.backgroundColor = [UIColor clearColor];
    container.layer.shadowColor = [UIColor blackColor].CGColor;
    container.layer.shadowOffset = CGSizeMake(0, 2);
    container.layer.shadowOpacity = 0.65;
    container.layer.shadowRadius = 2.0;

    UIGraphicsBeginImageContextWithOptions(CGSizeMake(width, height), NO, 0);
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    CGRect outerRect = CGRectInset(CGRectMake(0, 0, width, height), 1.5, 1.5);
    UIBezierPath *bgPath = [UIBezierPath bezierPathWithRoundedRect:outerRect cornerRadius:outerRect.size.height / 2.0];

    CGContextSaveGState(ctx);
    [bgPath addClip];
    CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
    CGFloat redColors[] = { 0.98, 0.25, 0.25, 1.0, 0.72, 0.00, 0.00, 1.0 };
    CGGradientRef redGrad = CGGradientCreateWithColorComponents(cs, redColors, NULL, 2);
    CGContextDrawLinearGradient(ctx, redGrad, CGPointMake(0, 0), CGPointMake(0, height), 0);

    CGRect shineRect = CGRectMake(0, 0, width, height * 0.48);
    CGFloat shineColors[] = { 1.0, 1.0, 1.0, 0.55, 1.0, 1.0, 1.0, 0.10 };
    CGGradientRef shineGrad = CGGradientCreateWithColorComponents(cs, shineColors, NULL, 2);
    CGContextClipToRect(ctx, shineRect);
    CGContextDrawLinearGradient(ctx, shineGrad, CGPointMake(0, 0), CGPointMake(0, shineRect.size.height), 0);

    CGGradientRelease(redGrad);
    CGGradientRelease(shineGrad);
    CGColorSpaceRelease(cs);
    CGContextRestoreGState(ctx);

    [[UIColor whiteColor] setStroke];
    bgPath.lineWidth = 2.0;
    [bgPath stroke];

    UIImage *badgeImg = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();

    UIImageView *bgView = [[UIImageView alloc] initWithImage:badgeImg];
    [container addSubview:bgView];

    UILabel *label = [[UILabel alloc] initWithFrame:container.bounds];
    label.text = text;
    label.textColor = [UIColor whiteColor];
    label.font = font;
    label.textAlignment = NSTextAlignmentCenter;
    label.shadowColor = [UIColor colorWithWhite:0 alpha:0.5];
    label.shadowOffset = CGSizeMake(0, -1);
    [container addSubview:label];

    return container;
}

@end