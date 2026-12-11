#import <UIKit/UIKit.h>
#import <WebKit/WebKit.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>
#import <AVFoundation/AVFoundation.h>

typedef NS_ENUM(NSInteger, FolderPickerTarget) {
    FolderPickerTargetInput = 1,
    FolderPickerTargetOutput = 2
};

@interface ViewController : UIViewController <UIDocumentPickerDelegate>
@property (nonatomic, strong) WKWebView *bgWebView;

@property (nonatomic, strong) UILabel *headerTitleLabel;
@property (nonatomic, strong) UILabel *inputPathLabel;
@property (nonatomic, strong) UILabel *outputPathLabel;
@property (nonatomic, strong) UIButton *chooseInputButton;
@property (nonatomic, strong) UIButton *chooseOutputButton;
@property (nonatomic, strong) UIButton *convertAllButton;

@property (nonatomic, strong) UIView *progressTrackView;
@property (nonatomic, strong) UIView *progressFillContainer;
@property (nonatomic, strong) CAGradientLayer *rgbProgressGradient;
@property (nonatomic, strong) CAGradientLayer *shimmerGradient;
@property (nonatomic, strong) NSLayoutConstraint *progressWidthConstraint;
@property (nonatomic, strong) UILabel *progressStatusLabel;

@property (nonatomic, strong) UITextView *logTextView;

@property (nonatomic, assign) FolderPickerTarget activePickerTarget;
@property (nonatomic, strong) NSURL *inputFolderURL;
@property (nonatomic, strong) NSURL *outputFolderURL;
@property (nonatomic, assign) BOOL isConverting;
@end

@implementation ViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:0.015 green:0.02 blue:0.04 alpha:1.0];

    [self setupFluidBackground];
    [self setupUI];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    self.rgbProgressGradient.frame = self.progressTrackView.bounds;
    self.shimmerGradient.frame = CGRectMake(-120, 0, 120, self.progressTrackView.bounds.size.height);
}

#pragma mark - Fluid v2 Neon RGB Background

- (void)setupFluidBackground {
    WKWebViewConfiguration *config = [[WKWebViewConfiguration alloc] init];
    config.suppressesIncrementalRendering = YES;

    self.bgWebView = [[WKWebView alloc] initWithFrame:self.view.bounds configuration:config];
    self.bgWebView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.bgWebView.opaque = NO;
    self.bgWebView.backgroundColor = [UIColor colorWithRed:0.015 green:0.02 blue:0.04 alpha:1.0];
    self.bgWebView.scrollView.scrollEnabled = NO;
    self.bgWebView.userInteractionEnabled = NO;

    [self.view insertSubview:self.bgWebView atIndex:0];

    NSURL *htmlURL = [[NSBundle mainBundle] URLForResource:@"fluid" withExtension:@"html"];
    if (htmlURL) {
        [self.bgWebView loadFileURL:htmlURL allowingReadAccessToURL:htmlURL.URLByDeletingLastPathComponent];
    }
}

#pragma mark - UI Setup (Matching Preview + Borderless Log Text)

- (void)setupUI {
    UILayoutGuide *safe = self.view.safeAreaLayoutGuide;

    // Header Title
    self.headerTitleLabel = [[UILabel alloc] init];
    self.headerTitleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.headerTitleLabel.text = @"MP3 to GarageBand";
    self.headerTitleLabel.font = [UIFont systemFontOfSize:28 weight:UIFontWeightBold];
    self.headerTitleLabel.textColor = [UIColor whiteColor];
    [self.view addSubview:self.headerTitleLabel];

    // Input Folder Card
    UIView *inputCard = [self createFolderCardWithTitle:@"Input Folder (.mp3)"
                                            defaultPath:@"Tap Choose to select folder"
                                              pathLabel:&_inputPathLabel
                                                 button:&_chooseInputButton
                                                 action:@selector(chooseInputTapped)];
    [self.view addSubview:inputCard];

    // Output Folder Card
    UIView *outputCard = [self createFolderCardWithTitle:@"Output Folder (.m4a)"
                                             defaultPath:@"Tap Choose to select folder"
                                               pathLabel:&_outputPathLabel
                                                  button:&_chooseOutputButton
                                                  action:@selector(chooseOutputTapped)];
    [self.view addSubview:outputCard];

    // Green Convert All Button
    self.convertAllButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.convertAllButton.translatesAutoresizingMaskIntoConstraints = NO;
    [self.convertAllButton setTitle:@"Convert All MP3s for GarageBand" forState:UIControlStateNormal];
    [self.convertAllButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.convertAllButton.titleLabel.font = [UIFont systemFontOfSize:17 weight:UIFontWeightSemibold];
    self.convertAllButton.backgroundColor = [UIColor colorWithRed:0.16 green:0.78 blue:0.35 alpha:0.95];
    self.convertAllButton.layer.cornerRadius = 14.0;
    self.convertAllButton.layer.shadowColor = [UIColor colorWithRed:0.16 green:0.78 blue:0.35 alpha:0.6].CGColor;
    self.convertAllButton.layer.shadowRadius = 10.0;
    self.convertAllButton.layer.shadowOpacity = 0.5;
    self.convertAllButton.layer.shadowOffset = CGSizeZero;
    [self.convertAllButton addTarget:self action:@selector(convertAllTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.convertAllButton];

    // RGB Progress Bar Track
    self.progressTrackView = [[UIView alloc] init];
    self.progressTrackView.translatesAutoresizingMaskIntoConstraints = NO;
    self.progressTrackView.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.14];
    self.progressTrackView.layer.cornerRadius = 7.0;
    self.progressTrackView.clipsToBounds = YES;
    [self.view addSubview:self.progressTrackView];

    // Masked Progress Fill Container
    self.progressFillContainer = [[UIView alloc] init];
    self.progressFillContainer.translatesAutoresizingMaskIntoConstraints = NO;
    self.progressFillContainer.clipsToBounds = YES;
    [self.progressTrackView addSubview:self.progressFillContainer];

    // Neon RGB Gradient Layer
    self.rgbProgressGradient = [CAGradientLayer layer];
    self.rgbProgressGradient.colors = @[
        (id)[UIColor colorWithRed:0.00 green:0.90 blue:1.00 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.45 green:0.35 blue:1.00 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:1.00 green:0.18 blue:0.65 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.20 green:0.95 blue:0.45 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:1.00 green:0.62 blue:0.10 alpha:1.0].CGColor
    ];
    self.rgbProgressGradient.startPoint = CGPointMake(0.0, 0.5);
    self.rgbProgressGradient.endPoint = CGPointMake(1.0, 0.5);
    [self.progressFillContainer.layer addSublayer:self.rgbProgressGradient];

    // Windows File-Transfer Left-to-Right White Shimmer Layer
    self.shimmerGradient = [CAGradientLayer layer];
    self.shimmerGradient.colors = @[
        (id)[UIColor colorWithWhite:1.0 alpha:0.0].CGColor,
        (id)[UIColor colorWithWhite:1.0 alpha:0.85].CGColor,
        (id)[UIColor colorWithWhite:1.0 alpha:0.0].CGColor
    ];
    self.shimmerGradient.locations = @[@0.0, @0.5, @1.0];
    self.shimmerGradient.startPoint = CGPointMake(0.0, 0.5);
    self.shimmerGradient.endPoint = CGPointMake(1.0, 0.5);
    self.shimmerGradient.hidden = YES;
    [self.progressFillContainer.layer addSublayer:self.shimmerGradient];

    // Progress Status Subtitle
    self.progressStatusLabel = [[UILabel alloc] init];
    self.progressStatusLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.progressStatusLabel.text = @"Ready";
    self.progressStatusLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
    self.progressStatusLabel.textColor = [UIColor colorWithWhite:0.88 alpha:1.0];
    self.progressStatusLabel.textAlignment = NSTextAlignmentCenter;
    [self.view addSubview:self.progressStatusLabel];

    // Borderless / Background-Free Live Log Text View (Shows Only Text)
    self.logTextView = [[UITextView alloc] init];
    self.logTextView.translatesAutoresizingMaskIntoConstraints = NO;
    self.logTextView.backgroundColor = [UIColor clearColor];
    self.logTextView.opaque = NO;
    self.logTextView.editable = NO;
    self.logTextView.selectable = NO;
    self.logTextView.font = [UIFont monospacedSystemFontOfSize:12.5 weight:UIFontWeightMedium];
    self.logTextView.textColor = [UIColor colorWithWhite:0.95 alpha:1.0];
    self.logTextView.textContainerInset = UIEdgeInsetsZero;
    self.logTextView.textContainer.lineFragmentPadding = 0;
    self.logTextView.layer.shadowColor = [UIColor blackColor].CGColor;
    self.logTextView.layer.shadowOffset = CGSizeMake(0, 1);
    self.logTextView.layer.shadowOpacity = 0.85;
    self.logTextView.layer.shadowRadius = 2.0;
    self.logTextView.text = @"[INFO] Select Input and Output folders to begin.";
    [self.view addSubview:self.logTextView];

    self.progressWidthConstraint = [self.progressFillContainer.widthAnchor constraintEqualToConstant:0];

    [NSLayoutConstraint activateConstraints:@[
        [self.headerTitleLabel.topAnchor constraintEqualToAnchor:safe.topAnchor constant:20],
        [self.headerTitleLabel.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:22],
        [self.headerTitleLabel.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-22],

        [inputCard.topAnchor constraintEqualToAnchor:self.headerTitleLabel.bottomAnchor constant:22],
        [inputCard.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:20],
        [inputCard.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-20],

        [outputCard.topAnchor constraintEqualToAnchor:inputCard.bottomAnchor constant:14],
        [outputCard.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:20],
        [outputCard.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-20],

        [self.convertAllButton.topAnchor constraintEqualToAnchor:outputCard.bottomAnchor constant:20],
        [self.convertAllButton.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:20],
        [self.convertAllButton.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-20],
        [self.convertAllButton.heightAnchor constraintEqualToConstant:52],

        [self.progressTrackView.topAnchor constraintEqualToAnchor:self.convertAllButton.bottomAnchor constant:24],
        [self.progressTrackView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:24],
        [self.progressTrackView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-24],
        [self.progressTrackView.heightAnchor constraintEqualToConstant:14],

        [self.progressFillContainer.topAnchor constraintEqualToAnchor:self.progressTrackView.topAnchor],
        [self.progressFillContainer.bottomAnchor constraintEqualToAnchor:self.progressTrackView.bottomAnchor],
        [self.progressFillContainer.leadingAnchor constraintEqualToAnchor:self.progressTrackView.leadingAnchor],
        self.progressWidthConstraint,

        [self.progressStatusLabel.topAnchor constraintEqualToAnchor:self.progressTrackView.bottomAnchor constant:10],
        [self.progressStatusLabel.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:20],
        [self.progressStatusLabel.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-20],

        [self.logTextView.topAnchor constraintEqualToAnchor:self.progressStatusLabel.bottomAnchor constant:28],
        [self.logTextView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:24],
        [self.logTextView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-24],
        [self.logTextView.bottomAnchor constraintEqualToAnchor:safe.bottomAnchor constant:-16]
    ]];
}

- (UIView *)createFolderCardWithTitle:(NSString *)title
                          defaultPath:(NSString *)defaultPath
                            pathLabel:(UILabel * __strong *)outPathLabel
                               button:(UIButton * __strong *)outButton
                               action:(SEL)action {
    UIView *card = [[UIView alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    card.backgroundColor = [UIColor colorWithRed:0.09 green:0.11 blue:0.16 alpha:0.65];
    card.layer.cornerRadius = 16.0;
    card.layer.borderWidth = 1.0;
    card.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.14].CGColor;

    UIImageView *iconView = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"folder"]];
    iconView.translatesAutoresizingMaskIntoConstraints = NO;
    iconView.tintColor = [UIColor colorWithWhite:0.75 alpha:1.0];
    iconView.contentMode = UIViewContentModeScaleAspectFit;
    [card addSubview:iconView];

    UILabel *titleLbl = [[UILabel alloc] init];
    titleLbl.translatesAutoresizingMaskIntoConstraints = NO;
    titleLbl.text = title;
    titleLbl.font = [UIFont systemFontOfSize:16 weight:UIFontWeightSemibold];
    titleLbl.textColor = [UIColor whiteColor];
    [card addSubview:titleLbl];

    UILabel *pathLbl = [[UILabel alloc] init];
    pathLbl.translatesAutoresizingMaskIntoConstraints = NO;
    pathLbl.text = defaultPath;
    pathLbl.font = [UIFont systemFontOfSize:12.5 weight:UIFontWeightRegular];
    pathLbl.textColor = [UIColor colorWithWhite:0.68 alpha:1.0];
    pathLbl.lineBreakMode = NSLineBreakByTruncatingMiddle;
    [card addSubview:pathLbl];
    *outPathLabel = pathLbl;

    UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
    btn.translatesAutoresizingMaskIntoConstraints = NO;
    [btn setTitle:@"Choose" forState:UIControlStateNormal];
    [btn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    btn.titleLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
    btn.backgroundColor = [UIColor colorWithRed:0.10 green:0.52 blue:0.96 alpha:0.95];
    btn.layer.cornerRadius = 10.0;
    [btn addTarget:self action:action forControlEvents:UIControlEventTouchUpInside];
    [card addSubview:btn];
    *outButton = btn;

    [NSLayoutConstraint activateConstraints:@[
        [iconView.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:16],
        [iconView.centerYAnchor constraintEqualToAnchor:card.centerYAnchor],
        [iconView.widthAnchor constraintEqualToConstant:24],
        [iconView.heightAnchor constraintEqualToConstant:24],

        [btn.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-14],
        [btn.centerYAnchor constraintEqualToAnchor:card.centerYAnchor],
        [btn.widthAnchor constraintEqualToConstant:78],
        [btn.heightAnchor constraintEqualToConstant:34],

        [titleLbl.topAnchor constraintEqualToAnchor:card.topAnchor constant:14],
        [titleLbl.leadingAnchor constraintEqualToAnchor:iconView.trailingAnchor constant:14],
        [titleLbl.trailingAnchor constraintEqualToAnchor:btn.leadingAnchor constant:-10],

        [pathLbl.topAnchor constraintEqualToAnchor:titleLbl.bottomAnchor constant:4],
        [pathLbl.leadingAnchor constraintEqualToAnchor:titleLbl.leadingAnchor],
        [pathLbl.trailingAnchor constraintEqualToAnchor:titleLbl.trailingAnchor],
        [pathLbl.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-14]
    ]];

    return card;
}

#pragma mark - Shimmer Animation (Windows File Transfer Pulse)

- (void)startShimmerAnimation {
    self.shimmerGradient.hidden = NO;
    [self.shimmerGradient removeAllAnimations];

    CGFloat trackWidth = self.progressTrackView.bounds.size.width;
    if (trackWidth <= 0) trackWidth = self.view.bounds.size.width - 48.0;

    CABasicAnimation *pulse = [CABasicAnimation animationWithKeyPath:@"position.x"];
    pulse.fromValue = @(-60.0);
    pulse.toValue = @(trackWidth + 60.0);
    pulse.duration = 1.25;
    pulse.repeatCount = HUGE_VALF;
    pulse.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseInEaseOut];
    [self.shimmerGradient addAnimation:pulse forKey:@"windowsTransferShimmer"];
}

- (void)stopShimmerAnimation {
    [self.shimmerGradient removeAllAnimations];
    self.shimmerGradient.hidden = YES;
}

- (void)setProgress:(CGFloat)fraction statusText:(NSString *)statusText {
    CGFloat clamped = MAX(0.0, MIN(1.0, fraction));
    CGFloat trackWidth = self.progressTrackView.bounds.size.width;
    self.progressWidthConstraint.constant = trackWidth * clamped;
    self.progressStatusLabel.text = statusText;

    [UIView animateWithDuration:0.22 animations:^{
        [self.progressTrackView layoutIfNeeded];
    }];
}

#pragma mark - Folder Selection

- (void)chooseInputTapped {
    if (self.isConverting) return;
    self.activePickerTarget = FolderPickerTargetInput;
    [self presentFolderPicker];
}

- (void)chooseOutputTapped {
    if (self.isConverting) return;
    self.activePickerTarget = FolderPickerTargetOutput;
    [self presentFolderPicker];
}

- (void)presentFolderPicker {
    UIDocumentPickerViewController *picker = [[UIDocumentPickerViewController alloc] initForOpeningContentTypes:@[UTTypeFolder]];
    picker.delegate = self;
    picker.allowsMultipleSelection = NO;
    [self presentViewController:picker animated:YES completion:nil];
}

- (void)documentPicker:(UIDocumentPickerViewController *)controller didPickDocumentsAtURLs:(NSArray<NSURL *> *)urls {
    NSURL *folderURL = urls.firstObject;
    if (!folderURL) return;

    if (self.activePickerTarget == FolderPickerTargetInput) {
        if (self.inputFolderURL) [self.inputFolderURL stopAccessingSecurityScopedResource];
        [folderURL startAccessingSecurityScopedResource];
        self.inputFolderURL = folderURL;
        self.inputPathLabel.text = folderURL.path;
        [self appendLog:[NSString stringWithFormat:@"[INFO] Input folder: %@", folderURL.lastPathComponent]];
    } else {
        if (self.outputFolderURL) [self.outputFolderURL stopAccessingSecurityScopedResource];
        [folderURL startAccessingSecurityScopedResource];
        self.outputFolderURL = folderURL;
        self.outputPathLabel.text = folderURL.path;
        [self appendLog:[NSString stringWithFormat:@"[INFO] Output folder: %@", folderURL.lastPathComponent]];
    }
}

#pragma mark - Batch MP3 to GarageBand (.m4a) Conversion

- (void)convertAllTapped {
    if (self.isConverting) return;

    if (!self.inputFolderURL || !self.outputFolderURL) {
        [self appendLog:@"[WARN] Please choose both Input and Output folders first."];
        return;
    }

    NSFileManager *fm = [NSFileManager defaultManager];
    NSError *dirError = nil;
    NSArray<NSURL *> *items = [fm contentsOfDirectoryAtURL:self.inputFolderURL
                                includingPropertiesForKeys:nil
                                                   options:NSDirectoryEnumerationSkipsHiddenFiles
                                                     error:&dirError];
    if (dirError) {
        [self appendLog:[NSString stringWithFormat:@"[ERR] Could not read input folder: %@", dirError.localizedDescription]];
        return;
    }

    NSMutableArray<NSURL *> *mp3Files = [NSMutableArray array];
    for (NSURL *item in items) {
        if ([item.pathExtension.lowercaseString isEqualToString:@"mp3"]) {
            [mp3Files addObject:item];
        }
    }

    [mp3Files sortUsingComparator:^NSComparisonResult(NSURL *a, NSURL *b) {
        return [a.lastPathComponent localizedStandardCompare:b.lastPathComponent];
    }];

    self.logTextView.text = @"";
    [self appendLog:[NSString stringWithFormat:@"[INFO] Found %lu .mp3 file(s).", (unsigned long)mp3Files.count]];

    if (mp3Files.count == 0) {
        [self setProgress:0.0 statusText:@"No .mp3 files found"];
        return;
    }

    self.isConverting = YES;
    self.convertAllButton.enabled = NO;
    self.chooseInputButton.enabled = NO;
    self.chooseOutputButton.enabled = NO;

    [self setProgress:0.02 statusText:[NSString stringWithFormat:@"Starting 0/%lu...", (unsigned long)mp3Files.count]];
    [self startShimmerAnimation];

    [self convertFileAtIndex:0 inList:mp3Files];
}

- (void)convertFileAtIndex:(NSUInteger)index inList:(NSArray<NSURL *> *)mp3Files {
    NSUInteger total = mp3Files.count;
    if (index >= total) {
        self.isConverting = NO;
        self.convertAllButton.enabled = YES;
        self.chooseInputButton.enabled = YES;
        self.chooseOutputButton.enabled = YES;
        [self stopShimmerAnimation];
        [self setProgress:1.0 statusText:[NSString stringWithFormat:@"Completed %lu/%lu (100%%)", (unsigned long)total, (unsigned long)total]];
        [self appendLog:@"[DONE] All files converted for GarageBand."];
        return;
    }

    NSURL *srcURL = mp3Files[index];
    NSString *baseName = [srcURL.lastPathComponent stringByDeletingPathExtension];
    NSString *outName = [NSString stringWithFormat:@"%@.m4a", baseName];
    NSURL *destURL = [self.outputFolderURL URLByAppendingPathComponent:outName];

    NSUInteger displayNum = index + 1;
    CGFloat pct = ((CGFloat)index / (CGFloat)total);
    NSInteger pctInt = (NSInteger)round(pct * 100.0);

    [self setProgress:MAX(0.04, pct)
           statusText:[NSString stringWithFormat:@"Converting %lu/%lu -> %@ (%ld%%)", (unsigned long)displayNum, (unsigned long)total, outName, (long)pctInt]];
    [self appendLog:[NSString stringWithFormat:@"[RUN] Converting: %@ -> %@...", srcURL.lastPathComponent, outName]];

    // Stage into temporary directory first so AVAssetExportSession works reliably across security-scoped folders
    NSURL *tempDir = [NSFileManager defaultManager].temporaryDirectory;
    NSURL *tempInputURL = [tempDir URLByAppendingPathComponent:srcURL.lastPathComponent];
    NSURL *tempOutputURL = [tempDir URLByAppendingPathComponent:outName];

    NSFileManager *fm = [NSFileManager defaultManager];
    [fm removeItemAtURL:tempInputURL error:nil];
    [fm removeItemAtURL:tempOutputURL error:nil];

    NSError *copyErr = nil;
    if (![fm copyItemAtURL:srcURL toURL:tempInputURL error:&copyErr]) {
        [self appendLog:[NSString stringWithFormat:@"[ERR] Failed reading %@: %@", srcURL.lastPathComponent, copyErr.localizedDescription]];
        [self convertFileAtIndex:index + 1 inList:mp3Files];
        return;
    }

    AVURLAsset *asset = [AVURLAsset URLAssetWithURL:tempInputURL options:nil];
    AVAssetExportSession *session = [[AVAssetExportSession alloc] initWithAsset:asset presetName:AVAssetExportPresetAppleM4A];
    session.outputURL = tempOutputURL;
    session.outputFileType = AVFileTypeAppleM4A;

    __weak typeof(self) weakSelf = self;
    [session exportAsynchronouslyWithCompletionHandler:^{
        dispatch_async(dispatch_get_main_queue(), ^{
            __strong typeof(weakSelf) strongSelf = weakSelf;
            if (!strongSelf) return;

            [fm removeItemAtURL:tempInputURL error:nil];

            if (session.status == AVAssetExportSessionStatusCompleted) {
                [fm removeItemAtURL:destURL error:nil];
                NSError *moveErr = nil;
                if ([fm moveItemAtURL:tempOutputURL toURL:destURL error:&moveErr]) {
                    [strongSelf appendLog:[NSString stringWithFormat:@"[OK] %@ -> %@", srcURL.lastPathComponent, outName]];
                } else {
                    [fm removeItemAtURL:tempOutputURL error:nil];
                    [strongSelf appendLog:[NSString stringWithFormat:@"[ERR] Save failed for %@: %@", outName, moveErr.localizedDescription]];
                }
            } else {
                [fm removeItemAtURL:tempOutputURL error:nil];
                [strongSelf appendLog:[NSString stringWithFormat:@"[ERR] %@: %@", srcURL.lastPathComponent, session.error.localizedDescription ?: @"Export failed"]];
            }

            CGFloat donePct = (CGFloat)(index + 1) / (CGFloat)total;
            [strongSelf setProgress:donePct
                         statusText:[NSString stringWithFormat:@"Converting %lu/%lu -> %@ (%ld%%)",
                                     (unsigned long)displayNum, (unsigned long)total, outName, (long)round(donePct * 100.0)]];

            [strongSelf convertFileAtIndex:index + 1 inList:mp3Files];
        });
    }];
}

- (void)appendLog:(NSString *)line {
    if (self.logTextView.text.length == 0) {
        self.logTextView.text = line;
    } else {
        self.logTextView.text = [self.logTextView.text stringByAppendingFormat:@"\n%@", line];
    }
    if (self.logTextView.text.length > 0) {
        NSRange bottom = NSMakeRange(self.logTextView.text.length - 1, 1);
        [self.logTextView scrollRangeToVisible:bottom];
    }
}

- (void)dealloc {
    if (self.inputFolderURL) [self.inputFolderURL stopAccessingSecurityScopedResource];
    if (self.outputFolderURL) [self.outputFolderURL stopAccessingSecurityScopedResource];
}

@end
