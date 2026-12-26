#import "Download.h"
#import <AVFoundation/AVFoundation.h>
#import <Photos/Photos.h>

// Running downloads (main thread only)
static NSMutableSet<SCIDownloadDelegate *> *activeDownloads;

@interface SCIDownloadDelegate ()
@property (nonatomic) DownloadAction action;
@property (nonatomic) BOOL cancelled;
@property (nonatomic) BOOL needsAnimation;
@property (nonatomic) BOOL usedFallback;

@property (nonatomic, strong) NSURL *audioURL;    // Still to be downloaded and merged
@property (nonatomic, strong) NSURL *fallbackURL; // Tried once if the main address can't be used
@property (nonatomic, strong) NSURL *videoFile;   // Downloaded video that waits for its audio

@property (nonatomic, strong) SCIDownloadManager *downloadManager;
@property (nonatomic, strong) AVAssetExportSession *exportSession;
@property (nonatomic, strong) JGProgressHUD *hud;
@end

// Extension that matches the contents of a media file, nil if it isn't media
static NSString *SCIMediaExtension(NSURL *file) {
    NSFileHandle *handle = [NSFileHandle fileHandleForReadingFromURL:file error:nil];
    NSData *data = [handle readDataOfLength:12];
    [handle closeFile];
    if (data.length < 12) return nil;

    const char *bytes = data.bytes;
    if (!memcmp(bytes, "GIF8", 4)) return @"gif";
    if (!memcmp(bytes, "\xFF\xD8\xFF", 3)) return @"jpg";
    if (!memcmp(bytes, "\x89PNG", 4)) return @"png";
    if (!memcmp(bytes, "RIFF", 4) && !memcmp(bytes + 8, "WEBP", 4)) return @"webp";
    if (!memcmp(bytes + 4, "ftyp", 4)) {
        if (!memcmp(bytes + 8, "avif", 4)) return @"avif";
        if (!memcmp(bytes + 8, "hei", 3) || !memcmp(bytes + 8, "mif1", 4)) return @"heic";
        return @"mp4";
    }

    return nil;
}

static void SCIRemoveFile(NSURL *file) {
    if (file) [[NSFileManager defaultManager] removeItemAtURL:file error:nil];
}

@implementation SCIDownloadDelegate

// MARK: - Starting

+ (instancetype)downloadWithFallbackAction:(DownloadAction)action {
    SCIDownloadDelegate *download = [[self alloc] init];
    download.action = [SCIUtils getBoolPref:@"save_to_gallery"] ? gallery : action;

    return download;
}

+ (void)downloadPhotoWithURL:(NSURL *)url {
    [[self downloadWithFallbackAction:quickLook] startWithURL:url label:@"İndiriliyor"];
}

+ (void)previewPhotoWithURL:(NSURL *)url {
    SCIDownloadDelegate *download = [[self alloc] init];
    download.action = quickLook;
    [download startWithURL:url label:@"Yükleniyor"];
}

+ (void)downloadGIFWithURL:(NSURL *)url videoURL:(NSURL *)videoURL {
    SCIDownloadDelegate *download = [self downloadWithFallbackAction:share];
    download.needsAnimation = YES;
    download.fallbackURL = url ? videoURL : nil;
    [download startWithURL:url ?: videoURL label:@"İndiriliyor"];
}

+ (void)downloadVideo:(id)video media:(id)media {
    NSArray<SCIVideoOption *> *options = [SCIVideoOption optionsForVideo:video media:media];
    if (!options.count) {
        [SCIUtils showErrorHUDWithDescription:@"Videonun adresi alınamadı"];
        return;
    }

    NSString *quality = [SCIUtils getStringPref:@"dw_video_quality"];
    if ([quality isEqualToString:@"medium"]) {
        [self downloadOption:[SCIVideoOption mediumOptionIn:options] from:options];
        return;
    }
    if ([quality isEqualToString:@"highest"]) {
        [self downloadOption:[SCIVideoOption highestOptionIn:options] from:options];
        return;
    }

    // "ask": never start by itself, even if there is only one quality
    NSString *message = nil;
    for (SCIVideoOption *option in options) {
        if (!option.savable) message = @"Fotoğraflar uygulaması VP9 ve AV1 videoları açamayabilir. Seçtiğiniz kalite işlenemezse standart kalite indirilir.";
    }

    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"İndirme kalitesi" message:message preferredStyle:UIAlertControllerStyleActionSheet];
    for (SCIVideoOption *option in options) {
        [alert addAction:[UIAlertAction actionWithTitle:option.label style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
            [self downloadOption:option from:options];
        }]];
    }
    [alert addAction:[UIAlertAction actionWithTitle:@"Vazgeç" style:UIAlertActionStyleCancel handler:nil]];

    // Required on iPad
    UIViewController *presenter = topMostController();
    alert.popoverPresentationController.sourceView = presenter.view;
    alert.popoverPresentationController.sourceRect = CGRectMake(CGRectGetMidX(presenter.view.bounds), CGRectGetMidY(presenter.view.bounds), 1, 1);
    alert.popoverPresentationController.permittedArrowDirections = 0;

    [presenter presentViewController:alert animated:YES completion:nil];
}

+ (void)downloadOption:(SCIVideoOption *)option from:(NSArray<SCIVideoOption *> *)options {
    SCIDownloadDelegate *download = [self downloadWithFallbackAction:share];
    download.audioURL = option.audioURL;

    // If the parts can't be merged, use the best complete file
    if (!option.complete) {
        for (SCIVideoOption *other in options) {
            if (other.complete) {
                download.fallbackURL = other.videoURL;
                break;
            }
        }
    }

    [download startWithURL:option.videoURL label:@"İndiriliyor"];
}

- (void)startWithURL:(NSURL *)url label:(NSString *)label {
    if (!url) {
        [SCIUtils showErrorHUDWithDescription:@"İndirilecek dosyanın adresi alınamadı"];
        return;
    }

    if (!activeDownloads) activeDownloads = [NSMutableSet set];
    [activeDownloads addObject:self];

    JGProgressHUDRingIndicatorView *indicatorView = [[JGProgressHUDRingIndicatorView alloc] init];
    indicatorView.roundProgressLine = YES;
    indicatorView.ringWidth = 3.5;

    self.hud = [[JGProgressHUD alloc] init];
    self.hud.textLabel.text = label;
    self.hud.indicatorView = indicatorView;
    self.hud.detailTextLabel.text = @"İptal etmek için dışarı dokunun";

    __weak typeof(self) weakSelf = self;
    self.hud.tapOutsideBlock = ^(JGProgressHUD *HUD) {
        [weakSelf cancel];
    };
    [self.hud showInView:topMostController().view];

    self.downloadManager = [[SCIDownloadManager alloc] initWithDelegate:self];
    [self.downloadManager downloadFileWithURL:url fileExtension:@"mp4"];
}

// MARK: - Ending

- (void)end {
    [self.hud dismiss];
    SCIRemoveFile(self.videoFile);
    self.videoFile = nil;
    [activeDownloads removeObject:self];
}

- (void)cancel {
    if (self.cancelled) return;

    self.cancelled = YES;
    [self.downloadManager cancelDownload];
    [self.exportSession cancelExport];
    [self end];
}

- (void)failWithMessage:(NSString *)message {
    [self end];
    [SCIUtils showErrorHUDWithDescription:message];
}

// Returns NO if there is nothing else to try
- (BOOL)startFallback {
    if (!self.fallbackURL) return NO;

    NSURL *url = self.fallbackURL;
    SCIRemoveFile(self.videoFile);
    self.videoFile = nil;
    self.fallbackURL = nil;
    self.audioURL = nil;
    self.usedFallback = YES;

    [self.downloadManager downloadFileWithURL:url fileExtension:@"mp4"];
    return YES;
}

// MARK: - Download events (called from a background thread)

- (void)downloadDidStart {}
- (void)downloadDidCancel {}

- (void)downloadDidProgress:(float)progress {
    dispatch_async(dispatch_get_main_queue(), ^{
        // The audio is much smaller than the video
        float total = self.videoFile ? 0.9 + progress * 0.1 : (self.audioURL ? progress * 0.9 : progress);
        [self.hud setProgress:total animated:NO];
    });
}

- (void)downloadDidFinishWithError:(NSError *)error {
    if (!error) return;

    dispatch_async(dispatch_get_main_queue(), ^{
        if (self.cancelled) return;

        NSLog(@"[SCInsta] Download: Failed with error: \"%@\"", error);
        if (![self startFallback]) [self failWithMessage:@"İndirilemedi, daha sonra tekrar deneyin"];
    });
}

- (void)downloadDidFinishWithFileURL:(NSURL *)fileURL {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (self.cancelled) {
            SCIRemoveFile(fileURL);
        }
        else if (self.audioURL && !self.videoFile) {
            self.videoFile = fileURL;
            [self.downloadManager downloadFileWithURL:self.audioURL fileExtension:@"mp4"];
        }
        else if (self.videoFile) {
            [self mergeWithAudioFile:fileURL];
        }
        else {
            [self finishWithFile:fileURL];
        }
    });
}

// MARK: - Merging

- (void)mergeWithAudioFile:(NSURL *)audioFile {
    self.hud.textLabel.text = @"Birleştiriliyor";
    NSURL *videoFile = self.videoFile;

    // Reading the tracks blocks the thread
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        AVAssetExportSession *export = [SCIDownloadDelegate exportSessionForVideo:videoFile audio:audioFile];

        dispatch_async(dispatch_get_main_queue(), ^{
            if (self.cancelled || !export) {
                SCIRemoveFile(audioFile);
                if (!self.cancelled && ![self startFallback]) [self failWithMessage:@"Video ve ses birleştirilemedi"];
                return;
            }

            self.exportSession = export;
            [export exportAsynchronouslyWithCompletionHandler:^{
                dispatch_async(dispatch_get_main_queue(), ^{
                    SCIRemoveFile(audioFile);

                    if (self.cancelled) {
                        SCIRemoveFile(export.outputURL);
                    }
                    else if (export.status == AVAssetExportSessionStatusCompleted) {
                        [self finishWithFile:export.outputURL];
                    }
                    else {
                        NSLog(@"[SCInsta] Download: Merging failed: %@", export.error);
                        SCIRemoveFile(export.outputURL);
                        if (![self startFallback]) [self failWithMessage:@"Video ve ses birleştirilemedi"];
                    }
                });
            }];
        });
    });
}

// shortcut: iOS can refuse to read VP9 and AV1 files, which ends in the fallback. Write our own MP4 merging if those qualities matter
+ (AVAssetExportSession *)exportSessionForVideo:(NSURL *)videoFile audio:(NSURL *)audioFile {
    NSDictionary *precise = @{ AVURLAssetPreferPreciseDurationAndTimingKey: @(YES) };
    AVURLAsset *videoAsset = [AVURLAsset URLAssetWithURL:videoFile options:precise];
    AVURLAsset *audioAsset = [AVURLAsset URLAssetWithURL:audioFile options:precise];

    AVAssetTrack *video = [videoAsset tracksWithMediaType:AVMediaTypeVideo].firstObject;
    AVAssetTrack *audio = [audioAsset tracksWithMediaType:AVMediaTypeAudio].firstObject;
    if (!video || !audio) return nil;

    AVMutableComposition *composition = [AVMutableComposition composition];
    AVMutableCompositionTrack *videoTrack = [composition addMutableTrackWithMediaType:AVMediaTypeVideo preferredTrackID:kCMPersistentTrackID_Invalid];
    AVMutableCompositionTrack *audioTrack = [composition addMutableTrackWithMediaType:AVMediaTypeAudio preferredTrackID:kCMPersistentTrackID_Invalid];

    CMTimeRange videoRange = video.timeRange;
    if (![videoTrack insertTimeRange:videoRange ofTrack:video atTime:kCMTimeZero error:nil]) return nil;
    videoTrack.preferredTransform = video.preferredTransform;

    // Keep the audio in sync, and never longer than the video
    CMTimeRange audioRange = CMTimeRangeGetIntersection(audio.timeRange, videoRange);
    if (CMTIMERANGE_IS_EMPTY(audioRange)) return nil;
    if (![audioTrack insertTimeRange:audioRange ofTrack:audio atTime:CMTimeSubtract(audioRange.start, videoRange.start) error:nil]) return nil;

    AVAssetExportSession *export = [[AVAssetExportSession alloc] initWithAsset:composition presetName:AVAssetExportPresetPassthrough];
    if (![export.supportedFileTypes containsObject:AVFileTypeMPEG4]) return nil;

    export.outputURL = [[videoFile URLByDeletingLastPathComponent] URLByAppendingPathComponent:[NSUUID.UUID.UUIDString stringByAppendingPathExtension:@"mp4"]];
    export.outputFileType = AVFileTypeMPEG4;
    return export;
}

// MARK: - Result

- (void)finishWithFile:(NSURL *)file {
    NSString *extension = SCIMediaExtension(file);
    BOOL animated = [@[@"gif", @"mp4"] containsObject:extension ?: @""];

    if (!extension || (self.needsAnimation && !animated && self.fallbackURL)) {
        SCIRemoveFile(file);
        if (![self startFallback]) [self failWithMessage:@"İndirilen dosya geçerli bir fotoğraf veya video değil"];
        return;
    }

    if (![file.pathExtension isEqualToString:extension]) {
        NSURL *renamed = [[file URLByDeletingPathExtension] URLByAppendingPathExtension:extension];
        if ([[NSFileManager defaultManager] moveItemAtURL:file toURL:renamed error:nil]) file = renamed;
    }

    if (self.action == gallery) {
        [self saveToGallery:file isVideo:[extension isEqualToString:@"mp4"]];
        return;
    }

    [self end];
    if (self.action == quickLook) [SCIUtils showQuickLookVC:@[file]];
    else [SCIUtils showShareVC:file];
}

- (void)saveToGallery:(NSURL *)file isVideo:(BOOL)isVideo {
    [PHPhotoLibrary requestAuthorizationForAccessLevel:PHAccessLevelAddOnly handler:^(PHAuthorizationStatus status) {
        if (status != PHAuthorizationStatusAuthorized && status != PHAuthorizationStatusLimited) {
            dispatch_async(dispatch_get_main_queue(), ^{
                SCIRemoveFile(file);
                [self failWithMessage:@"Fotoğraflar izni yok. iOS Ayarlar > Instagram > Fotoğraflar bölümünden izin verin"];
            });
            return;
        }

        [[PHPhotoLibrary sharedPhotoLibrary] performChanges:^{
            // Adding the file itself (not an image object) keeps GIFs animated and photos unmodified
            [[PHAssetCreationRequest creationRequestForAsset] addResourceWithType:isVideo ? PHAssetResourceTypeVideo : PHAssetResourceTypePhoto
                                                                          fileURL:file
                                                                          options:nil];
        } completionHandler:^(BOOL success, NSError *error) {
            dispatch_async(dispatch_get_main_queue(), ^{
                if (!success) {
                    // Don't lose the download, it can still be saved to Files or opened in another app
                    NSLog(@"[SCInsta] Download: Saving to Photos failed: %@", error);
                    [self end];
                    [SCIUtils showToastForDuration:3 title:@"Fotoğraflar bu dosyayı kabul etmedi"];
                    [SCIUtils showShareVC:file];
                    return;
                }

                SCIRemoveFile(file);
                [self end];

                JGProgressHUD *hud = [[JGProgressHUD alloc] init];
                hud.textLabel.text = @"Galeriye kaydedildi";
                if (self.usedFallback && !self.needsAnimation) hud.detailTextLabel.text = @"Seçilen kalite alınamadı, standart kalite kaydedildi";
                hud.indicatorView = [[JGProgressHUDSuccessIndicatorView alloc] init];
                [hud showInView:topMostController().view];
                [hud dismissAfterDelay:1.5];
            });
        }];
    }];
}

@end
