#import <UIKit/UIKit.h>
#import <AVFoundation/AVFoundation.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>
#import <QuartzCore/QuartzCore.h>
#import <sys/utsname.h>

@interface NeonRGBProgressView : UIView
@property (nonatomic, assign) CGFloat progress;
@property (nonatomic, strong) CAGradientLayer *rgbGradientLayer;
@property (nonatomic, strong) CALayer *fillMaskLayer;
@property (nonatomic, strong) CALayer *glowLayer;
@property (nonatomic, assign) BOOL isAnimating;
- (void)startRGBAnimation;
- (void)stopRGBAnimation;
- (void)setProgress:(CGFloat)progress animated:(BOOL)animated;
@end

@implementation NeonRGBProgressView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = [UIColor colorWithWhite:0.08 alpha:0.65];
        self.layer.cornerRadius = 7.0;
        self.layer.borderWidth = 1.0;
        self.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.25].CGColor;
        self.clipsToBounds = NO;

        self.glowLayer = [CALayer layer];
        self.glowLayer.cornerRadius = 7.0;
        self.glowLayer.shadowColor = [UIColor cyanColor].CGColor;
        self.glowLayer.shadowOffset = CGSizeZero;
        self.glowLayer.shadowRadius = 8.0;
        self.glowLayer.shadowOpacity = 0.85;
        self.glowLayer.backgroundColor = [UIColor colorWithRed:0.0 green:0.85 blue:1.0 alpha:0.35].CGColor;
        [self.layer addSublayer:self.glowLayer];

        self.rgbGradientLayer = [CAGradientLayer layer];
        self.rgbGradientLayer.cornerRadius = 7.0;
        self.rgbGradientLayer.masksToBounds = YES;
        self.rgbGradientLayer.colors = @[
            (id)[UIColor colorWithRed:0.00 green:0.95 blue:1.00 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0.20 green:0.50 blue:1.00 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0.75 green:0.20 blue:1.00 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:1.00 green:0.15 blue:0.55 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:1.00 green:0.45 blue:0.10 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0.10 green:1.00 blue:0.55 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0.00 green:0.95 blue:1.00 alpha:1.0].CGColor
        ];
        self.rgbGradientLayer.startPoint = CGPointMake(0.0, 0.5);
        self.rgbGradientLayer.endPoint = CGPointMake(1.0, 0.5);
        [self.layer addSublayer:self.rgbGradientLayer];

        self.fillMaskLayer = [CALayer layer];
        self.fillMaskLayer.backgroundColor = [UIColor whiteColor].CGColor;
        self.fillMaskLayer.cornerRadius = 7.0;
        self.rgbGradientLayer.mask = self.fillMaskLayer;

        _progress = 0.0;
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    self.rgbGradientLayer.frame = self.bounds;
    [self updateProgressFramesAnimated:NO];
}

- (void)setProgress:(CGFloat)progress {
    [self setProgress:progress animated:YES];
}

- (void)setProgress:(CGFloat)progress animated:(BOOL)animated {
    _progress = MAX(0.0, MIN(1.0, progress));
    [self updateProgressFramesAnimated:animated];
}

- (void)updateProgressFramesAnimated:(BOOL)animated {
    CGFloat fillWidth = self.bounds.size.width * _progress;
    CGRect targetRect = CGRectMake(0, 0, fillWidth, self.bounds.size.height);

    if (!animated) {
        [CATransaction begin];
        [CATransaction setDisableActions:YES];
        self.fillMaskLayer.frame = targetRect;
        self.glowLayer.frame = targetRect;
        [CATransaction commit];
    } else {
        [CATransaction begin];
        [CATransaction setAnimationDuration:0.25];
        [CATransaction setAnimationTimingFunction:[CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseOut]];
        self.fillMaskLayer.frame = targetRect;
        self.glowLayer.frame = targetRect;
        [CATransaction commit];
    }
}

- (void)startRGBAnimation {
    if (self.isAnimating) return;
    self.isAnimating = YES;

    NSArray *c1 = @[
        (id)[UIColor colorWithRed:0.00 green:0.95 blue:1.00 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.20 green:0.50 blue:1.00 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.75 green:0.20 blue:1.00 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:1.00 green:0.15 blue:0.55 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:1.00 green:0.45 blue:0.10 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.10 green:1.00 blue:0.55 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.00 green:0.95 blue:1.00 alpha:1.0].CGColor
    ];
    NSArray *c2 = @[
        (id)[UIColor colorWithRed:0.75 green:0.20 blue:1.00 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:1.00 green:0.15 blue:0.55 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:1.00 green:0.45 blue:0.10 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.10 green:1.00 blue:0.55 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.00 green:0.95 blue:1.00 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.20 green:0.50 blue:1.00 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.75 green:0.20 blue:1.00 alpha:1.0].CGColor
    ];
    NSArray *c3 = @[
        (id)[UIColor colorWithRed:1.00 green:0.45 blue:0.10 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.10 green:1.00 blue:0.55 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.00 green:0.95 blue:1.00 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.20 green:0.50 blue:1.00 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.75 green:0.20 blue:1.00 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:1.00 green:0.15 blue:0.55 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:1.00 green:0.45 blue:0.10 alpha:1.0].CGColor
    ];

    CAKeyframeAnimation *colorAnim = [CAKeyframeAnimation animationWithKeyPath:@"colors"];
    colorAnim.values = @[c1, c2, c3, c1];
    colorAnim.duration = 2.0;
    colorAnim.repeatCount = HUGE_VALF;
    colorAnim.removedOnCompletion = NO;
    [self.rgbGradientLayer addAnimation:colorAnim forKey:@"neonRGBFlow"];

    CAKeyframeAnimation *glowAnim = [CAKeyframeAnimation animationWithKeyPath:@"shadowColor"];
    glowAnim.values = @[
        (id)[UIColor cyanColor].CGColor,
        (id)[UIColor magentaColor].CGColor,
        (id)[UIColor systemOrangeColor].CGColor,
        (id)[UIColor greenColor].CGColor,
        (id)[UIColor cyanColor].CGColor
    ];
    glowAnim.duration = 2.0;
    glowAnim.repeatCount = HUGE_VALF;
    glowAnim.removedOnCompletion = NO;
    [self.glowLayer addAnimation:glowAnim forKey:@"neonGlowPulse"];
}

- (void)stopRGBAnimation {
    self.isAnimating = NO;
    [self.rgbGradientLayer removeAllAnimations];
    [self.glowLayer removeAllAnimations];
}

@end

@interface ViewController : UIViewController <UIDocumentPickerDelegate>
@property (nonatomic, strong) NSURL *inputFolderURL;
@property (nonatomic, strong) NSURL *outputFolderURL;
@property (nonatomic, assign) BOOL pickingInput;
@property (nonatomic, strong) UILabel *inputPathLabel;
@property (nonatomic, strong) UILabel *outputPathLabel;
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) UIButton *convertButton;
@property (nonatomic, strong) NeonRGBProgressView *neonProgressView;
@property (nonatomic, strong) UITextView *logView;

@property (nonatomic, strong) AVPlayer *bgPlayer;
@property (nonatomic, strong) AVPlayerLayer *bgPlayerLayer;
@property (nonatomic, strong) UIView *bgOverlayView;
@property (nonatomic, strong) UIBarButtonItem *muteButtonItem;
@property (nonatomic, assign) BOOL isVideoMuted;
@end

@implementation ViewController

- (UIStatusBarStyle)preferredStatusBarStyle {
    return UIStatusBarStyleLightContent;
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (BOOL)isA11TetheredEnvironment {
    // Detect iPhone X (iPhone10,3 / iPhone10,6) or iPhone 8/8 Plus (iPhone10,1..5) on iOS 14
    // where SurrealRa1n/tethered SEP-less boot lacks hardware AppleAVE video decoding
    struct utsname systemInfo;
    uname(&systemInfo);
    NSString *machine = [NSString stringWithCString:systemInfo.machine encoding:NSUTF8StringEncoding];
    BOOL isA11 = [machine hasPrefix:@"iPhone10,"];
    NSOperatingSystemVersion v15 = {15, 0, 0};
    BOOL isBelowiOS15 = ![[NSProcessInfo processInfo] isOperatingSystemAtLeastVersion:v15];
    return (isA11 && isBelowiOS15);
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
    self.view.backgroundColor = [UIColor colorWithRed:0.06 green:0.07 blue:0.09 alpha:1.0];
    self.isVideoMuted = YES;

    UINavigationBarAppearance *appearance = [[UINavigationBarAppearance alloc] init];
    [appearance configureWithTransparentBackground];
    appearance.largeTitleTextAttributes = @{NSForegroundColorAttributeName: [UIColor whiteColor]};
    appearance.titleTextAttributes = @{NSForegroundColorAttributeName: [UIColor whiteColor]};
    self.navigationController.navigationBar.standardAppearance = appearance;
    self.navigationController.navigationBar.scrollEdgeAppearance = appearance;
    self.navigationController.navigationBar.prefersLargeTitles = YES;
    self.title = @"MP3 to GarageBand";

    self.muteButtonItem = [[UIBarButtonItem alloc] initWithImage:[UIImage systemImageNamed:@"speaker.slash.fill"]
                                                           style:UIBarButtonItemStylePlain
                                                          target:self
                                                          action:@selector(toggleBackgroundSound)];
    self.muteButtonItem.tintColor = [UIColor colorWithRed:0.00 green:0.90 blue:1.00 alpha:1.0];
    self.navigationItem.rightBarButtonItem = self.muteButtonItem;

    UIStackView *mainStack = [[UIStackView alloc] init];
    mainStack.axis = UILayoutConstraintAxisVertical;
    mainStack.spacing = 16;
    mainStack.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:mainStack];

    [NSLayoutConstraint activateConstraints:@[
        [mainStack.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor constant:8],
        [mainStack.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:16],
        [mainStack.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-16],
        [mainStack.bottomAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.bottomAnchor constant:-16]
    ]];

    self.inputPathLabel = [[UILabel alloc] init];
    UIView *inputCard = [self buildFolderCardWithTitle:@"Input Folder (.mp3)"
                                            pathLabel:self.inputPathLabel
                                               action:@selector(chooseInputFolder)];
    [mainStack addArrangedSubview:inputCard];

    self.outputPathLabel = [[UILabel alloc] init];
    UIView *outputCard = [self buildFolderCardWithTitle:@"Output Folder (.m4a)"
                                             pathLabel:self.outputPathLabel
                                                action:@selector(chooseOutputFolder)];
    [mainStack addArrangedSubview:outputCard];

    self.convertButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.convertButton setTitle:@"Convert All MP3s for GarageBand" forState:UIControlStateNormal];
    self.convertButton.backgroundColor = [UIColor colorWithWhite:0.08 alpha:0.55];
    [self.convertButton setTitleColor:[UIColor colorWithWhite:1.0 alpha:0.65] forState:UIControlStateNormal];
    self.convertButton.titleLabel.font = [UIFont boldSystemFontOfSize:17];
    self.convertButton.layer.cornerRadius = 14;
    self.convertButton.layer.borderWidth = 1.0;
    self.convertButton.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.25].CGColor;
    self.convertButton.enabled = NO;
    [self.convertButton.heightAnchor constraintEqualToConstant:54].active = YES;
    [self.convertButton addTarget:self action:@selector(startConversion) forControlEvents:UIControlEventTouchUpInside];
    [mainStack addArrangedSubview:self.convertButton];

    UIView *progressContainer = [[UIView alloc] init];
    progressContainer.translatesAutoresizingMaskIntoConstraints = NO;

    self.neonProgressView = [[NeonRGBProgressView alloc] initWithFrame:CGRectZero];
    self.neonProgressView.translatesAutoresizingMaskIntoConstraints = NO;
    [progressContainer addSubview:self.neonProgressView];

    self.statusLabel = [[UILabel alloc] init];
    self.statusLabel.text = @"Select Input and Output folders to begin";
    self.statusLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
    self.statusLabel.textColor = [UIColor whiteColor];
    self.statusLabel.layer.shadowColor = [UIColor blackColor].CGColor;
    self.statusLabel.layer.shadowOffset = CGSizeMake(0, 1);
    self.statusLabel.layer.shadowRadius = 3.0;
    self.statusLabel.layer.shadowOpacity = 0.85;
    self.statusLabel.textAlignment = NSTextAlignmentCenter;
    self.statusLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [progressContainer addSubview:self.statusLabel];

    [NSLayoutConstraint activateConstraints:@[
        [self.neonProgressView.topAnchor constraintEqualToAnchor:progressContainer.topAnchor constant:4],
        [self.neonProgressView.leadingAnchor constraintEqualToAnchor:progressContainer.leadingAnchor],
        [self.neonProgressView.trailingAnchor constraintEqualToAnchor:progressContainer.trailingAnchor],
        [self.neonProgressView.heightAnchor constraintEqualToConstant:14],

        [self.statusLabel.topAnchor constraintEqualToAnchor:self.neonProgressView.bottomAnchor constant:10],
        [self.statusLabel.leadingAnchor constraintEqualToAnchor:progressContainer.leadingAnchor],
        [self.statusLabel.trailingAnchor constraintEqualToAnchor:progressContainer.trailingAnchor],
        [self.statusLabel.bottomAnchor constraintEqualToAnchor:progressContainer.bottomAnchor constant:-2]
    ]];
    [mainStack addArrangedSubview:progressContainer];

    self.logView = [[UITextView alloc] init];
    self.logView.editable = NO;
    self.logView.font = [UIFont monospacedSystemFontOfSize:12.5 weight:UIFontWeightRegular];
    self.logView.textColor = [UIColor colorWithWhite:0.95 alpha:1.0];
    self.logView.backgroundColor = [UIColor colorWithWhite:0.04 alpha:0.42];
    self.logView.layer.cornerRadius = 14;
    self.logView.layer.borderWidth = 1.0;
    self.logView.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.22].CGColor;
    self.logView.textContainerInset = UIEdgeInsetsMake(12, 12, 12, 12);
    self.logView.text = @"[READY] Waiting for folders...\n";
    [mainStack addArrangedSubview:self.logView];

    dispatch_async(dispatch_get_main_queue(), ^{
        [self setupBackgroundVideoSafe];
    });
}

- (void)toggleBackgroundSound {
    if (!self.bgPlayer) return;

    self.isVideoMuted = !self.isVideoMuted;
    self.bgPlayer.muted = self.isVideoMuted;

    AVAudioSession *audioSession = [AVAudioSession sharedInstance];
    if (self.isVideoMuted) {
        [audioSession setCategory:AVAudioSessionCategoryAmbient withOptions:AVAudioSessionCategoryOptionMixWithOthers error:nil];
        [self.muteButtonItem setImage:[UIImage systemImageNamed:@"speaker.slash.fill"]];
        self.muteButtonItem.tintColor = [UIColor colorWithRed:0.00 green:0.90 blue:1.00 alpha:1.0];
    } else {
        [audioSession setCategory:AVAudioSessionCategoryPlayback withOptions:AVAudioSessionCategoryOptionMixWithOthers error:nil];
        [audioSession setActive:YES error:nil];
        self.bgPlayer.volume = 1.0;
        [self.bgPlayer play];
        [self.muteButtonItem setImage:[UIImage systemImageNamed:@"speaker.wave.2.fill"]];
        self.muteButtonItem.tintColor = [UIColor colorWithRed:0.15 green:0.95 blue:0.45 alpha:1.0];
    }
}

- (void)setupBackgroundVideoSafe {
    // Skip hardware AVPlayer on A11 + iOS 14 (SurrealRa1n tethered) where AppleAVE / SEP video decode crashes the app
    if ([self isA11TetheredEnvironment]) {
        self.muteButtonItem.enabled = NO;
        self.muteButtonItem.tintColor = [UIColor colorWithWhite:1.0 alpha:0.25];
        [self appendLog:@"[INFO] Safe Mode active for iPhone X iOS 14 tethered (video BG skipped)."];
        return;
    }

    @try {
        NSURL *videoURL = [[NSBundle mainBundle] URLForResource:@"bg" withExtension:@"mp4"];
        if (!videoURL || ![[NSFileManager defaultManager] isReadableFileAtPath:videoURL.path]) {
            self.muteButtonItem.enabled = NO;
            self.muteButtonItem.tintColor = [UIColor colorWithWhite:1.0 alpha:0.3];
            return;
        }

        AVAudioSession *audioSession = [AVAudioSession sharedInstance];
        [audioSession setCategory:AVAudioSessionCategoryAmbient withOptions:AVAudioSessionCategoryOptionMixWithOthers error:nil];

        AVPlayerItem *item = [AVPlayerItem playerItemWithURL:videoURL];
        if (!item) return;

        self.bgPlayer = [AVPlayer playerWithPlayerItem:item];
        self.bgPlayer.muted = self.isVideoMuted;
        self.bgPlayer.actionAtItemEnd = AVPlayerActionAtItemEndNone;

        self.bgPlayerLayer = [AVPlayerLayer playerLayerWithPlayer:self.bgPlayer];
        self.bgPlayerLayer.frame = self.view.bounds;
        self.bgPlayerLayer.videoGravity = AVLayerVideoGravityResizeAspectFill;
        [self.view.layer insertSublayer:self.bgPlayerLayer atIndex:0];

        self.bgOverlayView = [[UIView alloc] initWithFrame:self.view.bounds];
        self.bgOverlayView.backgroundColor = [UIColor colorWithWhite:0.0 alpha:0.18];
        self.bgOverlayView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        self.bgOverlayView.userInteractionEnabled = NO;
        [self.view insertSubview:self.bgOverlayView atIndex:1];

        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(playerItemDidReachEnd:)
                                                     name:AVPlayerItemDidPlayToEndTimeNotification
                                                   object:item];

        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(resumeBackgroundVideo)
                                                     name:UIApplicationWillEnterForegroundNotification
                                                   object:nil];

        [self.bgPlayer play];
    } @catch (NSException *exception) {
        self.bgPlayer = nil;
        self.bgPlayerLayer = nil;
        self.muteButtonItem.enabled = NO;
    }
}

- (void)playerItemDidReachEnd:(NSNotification *)notification {
    AVPlayerItem *item = notification.object;
    if (item && self.bgPlayer) {
        [item seekToTime:kCMTimeZero completionHandler:^(BOOL finished) {
            [self.bgPlayer play];
        }];
    }
}

- (void)resumeBackgroundVideo {
    if (self.bgPlayer) {
        [self.bgPlayer play];
    }
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    if (self.bgPlayerLayer) {
        self.bgPlayerLayer.frame = self.view.bounds;
    }
    if (self.bgOverlayView) {
        self.bgOverlayView.frame = self.view.bounds;
    }
}

- (UIView *)buildFolderCardWithTitle:(NSString *)title pathLabel:(UILabel *)pathLabel action:(SEL)action {
    UIView *card = [[UIView alloc] init];
    card.backgroundColor = [UIColor colorWithWhite:0.05 alpha:0.42];
    card.layer.cornerRadius = 14;
    card.layer.borderWidth = 1.0;
    card.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.22].CGColor;

    UIImage *folderImg = [UIImage systemImageNamed:@"folder"];
    UIImageView *iconView = [[UIImageView alloc] initWithImage:folderImg];
    iconView.tintColor = [UIColor whiteColor];
    iconView.contentMode = UIViewContentModeScaleAspectFit;
    iconView.translatesAutoresizingMaskIntoConstraints = NO;
    [card addSubview:iconView];

    UILabel *titleLabel = [[UILabel alloc] init];
    titleLabel.text = title;
    titleLabel.font = [UIFont systemFontOfSize:16 weight:UIFontWeightSemibold];
    titleLabel.textColor = [UIColor whiteColor];
    titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [card addSubview:titleLabel];

    pathLabel.text = @"No folder selected";
    pathLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightRegular];
    pathLabel.textColor = [UIColor colorWithWhite:0.85 alpha:1.0];
    pathLabel.lineBreakMode = NSLineBreakByTruncatingMiddle;
    pathLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [card addSubview:pathLabel];

    UIButton *chooseBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    [chooseBtn setTitle:@"Choose" forState:UIControlStateNormal];
    chooseBtn.titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
    chooseBtn.backgroundColor = [UIColor colorWithRed:0.06 green:0.46 blue:0.88 alpha:0.92];
    [chooseBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    chooseBtn.layer.cornerRadius = 9;
    chooseBtn.translatesAutoresizingMaskIntoConstraints = NO;
    [chooseBtn addTarget:self action:action forControlEvents:UIControlEventTouchUpInside];
    [card addSubview:chooseBtn];

    [NSLayoutConstraint activateConstraints:@[
        [iconView.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:14],
        [iconView.centerYAnchor constraintEqualToAnchor:card.centerYAnchor],
        [iconView.widthAnchor constraintEqualToConstant:26],
        [iconView.heightAnchor constraintEqualToConstant:26],

        [chooseBtn.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-14],
        [chooseBtn.centerYAnchor constraintEqualToAnchor:card.centerYAnchor],
        [chooseBtn.widthAnchor constraintEqualToConstant:84],
        [chooseBtn.heightAnchor constraintEqualToConstant:36],

        [titleLabel.topAnchor constraintEqualToAnchor:card.topAnchor constant:14],
        [titleLabel.leadingAnchor constraintEqualToAnchor:iconView.trailingAnchor constant:12],
        [titleLabel.trailingAnchor constraintEqualToAnchor:chooseBtn.leadingAnchor constant:-10],

        [pathLabel.topAnchor constraintEqualToAnchor:titleLabel.bottomAnchor constant:3],
        [pathLabel.leadingAnchor constraintEqualToAnchor:titleLabel.leadingAnchor],
        [pathLabel.trailingAnchor constraintEqualToAnchor:titleLabel.trailingAnchor],
        [pathLabel.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-14]
    ]];

    return card;
}

- (void)chooseInputFolder {
    self.pickingInput = YES;
    UIDocumentPickerViewController *picker = [[UIDocumentPickerViewController alloc] initForOpeningContentTypes:@[UTTypeFolder] asCopy:NO];
    picker.delegate = self;
    [self presentViewController:picker animated:YES completion:nil];
}

- (void)chooseOutputFolder {
    self.pickingInput = NO;
    UIDocumentPickerViewController *picker = [[UIDocumentPickerViewController alloc] initForOpeningContentTypes:@[UTTypeFolder] asCopy:NO];
    picker.delegate = self;
    [self presentViewController:picker animated:YES completion:nil];
}

- (void)documentPicker:(UIDocumentPickerViewController *)controller didPickDocumentsAtURLs:(NSArray<NSURL *> *)urls {
    NSURL *url = urls.firstObject;
    if (!url) return;

    if (self.pickingInput) {
        self.inputFolderURL = url;
        self.inputPathLabel.text = url.path;
        self.inputPathLabel.textColor = [UIColor whiteColor];
    } else {
        self.outputFolderURL = url;
        self.outputPathLabel.text = url.path;
        self.outputPathLabel.textColor = [UIColor whiteColor];
    }

    if (self.inputFolderURL && self.outputFolderURL) {
        self.convertButton.enabled = YES;
        self.convertButton.backgroundColor = [UIColor colorWithRed:0.13 green:0.72 blue:0.35 alpha:0.94];
        [self.convertButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        self.convertButton.layer.shadowColor = [UIColor colorWithRed:0.13 green:0.85 blue:0.40 alpha:1.0].CGColor;
        self.convertButton.layer.shadowOffset = CGSizeZero;
        self.convertButton.layer.shadowRadius = 10.0;
        self.convertButton.layer.shadowOpacity = 0.60;
        self.statusLabel.text = @"Ready to convert";
    }
}

- (void)appendLog:(NSString *)line {
    dispatch_async(dispatch_get_main_queue(), ^{
        self.logView.text = [self.logView.text stringByAppendingFormat:@"%@\n", line];
        if (self.logView.text.length > 0) {
            NSRange bottom = NSMakeRange(self.logView.text.length - 1, 1);
            [self.logView scrollRangeToVisible:bottom];
        }
    });
}

- (void)startConversion {
    if (!self.inputFolderURL || !self.outputFolderURL) return;

    self.convertButton.enabled = NO;
    self.convertButton.alpha = 0.7;
    self.logView.text = @"";
    self.statusLabel.text = @"Scanning input folder...";
    [self.neonProgressView setProgress:0.0 animated:NO];
    [self.neonProgressView startRGBAnimation];

    NSURL *inURL = self.inputFolderURL;
    NSURL *outURL = self.outputFolderURL;

    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        BOOL inAccess = [inURL startAccessingSecurityScopedResource];
        BOOL outAccess = [outURL startAccessingSecurityScopedResource];

        NSFileManager *fm = [NSFileManager defaultManager];
        NSError *dirError = nil;
        NSArray<NSURL *> *items = [fm contentsOfDirectoryAtURL:inURL
                                    includingPropertiesForKeys:nil
                                                       options:NSDirectoryEnumerationSkipsHiddenFiles
                                                         error:&dirError];

        if (!items) {
            [self appendLog:[NSString stringWithFormat:@"[ERR] Failed to read folder: %@", dirError.localizedDescription]];
            if (inAccess) [inURL stopAccessingSecurityScopedResource];
            if (outAccess) [outURL stopAccessingSecurityScopedResource];
            dispatch_async(dispatch_get_main_queue(), ^{
                [self.neonProgressView stopRGBAnimation];
                self.statusLabel.text = @"Error reading input folder";
                self.convertButton.enabled = YES;
                self.convertButton.alpha = 1.0;
            });
            return;
        }

        NSMutableArray<NSURL *> *mp3s = [NSMutableArray array];
        for (NSURL *item in items) {
            if ([item.pathExtension.lowercaseString isEqualToString:@"mp3"]) {
                [mp3s addObject:item];
            }
        }
        [mp3s sortUsingComparator:^NSComparisonResult(NSURL *a, NSURL *b) {
            return [a.lastPathComponent localizedStandardCompare:b.lastPathComponent];
        }];

        if (mp3s.count == 0) {
            [self appendLog:@"[WARN] No .mp3 files found in selected folder."];
            if (inAccess) [inURL stopAccessingSecurityScopedResource];
            if (outAccess) [outURL stopAccessingSecurityScopedResource];
            dispatch_async(dispatch_get_main_queue(), ^{
                [self.neonProgressView stopRGBAnimation];
                self.statusLabel.text = @"No .mp3 files found";
                self.convertButton.enabled = YES;
                self.convertButton.alpha = 1.0;
            });
            return;
        }

        [self appendLog:[NSString stringWithFormat:@"[INFO] Found %lu .mp3 file(s).", (unsigned long)mp3s.count]];
        __block NSUInteger successCount = 0;
        NSUInteger total = mp3s.count;

        for (NSUInteger i = 0; i < total; i++) {
            NSURL *src = mp3s[i];
            NSUInteger fileNumber = i + 1;
            NSString *outputFileName = [NSString stringWithFormat:@"%lu.m4a", (unsigned long)fileNumber];
            NSURL *dst = [outURL URLByAppendingPathComponent:outputFileName];

            CGFloat currentProgress = (CGFloat)i / (CGFloat)total;
            NSInteger percent = (NSInteger)round(currentProgress * 100.0);

            dispatch_async(dispatch_get_main_queue(), ^{
                [self.neonProgressView setProgress:currentProgress animated:YES];
                self.statusLabel.text = [NSString stringWithFormat:@"Converting %lu/%lu -> %@ (%ld%%)",
                                         (unsigned long)fileNumber,
                                         (unsigned long)total,
                                         outputFileName,
                                         (long)percent];
            });

            [self appendLog:[NSString stringWithFormat:@"[RUN] Converting: %@ -> %@...", src.lastPathComponent, outputFileName]];

            if ([fm fileExistsAtPath:dst.path]) {
                [fm removeItemAtURL:dst error:nil];
            }

            AVURLAsset *asset = [AVURLAsset URLAssetWithURL:src options:nil];
            AVAssetExportSession *session = [AVAssetExportSession exportSessionWithAsset:asset presetName:AVAssetExportPresetAppleM4A];

            if (!session) {
                [self appendLog:[NSString stringWithFormat:@"[ERR] Unsupported audio: %@", src.lastPathComponent]];
                continue;
            }

            session.outputURL = dst;
            session.outputFileType = AVFileTypeAppleM4A;

            dispatch_semaphore_t sema = dispatch_semaphore_create(0);
            [session exportAsynchronouslyWithCompletionHandler:^{
                if (session.status == AVAssetExportSessionStatusCompleted) {
                    successCount++;
                    [self appendLog:[NSString stringWithFormat:@"[OK] %@ -> %@", src.lastPathComponent, outputFileName]];
                } else {
                    [self appendLog:[NSString stringWithFormat:@"[FAIL] %@: %@", src.lastPathComponent, session.error.localizedDescription]];
                }
                dispatch_semaphore_signal(sema);
            }];
            dispatch_semaphore_wait(sema, DISPATCH_TIME_FOREVER);
        }

        if (inAccess) [inURL stopAccessingSecurityScopedResource];
        if (outAccess) [outURL stopAccessingSecurityScopedResource];

        dispatch_async(dispatch_get_main_queue(), ^{
            [self.neonProgressView setProgress:1.0 animated:YES];
            [self.neonProgressView stopRGBAnimation];
            self.statusLabel.text = [NSString stringWithFormat:@"Done! Converted %lu/%lu files (1.m4a to %lu.m4a)",
                                     (unsigned long)successCount,
                                     (unsigned long)total,
                                     (unsigned long)total];
            self.convertButton.enabled = YES;
            self.convertButton.alpha = 1.0;
        });
    });
}

@end
