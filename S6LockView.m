#import "S6LockView.h"

@interface S6LockView ()
@property (nonatomic, strong) UILabel *timeLabel;
@property (nonatomic, strong) UILabel *dateLabel;
@property (nonatomic, strong) UIView *thumbView;
@property (nonatomic, strong) UILabel *slideLabel;
@property (nonatomic, assign) CGFloat maxSlideX;
@end

@implementation S6LockView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupUI];
        [self updateClock];
    }
    return self;
}

- (void)setupUI {
    self.backgroundColor = [UIColor colorWithWhite:0.05 alpha:0.96];
    CGFloat w = self.bounds.size.width;
    CGFloat h = self.bounds.size.height;

    // Верхняя глянцевая панель часов iOS 6
    UIView *topBar = [[UIView alloc] initWithFrame:CGRectMake(0, 20, w, 110)];
    topBar.backgroundColor = [UIColor colorWithWhite:0.0 alpha:0.55];
    [self addSubview:topBar];

    self.timeLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 12, w, 64)];
    self.timeLabel.textAlignment = NSTextAlignmentCenter;
    self.timeLabel.textColor = [UIColor whiteColor];
    self.timeLabel.font = [UIFont fontWithName:@"HelveticaNeue-UltraLight" size:62.0] ?: [UIFont systemFontOfSize:62.0];
    [topBar addSubview:self.timeLabel];

    self.dateLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 76, w, 24)];
    self.dateLabel.textAlignment = NSTextAlignmentCenter;
    self.dateLabel.textColor = [UIColor colorWithWhite:0.9 alpha:1.0];
    self.dateLabel.font = [UIFont systemFontOfSize:16.0];
    [topBar addSubview:self.dateLabel];

    // Нижний блок Slide to Unlock
    UIView *bottomBar = [[UIView alloc] initWithFrame:CGRectMake(0, h - 96, w, 96)];
    bottomBar.backgroundColor = [UIColor colorWithWhite:0.08 alpha:0.85];
    [self addSubview:bottomBar];

    CGFloat trackW = MIN(w - 40, 300.0);
    CGFloat trackH = 52.0;
    UIView *track = [[UIView alloc] initWithFrame:CGRectMake((w - trackW) / 2.0, 22, trackW, trackH)];
    track.backgroundColor = [UIColor colorWithWhite:0.04 alpha:0.9];
    track.layer.cornerRadius = 11.0;
    track.layer.borderColor = [UIColor colorWithWhite:0.35 alpha:0.8].CGColor;
    track.layer.borderWidth = 1.0;
    [bottomBar addSubview:track];

    self.slideLabel = [[UILabel alloc] initWithFrame:CGRectMake(64, 0, trackW - 72, trackH)];
    self.slideLabel.text = @"slide to unlock";
    self.slideLabel.textAlignment = NSTextAlignmentCenter;
    self.slideLabel.textColor = [UIColor colorWithWhite:0.75 alpha:1.0];
    self.slideLabel.font = [UIFont systemFontOfSize:20.0];
    [track addSubview:self.slideLabel];

    // Переливающийся блик на тексте "slide to unlock"
    CAGradientLayer *shimmer = [CAGradientLayer layer];
    shimmer.frame = self.slideLabel.bounds;
    shimmer.colors = @[
        (id)[UIColor colorWithWhite:1.0 alpha:0.35].CGColor,
        (id)[UIColor colorWithWhite:1.0 alpha:1.0].CGColor,
        (id)[UIColor colorWithWhite:1.0 alpha:0.35].CGColor
    ];
    shimmer.startPoint = CGPointMake(0, 0.5);
    shimmer.endPoint = CGPointMake(1, 0.5);
    shimmer.locations = @[@0.0, @0.5, @1.0];
    CABasicAnimation *anim = [CABasicAnimation animationWithKeyPath:@"locations"];
    anim.fromValue = @[@(-0.6), @(-0.3), @(0.0)];
    anim.toValue   = @[@(1.0), @(1.3), @(1.6)];
    anim.duration = 2.4;
    anim.repeatCount = HUGE_VALF;
    [shimmer addAnimation:anim forKey:@"shimmer"];
    self.slideLabel.layer.mask = shimmer;

    self.maxSlideX = trackW - 68.0;
    self.thumbView = [[UIView alloc] initWithFrame:CGRectMake(4, 4, 60, trackH - 8)];
    self.thumbView.backgroundColor = [UIColor colorWithWhite:0.82 alpha:1.0];
    self.thumbView.layer.cornerRadius = 8.0;
    [track addSubview:self.thumbView];

    UILabel *arrow = [[UILabel alloc] initWithFrame:self.thumbView.bounds];
    arrow.text = @"➔";
    arrow.textAlignment = NSTextAlignmentCenter;
    arrow.font = [UIFont boldSystemFontOfSize:22.0];
    arrow.textColor = [UIColor colorWithWhite:0.3 alpha:1.0];
    [self.thumbView addSubview:arrow];

    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handlePan:)];
    [self.thumbView addGestureRecognizer:pan];
}

- (void)handlePan:(UIPanGestureRecognizer *)pan {
    CGPoint trans = [pan translationInView:self.thumbView.superview];
    if (pan.state == UIGestureRecognizerStateChanged) {
        CGFloat nx = MAX(4.0, MIN(self.maxSlideX, 4.0 + trans.x));
        CGRect f = self.thumbView.frame;
        f.origin.x = nx;
        self.thumbView.frame = f;
        self.slideLabel.alpha = MAX(0.0, 1.0 - (nx / (self.maxSlideX * 0.6)));
    } else if (pan.state == UIGestureRecognizerStateEnded || pan.state == UIGestureRecognizerStateCancelled) {
        if (self.thumbView.frame.origin.x >= self.maxSlideX * 0.8) {
            if (self.onUnlock) self.onUnlock();
        } else {
            [self resetSlider];
        }
    }
}

- (void)resetSlider {
    [UIView animateWithDuration:0.25 animations:^{
        CGRect f = self.thumbView.frame;
        f.origin.x = 4.0;
        self.thumbView.frame = f;
        self.slideLabel.alpha = 1.0;
    }];
}

- (void)updateClock {
    NSDate *now = [NSDate date];
    NSDateFormatter *tf = [[NSDateFormatter alloc] init];
    tf.dateFormat = @"HH:mm";
    self.timeLabel.text = [tf stringFromDate:now];

    NSDateFormatter *df = [[NSDateFormatter alloc] init];
    df.dateFormat = @"EEEE, d MMMM";
    self.dateLabel.text = [df stringFromDate:now];
}

@end