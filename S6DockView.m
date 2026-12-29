#import "S6DockView.h"

@interface S6DockView ()
@property (nonatomic, strong) NSMutableArray<UIButton *> *buttons;
@end

@implementation S6DockView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        _buttons = [NSMutableArray array];
        self.backgroundColor = [UIColor clearColor];
    }
    return self;
}

- (void)drawRect:(CGRect)rect {
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    CGFloat w = rect.size.width;
    CGFloat h = rect.size.height;
    CGFloat shelfH = 44.0;
    CGFloat shelfY = h - shelfH;

    // 3D стеклянная трапеция дока iOS 6
    CGMutablePathRef path = CGPathCreateMutable();
    CGPathMoveToPoint(path, NULL, 18.0, shelfY);
    CGPathAddLineToPoint(path, NULL, w - 18.0, shelfY);
    CGPathAddLineToPoint(path, NULL, w, h - 8.0);
    CGPathAddLineToPoint(path, NULL, 0, h - 8.0);
    CGPathCloseSubpath(path);

    CGContextSaveGState(ctx);
    CGContextAddPath(ctx, path);
    CGContextClip(ctx);

    CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
    CGFloat colors[] = {
        0.85, 0.88, 0.92, 0.42,
        0.55, 0.60, 0.68, 0.55,
        0.30, 0.34, 0.40, 0.72
    };
    CGFloat locs[] = {0.0, 0.5, 1.0};
    CGGradientRef grad = CGGradientCreateWithColorComponents(cs, colors, locs, 3);
    CGContextDrawLinearGradient(ctx, grad, CGPointMake(0, shelfY), CGPointMake(0, h - 8.0), 0);
    CGGradientRelease(grad);
    CGColorSpaceRelease(cs);
    CGContextRestoreGState(ctx);
    CGPathRelease(path);

    // Передняя толстая грань стекла
    CGContextSetRGBFillColor(ctx, 0.78, 0.82, 0.88, 0.75);
    CGContextFillRect(ctx, CGRectMake(0, h - 8.0, w, 2.0));
    CGContextSetRGBFillColor(ctx, 0.25, 0.28, 0.32, 0.85);
    CGContextFillRect(ctx, CGRectMake(0, h - 6.0, w, 6.0));
}

- (void)configureWithApps:(NSArray<NSDictionary *> *)apps iconSize:(CGSize)iconSize {
    for (UIView *sub in self.subviews) [sub removeFromSuperview];
    [self.buttons removeAllObjects];

    NSUInteger count = apps.count;
    if (count == 0) return;

    CGFloat totalW = self.bounds.size.width;
    CGFloat spacing = (totalW - count * iconSize.width) / (count + 1);
    CGFloat iconY = 8.0;

    for (NSUInteger i = 0; i < count; i++) {
        NSDictionary *info = apps[i];
        UIImage *icon = info[@"icon"];
        NSString *bundleID = info[@"bundleID"];
        NSString *name = info[@"name"];

        CGFloat x = spacing + i * (iconSize.width + spacing);

        // Отражение иконки в стеклянном доке
        UIImageView *reflection = [[UIImageView alloc] initWithFrame:CGRectMake(x, iconY + iconSize.height + 2, iconSize.width, iconSize.height * 0.45)];
        reflection.image = icon;
        reflection.contentMode = UIViewContentModeScaleToFill;
        reflection.transform = CGAffineTransformMakeScale(1.0, -1.0);
        reflection.alpha = 0.28;
        reflection.clipsToBounds = YES;
        [self addSubview:reflection];

        UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
        btn.frame = CGRectMake(x, iconY, iconSize.width, iconSize.height);
        [btn setImage:icon forState:UIControlStateNormal];
        btn.layer.shadowColor = [UIColor blackColor].CGColor;
        btn.layer.shadowOffset = CGSizeMake(0, 3);
        btn.layer.shadowOpacity = 0.55;
        btn.layer.shadowRadius = 3.0;
        btn.accessibilityIdentifier = bundleID;
        [btn addTarget:self action:@selector(dockButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:btn];
        [self.buttons addObject:btn];

        UILabel *lbl = [[UILabel alloc] initWithFrame:CGRectMake(x - 6, iconY + iconSize.height + 3, iconSize.width + 12, 14)];
        lbl.text = name;
        lbl.textColor = [UIColor whiteColor];
        lbl.font = [UIFont boldSystemFontOfSize:11.0];
        lbl.textAlignment = NSTextAlignmentCenter;
        lbl.shadowColor = [UIColor colorWithWhite:0 alpha:0.8];
        lbl.shadowOffset = CGSizeMake(0, 1);
        [self addSubview:lbl];
    }
}

- (void)dockButtonTapped:(UIButton *)sender {
    if (self.onAppTap && sender.accessibilityIdentifier) {
        self.onAppTap(sender.accessibilityIdentifier);
    }
}

@end