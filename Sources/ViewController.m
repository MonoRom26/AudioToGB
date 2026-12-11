#import <UIKit/UIKit.h>
#import <WebKit/WebKit.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>
#import <AVFoundation/AVFoundation.h>

@interface ViewController : UIViewController <UIDocumentPickerDelegate>
@property (nonatomic, strong) WKWebView *bgWebView;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) UIButton *selectButton;
@property (nonatomic, strong) UIActivityIndicatorView *spinner;
@property (nonatomic, strong) NSURL *convertedOutputURL;
@end

@implementation ViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:0.02 green:0.03 blue:0.05 alpha:1.0];

    [self setupFluidBackground];
    [self setupUI];
}

#pragma mark - Fluid v2 WKWebView Background (Replaces bg.mp4)

- (void)setupFluidBackground {
    WKWebViewConfiguration *config = [[WKWebViewConfiguration alloc] init];
    config.suppressesIncrementalRendering = YES;

    self.bgWebView = [[WKWebView alloc] initWithFrame:self.view.bounds configuration:config];
    self.bgWebView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.bgWebView.opaque = NO;
    self.bgWebView.backgroundColor = [UIColor colorWithRed:0.02 green:0.03 blue:0.05 alpha:1.0];
    self.bgWebView.scrollView.isScrollEnabled = NO;
    self.bgWebView.userInteractionEnabled = NO;

    [self.view insertSubview:self.bgWebView atIndex:0];

    NSURL *htmlURL = [[NSBundle mainBundle] URLForResource:@"fluid" withExtension:@"html"];
    if (htmlURL) {
        [self.bgWebView loadFileURL:htmlURL allowingReadAccessToURL:[htmlURL URLByDeletingLastPathComponent]];
    }
}

#pragma mark - AudioToGB Interface

- (void)setupUI {
    UIView *cardView = [[UIView alloc] init];
    cardView.translatesAutoresizingMaskIntoConstraints = NO;
    cardView.backgroundColor = [UIColor colorWithWhite:0.08 alpha:0.78];
    cardView.layer.cornerRadius = 22.0;
    cardView.layer.borderWidth = 1.0;
    cardView.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.15].CGColor;
    [self.view addSubview:cardView];

    self.titleLabel = [[UILabel alloc] init];
    self.titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.titleLabel.text = @"AudioToGB";
    self.titleLabel.font = [UIFont systemFontOfSize:28 weight:UIFontWeightBold];
    self.titleLabel.textColor = [UIColor whiteColor];
    self.titleLabel.textAlignment = NSTextAlignmentCenter;
    [cardView addSubview:self.titleLabel];

    self.statusLabel = [[UILabel alloc] init];
    self.statusLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.statusLabel.text = @"Select an .mp3 or audio file to convert for GarageBand (.m4a)";
    self.statusLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightRegular];
    self.statusLabel.textColor = [UIColor colorWithWhite:0.82 alpha:1.0];
    self.statusLabel.textAlignment = NSTextAlignmentCenter;
    self.statusLabel.numberOfLines = 0;
    [cardView addSubview:self.statusLabel];

    self.selectButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.selectButton.translatesAutoresizingMaskIntoConstraints = NO;
    [self.selectButton setTitle:@"Select Audio File" forState:UIControlStateNormal];
    [self.selectButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.selectButton.titleLabel.font = [UIFont systemFontOfSize:17 weight:UIFontWeightSemibold];
    self.selectButton.backgroundColor = [UIColor colorWithRed:0.12 green:0.55 blue:0.95 alpha:0.9];
    self.selectButton.layer.cornerRadius = 14.0;
    [self.selectButton addTarget:self action:@selector(selectAudioTapped) forControlEvents:UIControlEventTouchUpInside];
    [cardView addSubview:self.selectButton];

    self.spinner = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleLarge];
    self.spinner.translatesAutoresizingMaskIntoConstraints = NO;
    self.spinner.color = [UIColor whiteColor];
    self.spinner.hidesWhenStopped = YES;
    [cardView addSubview:self.spinner];

    [NSLayoutConstraint activateConstraints:@[
        [cardView.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [cardView.centerYAnchor constraintEqualToAnchor:self.view.centerYAnchor],
        [cardView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:24],
        [cardView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-24],

        [self.titleLabel.topAnchor constraintEqualToAnchor:cardView.topAnchor constant:28],
        [self.titleLabel.leadingAnchor constraintEqualToAnchor:cardView.leadingAnchor constant:20],
        [self.titleLabel.trailingAnchor constraintEqualToAnchor:cardView.trailingAnchor constant:-20],

        [self.statusLabel.topAnchor constraintEqualToAnchor:self.titleLabel.bottomAnchor constant:12],
        [self.statusLabel.leadingAnchor constraintEqualToAnchor:cardView.leadingAnchor constant:20],
        [self.statusLabel.trailingAnchor constraintEqualToAnchor:cardView.trailingAnchor constant:-20],

        [self.spinner.topAnchor constraintEqualToAnchor:self.statusLabel.bottomAnchor constant:16],
        [self.spinner.centerXAnchor constraintEqualToAnchor:cardView.centerXAnchor],

        [self.selectButton.topAnchor constraintEqualToAnchor:self.spinner.bottomAnchor constant:16],
        [self.selectButton.leadingAnchor constraintEqualToAnchor:cardView.leadingAnchor constant:24],
        [self.selectButton.trailingAnchor constraintEqualToAnchor:cardView.trailingAnchor constant:-24],
        [self.selectButton.heightAnchor constraintEqualToConstant:50],
        [self.selectButton.bottomAnchor constraintEqualToAnchor:cardView.bottomAnchor constant:-28]
    ]];
}

#pragma mark - File Selection & Conversion to GarageBand (.m4a)

- (void)selectAudioTapped {
    NSArray<UTType *> *types = @[UTTypeAudio];
    UIDocumentPickerViewController *picker = [[UIDocumentPickerViewController alloc] initForOpeningContentTypes:types asCopy:YES];
    picker.delegate = self;
    picker.allowsMultipleSelection = NO;
    [self presentViewController:picker animated:YES completion:nil];
}

- (void)documentPicker:(UIDocumentPickerViewController *)controller didPickDocumentsAtURLs:(NSArray<NSURL *> *)urls {
    NSURL *pickedURL = urls.firstObject;
    if (!pickedURL) return;

    [self convertAudioToM4A:pickedURL];
}

- (void)convertAudioToM4A:(NSURL *)sourceURL {
    self.selectButton.enabled = NO;
    [self.spinner startAnimating];
    self.statusLabel.text = [NSString stringWithFormat:@"Converting %@...", sourceURL.lastPathComponent];

    [self cleanupPreviousExport];

    AVURLAsset *asset = [AVURLAsset URLAssetWithURL:sourceURL options:nil];
    AVAssetExportSession *exportSession = [[AVAssetExportSession alloc] initWithAsset:asset presetName:AVAssetExportPresetAppleM4A];

    if (!exportSession) {
        [self finishWithError:@"Unable to initialize audio exporter." sourceToCleanup:sourceURL];
        return;
    }

    NSString *baseName = [[sourceURL lastPathComponent] stringByDeletingPathExtension];
    NSString *outputFileName = [NSString stringWithFormat:@"%@.m4a", baseName];
    NSURL *tempDir = [NSFileManager defaultManager].temporaryDirectory;
    NSURL *outputURL = [tempDir URLByAppendingPathComponent:outputFileName];

    [[NSFileManager defaultManager] removeItemAtURL:outputURL error:nil];

    exportSession.outputURL = outputURL;
    exportSession.outputFileType = AVFileTypeAppleM4A;

    __weak typeof(self) weakSelf = self;
    [exportSession exportAsynchronouslyWithCompletionHandler:^{
        dispatch_async(dispatch_get_main_queue(), ^{
            __strong typeof(weakSelf) strongSelf = weakSelf;
            if (!strongSelf) return;

            // Delete temporary picked input copy after conversion
            [[NSFileManager defaultManager] removeItemAtURL:sourceURL error:nil];

            if (exportSession.status == AVAssetExportSessionStatusCompleted) {
                strongSelf.convertedOutputURL = outputURL;
                [strongSelf.spinner stopAnimating];
                strongSelf.selectButton.enabled = YES;
                strongSelf.statusLabel.text = [NSString stringWithFormat:@"Ready for GarageBand: %@", outputFileName];
                [strongSelf shareConvertedFile:outputURL];
            } else {
                NSString *errMsg = exportSession.error.localizedDescription ?: @"Conversion failed.";
                [strongSelf finishWithError:errMsg sourceToCleanup:nil];
            }
        });
    }];
}

- (void)shareConvertedFile:(NSURL *)fileURL {
    UIActivityViewController *activityVC = [[UIActivityViewController alloc] initWithActivityItems:@[fileURL] applicationActivities:nil];
    __weak typeof(self) weakSelf = self;
    activityVC.completionWithItemsHandler = ^(UIActivityType activityType, BOOL completed, NSArray *returnedItems, NSError *activityError) {
        [weakSelf cleanupPreviousExport];
    };

    if (UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad) {
        activityVC.popoverPresentationController.sourceView = self.selectButton;
        activityVC.popoverPresentationController.sourceRect = self.selectButton.bounds;
    }
    [self presentViewController:activityVC animated:YES completion:nil];
}

- (void)finishWithError:(NSString *)message sourceToCleanup:(NSURL *)sourceURL {
    if (sourceURL) {
        [[NSFileManager defaultManager] removeItemAtURL:sourceURL error:nil];
    }
    [self.spinner stopAnimating];
    self.selectButton.enabled = YES;
    self.statusLabel.text = message;
}

- (void)cleanupPreviousExport {
    if (self.convertedOutputURL) {
        [[NSFileManager defaultManager] removeItemAtURL:self.convertedOutputURL error:nil];
        self.convertedOutputURL = nil;
    }
}

- (void)dealloc {
    [self cleanupPreviousExport];
}

@end
