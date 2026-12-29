#import "S6HomeView.h"
#import "S6IconManager.h"
#import "S6DockView.h"

@interface LSApplicationProxy : NSObject
@property (nonatomic, readonly) NSString *applicationIdentifier;
@property (nonatomic, readonly) NSString *localizedName;
@property (nonatomic, readonly) NSArray *appTags;
@end

@interface LSApplicationWorkspace : NSObject
+ (instancetype)defaultWorkspace;
- (NSArray<LSApplicationProxy *> *)allInstalledApplications;
@end

@interface UIImage (SysiOS6IconPrivate)
+ (UIImage *)_applicationIconImageForBundleIdentifier:(NSString *)bundleIdentifier format:(int)format scale:(CGFloat)scale;
@end

@interface S6HomeView ()
@property (nonatomic, strong) UIScrollView *scrollView;
@property (nonatomic, strong) UIPageControl *pageControl;
@property (nonatomic, strong) S6DockView *dockView;
@property (nonatomic, strong) NSMutableArray<NSDictionary *> *appsList;
@end

@implementation S6HomeView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        _appsList = [NSMutableArray array];
        [self setupBackground];
        [self setupLayout];
        [self reloadInstalledApps];
    }
    return self;
}

- (void)setupBackground {
    // Классический фон iOS 6 (капли/сланец градиент, либо wallpaper.png если положишь)
    NSString *customWall = @"/Library/Application Support/SysiOS6/wallpaper.png";
    UIImage *wallImg = [UIImage imageWithContentsOfFile:customWall];
    if (wallImg) {
        UIImageView *bg = [[UIImageView alloc] initWithFrame:self.bounds];
        bg.image = wallImg;
        bg.contentMode = UIViewContentModeScaleAspectFill;
        bg.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        [self addSubview:bg];
    } else {
        CAGradientLayer *grad = [CAGradientLayer layer];
        grad.frame = self.bounds;
        grad.colors = @[
            (id)[UIColor colorWithRed:0.19 green:0.27 blue:0.35 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0.29 green:0.42 blue:0.51 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0.15 green:0.21 blue:0.27 alpha:1.0].CGColor
        ];
        [self.layer insertSublayer:grad atIndex:0];
    }
}

- (void)setupLayout {
    CGFloat w = self.bounds.size.width;
    CGFloat h = self.bounds.size.height;
    CGFloat topPad = 24.0;
    if (@available(iOS 11.0, *)) {
        UIWindow *kw = [UIApplication sharedApplication].keyWindow;
        if (kw.safeAreaInsets.top > 20.0) topPad = kw.safeAreaInsets.top + 4.0;
    }

    CGFloat dockH = 96.0;
    CGFloat pageCtrlH = 22.0;

    self.scrollView = [[UIScrollView alloc] initWithFrame:CGRectMake(0, topPad, w, h - topPad - dockH - pageCtrlH)];
    self.scrollView.pagingEnabled = YES;
    self.scrollView.showsHorizontalScrollIndicator = NO;
    self.scrollView.delegate = self;
    [self addSubview:self.scrollView];

    self.pageControl = [[UIPageControl alloc] initWithFrame:CGRectMake(0, h - dockH - pageCtrlH, w, pageCtrlH)];
    self.pageControl.currentPageIndicatorTintColor = [UIColor whiteColor];
    self.pageControl.pageIndicatorTintColor = [UIColor colorWithWhite:1.0 alpha:0.35];
    [self addSubview:self.pageControl];

    self.dockView = [[S6DockView alloc] initWithFrame:CGRectMake(0, h - dockH, w, dockH)];
    __weak typeof(self) weakSelf = self;
    self.dockView.onAppTap = ^(NSString *bundleID) {
        if (weakSelf.onAppLaunch) weakSelf.onAppLaunch(bundleID);
    };
    [self addSubview:self.dockView];
}

- (void)reloadInstalledApps {
    [self.appsList removeAllObjects];
    BOOL isPad = ([UIDevice currentDevice].userInterfaceIdiom == UIUserInterfaceIdiomPad);
    CGSize iconSize = isPad ? CGSizeMake(72, 72) : CGSizeMake(58, 58);

    NSArray<LSApplicationProxy *> *installed = [[LSApplicationWorkspace defaultWorkspace] allInstalledApplications];
    for (LSApplicationProxy *proxy in installed) {
        NSString *bid = proxy.applicationIdentifier;
        NSString *name = proxy.localizedName ?: bid;
        if (!bid.length) continue;
        if ([proxy respondsToSelector:@selector(appTags)] && [proxy.appTags containsObject:@"hidden"]) continue;
        if ([bid hasPrefix:@"com.apple.webapp"] || [bid isEqualToString:@"com.apple.springboard"]) continue;

        UIImage *sysIcon = nil;
        if ([UIImage respondsToSelector:@selector(_applicationIconImageForBundleIdentifier:format:scale:)]) {
            sysIcon = [UIImage _applicationIconImageForBundleIdentifier:bid format:2 scale:[UIScreen mainScreen].scale];
        }
        UIImage *s6Icon = [[S6IconManager sharedManager] iconForBundleID:bid appName:name fallbackIcon:sysIcon size:iconSize applyGloss:YES];
        if (s6Icon) {
            [self.appsList addObject:@{ @"bundleID": bid, @"name": name, @"icon": s6Icon }];
        }
    }

    // Первые 4 (или 6 для iPad) идут в док
    NSUInteger dockCount = MIN(isPad ? 6 : 4, self.appsList.count);
    NSArray *dockApps = [self.appsList subarrayWithRange:NSMakeRange(0, dockCount)];
    [self.dockView configureWithApps:dockApps iconSize:iconSize];

    NSArray *gridApps = (self.appsList.count > dockCount)
        ? [self.appsList subarrayWithRange:NSMakeRange(dockCount, self.appsList.count - dockCount)]
        : @[];

    for (UIView *sub in self.scrollView.subviews) [sub removeFromSuperview];

    NSUInteger cols = isPad ? 5 : 4;
    NSUInteger rows = isPad ? 4 : (self.bounds.size.height > 600 ? 5 : 4);
    NSUInteger perPage = cols * rows;
    NSUInteger pages = MAX(1, (gridApps.count + perPage - 1) / perPage);

    CGFloat w = self.scrollView.bounds.size.width;
    CGFloat h = self.scrollView.bounds.size.height;
    self.scrollView.contentSize = CGSizeMake(w * pages, h);
    self.pageControl.numberOfPages = pages;

    CGFloat hSpacing = (w - cols * iconSize.width) / (cols + 1);
    CGFloat vSpacing = (h - rows * (iconSize.height + 20)) / (rows + 1);

    for (NSUInteger i = 0; i < gridApps.count; i++) {
        NSUInteger page = i / perPage;
        NSUInteger idx = i % perPage;
        NSUInteger row = idx / cols;
        NSUInteger col = idx % cols;

        NSDictionary *info = gridApps[i];
        CGFloat x = page * w + hSpacing + col * (iconSize.width + hSpacing);
        CGFloat y = vSpacing + row * (iconSize.height + 20 + vSpacing);

        UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
        btn.frame = CGRectMake(x, y, iconSize.width, iconSize.height);
        [btn setImage:info[@"icon"] forState:UIControlStateNormal];
        btn.layer.shadowColor = [UIColor blackColor].CGColor;
        btn.layer.shadowOffset = CGSizeMake(0, 3);
        btn.layer.shadowOpacity = 0.5;
        btn.layer.shadowRadius = 2.5;
        btn.accessibilityIdentifier = info[@"bundleID"];
        [btn addTarget:self action:@selector(gridAppTapped:) forControlEvents:UIControlEventTouchUpInside];
        [self.scrollView addSubview:btn];

        UILabel *lbl = [[UILabel alloc] initWithFrame:CGRectMake(x - 8, y + iconSize.height + 3, iconSize.width + 16, 15)];
        lbl.text = info[@"name"];
        lbl.textColor = [UIColor whiteColor];
        lbl.font = [UIFont boldSystemFontOfSize:11.0];
        lbl.textAlignment = NSTextAlignmentCenter;
        lbl.shadowColor = [UIColor colorWithWhite:0 alpha:0.85];
        lbl.shadowOffset = CGSizeMake(0, 1);
        [self.scrollView addSubview:lbl];
    }
}

- (void)gridAppTapped:(UIButton *)sender {
    if (self.onAppLaunch && sender.accessibilityIdentifier) {
        self.onAppLaunch(sender.accessibilityIdentifier);
    }
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    CGFloat w = scrollView.bounds.size.width;
    if (w > 0) {
        self.pageControl.currentPage = (NSInteger)round(scrollView.contentOffset.x / w);
    }
}

@end