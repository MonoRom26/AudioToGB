#import <UIKit/UIKit.h>
#import <AVFoundation/AVFoundation.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>

@interface ViewController : UIViewController <UIDocumentPickerDelegate>
@property (nonatomic, strong) NSURL *inputFolderURL;
@property (nonatomic, strong) NSURL *outputFolderURL;
@property (nonatomic, assign) BOOL pickingInput;
@property (nonatomic, strong) UILabel *inputLabel;
@property (nonatomic, strong) UILabel *outputLabel;
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) UIButton *convertButton;
@property (nonatomic, strong) UITextView *logView;
@end

@implementation ViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"MP3 to GarageBand";
    self.view.backgroundColor = [UIColor systemBackgroundColor];

    UIStackView *stack = [[UIStackView alloc] init];
    stack.axis = UILayoutConstraintAxisVertical;
    stack.spacing = 14;
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:stack];

    [NSLayoutConstraint activateConstraints:@[
        [stack.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor constant:16],
        [stack.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:16],
        [stack.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-16],
        [stack.bottomAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.bottomAnchor constant:-16]
    ]];

    self.inputLabel = [[UILabel alloc] init];
    self.inputLabel.text = @"Input Folder: Not selected";
    self.inputLabel.numberOfLines = 1;
    [stack addArrangedSubview:self.inputLabel];

    UIButton *pickInputBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    [pickInputBtn setTitle:@"Choose Input Folder (.mp3)" forState:UIControlStateNormal];
    pickInputBtn.backgroundColor = [UIColor systemBlueColor];
    [pickInputBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    pickInputBtn.layer.cornerRadius = 8;
    [pickInputBtn.heightAnchor constraintEqualToConstant:44].active = YES;
    [pickInputBtn addTarget:self action:@selector(chooseInputFolder) forControlEvents:UIControlEventTouchUpInside];
    [stack addArrangedSubview:pickInputBtn];

    self.outputLabel = [[UILabel alloc] init];
    self.outputLabel.text = @"Output Folder: Not selected";
    self.outputLabel.numberOfLines = 1;
    [stack addArrangedSubview:self.outputLabel];

    UIButton *pickOutputBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    [pickOutputBtn setTitle:@"Choose Output Folder (.m4a)" forState:UIControlStateNormal];
    pickOutputBtn.backgroundColor = [UIColor systemBlueColor];
    [pickOutputBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    pickOutputBtn.layer.cornerRadius = 8;
    [pickOutputBtn.heightAnchor constraintEqualToConstant:44].active = YES;
    [pickOutputBtn addTarget:self action:@selector(chooseOutputFolder) forControlEvents:UIControlEventTouchUpInside];
    [stack addArrangedSubview:pickOutputBtn];

    self.convertButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.convertButton setTitle:@"Convert All MP3s for GarageBand" forState:UIControlStateNormal];
    self.convertButton.backgroundColor = [UIColor systemGrayColor];
    [self.convertButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.convertButton.titleLabel.font = [UIFont boldSystemFontOfSize:16];
    self.convertButton.layer.cornerRadius = 10;
    self.convertButton.enabled = NO;
    [self.convertButton.heightAnchor constraintEqualToConstant:50].active = YES;
    [self.convertButton addTarget:self action:@selector(startConversion) forControlEvents:UIControlEventTouchUpInside];
    [stack addArrangedSubview:self.convertButton];

    self.statusLabel = [[UILabel alloc] init];
    self.statusLabel.text = @"Status: Ready";
    self.statusLabel.textColor = [UIColor secondaryLabelColor];
    [stack addArrangedSubview:self.statusLabel];

    self.logView = [[UITextView alloc] init];
    self.logView.editable = NO;
    self.logView.font = [UIFont monospacedSystemFontOfSize:12 weight:UIFontWeightRegular];
    self.logView.backgroundColor = [UIColor secondarySystemBackgroundColor];
    self.logView.layer.cornerRadius = 8;
    [stack addArrangedSubview:self.logView];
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
        self.inputLabel.text = [NSString stringWithFormat:@"Input: %@", url.lastPathComponent];
    } else {
        self.outputFolderURL = url;
        self.outputLabel.text = [NSString stringWithFormat:@"Output: %@", url.lastPathComponent];
    }

    if (self.inputFolderURL && self.outputFolderURL) {
        self.convertButton.enabled = YES;
        self.convertButton.backgroundColor = [UIColor systemGreenColor];
    }
}

- (void)appendLog:(NSString *)line {
    dispatch_async(dispatch_get_main_queue(), ^{
        self.logView.text = [self.logView.text stringByAppendingFormat:@"%@\n", line];
    });
}

- (void)startConversion {
    if (!self.inputFolderURL || !self.outputFolderURL) return;

    self.convertButton.enabled = NO;
    self.logView.text = @"";
    self.statusLabel.text = @"Status: Scanning folder...";

    NSURL *inURL = self.inputFolderURL;
    NSURL *outURL = self.outputFolderURL;

    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        BOOL inAccess = [inURL startAccessingSecurityScopedResource];
        BOOL outAccess = [outURL startAccessingSecurityScopedResource];

        NSFileManager *fm = [NSFileManager defaultManager];
        NSError *dirError = nil;
        NSArray<NSURL *> *items = [fm contentsOfDirectoryAtURL:inURL includingPropertiesForKeys:nil options:NSDirectoryEnumerationSkipsHiddenFiles error:&dirError];

        if (!items) {
            [self appendLog:[NSString stringWithFormat:@"Failed to read input folder: %@", dirError.localizedDescription]];
            if (inAccess) [inURL stopAccessingSecurityScopedResource];
            if (outAccess) [outURL stopAccessingSecurityScopedResource];
            dispatch_async(dispatch_get_main_queue(), ^{
                self.statusLabel.text = @"Status: Error reading folder";
                self.convertButton.enabled = YES;
            });
            return;
        }

        NSMutableArray<NSURL *> *mp3s = [NSMutableArray array];
        for (NSURL *item in items) {
            if ([item.pathExtension.lowercaseString isEqualToString:@"mp3"]) {
                [mp3s addObject:item];
            }
        }

        if (mp3s.count == 0) {
            [self appendLog:@"No .mp3 files found in selected folder."];
            if (inAccess) [inURL stopAccessingSecurityScopedResource];
            if (outAccess) [outURL stopAccessingSecurityScopedResource];
            dispatch_async(dispatch_get_main_queue(), ^{
                self.statusLabel.text = @"Status: No MP3 files found";
                self.convertButton.enabled = YES;
            });
            return;
        }

        [self appendLog:[NSString stringWithFormat:@"Found %lu .mp3 file(s).", (unsigned long)mp3s.count]];
        __block NSUInteger successCount = 0;

        for (NSUInteger i = 0; i < mp3s.count; i++) {
            NSURL *src = mp3s[i];
            NSString *baseName = src.URLByDeletingPathExtension.lastPathComponent;
            NSURL *dst = [outURL URLByAppendingPathComponent:[NSString stringWithFormat:@"%@.m4a", baseName]];

            dispatch_async(dispatch_get_main_queue(), ^{
                self.statusLabel.text = [NSString stringWithFormat:@"Converting %lu/%lu: %@", (unsigned long)(i + 1), (unsigned long)mp3s.count, src.lastPathComponent];
            });

            if ([fm fileExistsAtPath:dst.path]) {
                [fm removeItemAtURL:dst error:nil];
            }

            AVURLAsset *asset = [AVURLAsset URLAssetWithURL:src options:nil];
            AVAssetExportSession *session = [AVAssetExportSession exportSessionWithAsset:asset presetName:AVAssetExportPresetAppleM4A];

            if (!session) {
                [self appendLog:[NSString stringWithFormat:@"Unsupported format: %@", src.lastPathComponent]];
                continue;
            }

            session.outputURL = dst;
            session.outputFileType = AVFileTypeAppleM4A;

            dispatch_semaphore_t sema = dispatch_semaphore_create(0);
            [session exportAsynchronouslyWithCompletionHandler:^{
                if (session.status == AVAssetExportSessionStatusCompleted) {
                    successCount++;
                    [self appendLog:[NSString stringWithFormat:@"OK: %@.m4a", baseName]];
                } else {
                    [self appendLog:[NSString stringWithFormat:@"FAIL %@: %@", src.lastPathComponent, session.error.localizedDescription]];
                }
                dispatch_semaphore_signal(sema);
            }];
            dispatch_semaphore_wait(sema, DISPATCH_TIME_FOREVER);
        }

        if (inAccess) [inURL stopAccessingSecurityScopedResource];
        if (outAccess) [outURL stopAccessingSecurityScopedResource];

        dispatch_async(dispatch_get_main_queue(), ^{
            self.statusLabel.text = [NSString stringWithFormat:@"Done! Converted %lu/%lu files.", (unsigned long)successCount, (unsigned long)mp3s.count];
            self.convertButton.enabled = YES;
        });
    });
}

@end
