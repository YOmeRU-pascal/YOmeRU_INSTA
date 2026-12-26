#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>
#import "../../modules/JGProgressHUD/JGProgressHUD.h"

#import "../InstagramHeaders.h"
#import "../Utils.h"

#import "Manager.h"
#import "VideoOptions.h"

// A single download, which keeps itself alive until it ends. Use from the main thread
@interface SCIDownloadDelegate : NSObject <SCIDownloadDelegateProtocol>

typedef NS_ENUM(NSUInteger, DownloadAction) {
    share,
    quickLook,
    gallery
};

// Saves to the gallery or, if that is turned off, opens a preview (photos) or the share menu (videos)
+ (void)downloadPhotoWithURL:(NSURL *)url;
+ (void)downloadVideo:(id)video media:(id)media; // Applies the download quality setting

// Animated comment media. The second address is used if the first one isn't animated
+ (void)downloadGIFWithURL:(NSURL *)url videoURL:(NSURL *)videoURL;

+ (void)previewPhotoWithURL:(NSURL *)url;

@end
