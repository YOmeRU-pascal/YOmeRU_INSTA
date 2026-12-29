#import "../../InstagramHeaders.h"
#import "../../Utils.h"
#import "../../Downloader/Download.h"

/* * Feed * */

// Download feed images
%hook IGFeedPhotoView
- (void)didMoveToSuperview {
    %orig;

    if ([SCIUtils getBoolPref:@"dw_feed_posts"]) {
        [self addLongPressGestureRecognizer];
    }

    return;
}
%new - (void)addLongPressGestureRecognizer {
    NSLog(@"[SCInsta] Adding feed photo download long press gesture recognizer");

    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(handleLongPress:)];
    longPress.minimumPressDuration = [SCIUtils getDoublePref:@"dw_finger_duration"];
    longPress.numberOfTouchesRequired = [SCIUtils getDoublePref:@"dw_finger_count"];

    [self addGestureRecognizer:longPress];
}
%new - (void)handleLongPress:(UILongPressGestureRecognizer *)sender {
    if (sender.state != UIGestureRecognizerStateBegan) return;

    // Get photo instance
    IGPhoto *photo;

    if ([self.delegate isKindOfClass:%c(IGFeedItemPhotoCell)]) {
        photo = [SCIUtils getIvarForObj:[SCIUtils getIvarForObj:self.delegate name:"_configuration"] name:"_photo"];
    }
    else if ([self.delegate isKindOfClass:%c(_TtC18IGFeedItemPageCell23IGFeedItemPagePhotoCell)]) {
        IGPostItem *pagePhotoPost = [SCIUtils getIvarForObj:self.delegate name:"pagePhotoPost"];

        if ([pagePhotoPost respondsToSelector:@selector(photo)]) photo = pagePhotoPost.photo;
    }

    NSURL *photoUrl = [SCIUtils getPhotoUrl:photo];
    if (!photoUrl) {
        [SCIUtils showErrorHUDWithDescription:@"Gönderideki fotoğrafın adresi alınamadı"];
        
        return;
    }

    [SCIDownloadDelegate downloadPhotoWithURL:photoUrl];
}
%end

// Download feed videos
%hook IGModernFeedVideoCell.IGModernFeedVideoCell
- (void)didMoveToSuperview {
    %orig;

    if ([SCIUtils getBoolPref:@"dw_feed_posts"]) {
        [self addLongPressGestureRecognizer];
    }

    return;
}
%new - (void)addLongPressGestureRecognizer {
    NSLog(@"[SCInsta] Adding feed video download long press gesture recognizer");

    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(handleLongPress:)];
    longPress.minimumPressDuration = [SCIUtils getDoublePref:@"dw_finger_duration"];
    longPress.numberOfTouchesRequired = [SCIUtils getDoublePref:@"dw_finger_count"];

    [self addGestureRecognizer:longPress];
}
%new - (void)handleLongPress:(UILongPressGestureRecognizer *)sender {
    if (sender.state != UIGestureRecognizerStateBegan) return;

    id media = [self mediaCellFeedItem];
    id video = SCISafeGet(media, @"video");
    if (!video) {
        [SCIUtils showErrorHUDWithDescription:@"Gönderideki videonun adresi alınamadı"];

        return;
    }

    [SCIDownloadDelegate downloadVideo:video media:media];
}
%end


/* * Reels * */

// Download reels (photos)
%hook IGSundialViewerPhotoView
- (void)didMoveToSuperview {
    %orig;

    if ([SCIUtils getBoolPref:@"dw_reels"]) {
        [self addLongPressGestureRecognizer];
    }

    return;
}
%new - (void)addLongPressGestureRecognizer {
    NSLog(@"[SCInsta] Adding reels photo download long press gesture recognizer");

    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(handleLongPress:)];
    longPress.minimumPressDuration = [SCIUtils getDoublePref:@"dw_finger_duration"];
    longPress.numberOfTouchesRequired = [SCIUtils getDoublePref:@"dw_finger_count"];

    [self addGestureRecognizer:longPress];
}
%new - (void)handleLongPress:(UILongPressGestureRecognizer *)sender {
    if (sender.state != UIGestureRecognizerStateBegan) return;

    // currentPhoto returns the image view since Instagram v460, the photo itself is only in the ivar
    IGSundialFeedViewController *feedVC = (IGSundialFeedViewController *)[SCIUtils nearestViewControllerForView:self];
    NSURL *photoUrl = [SCIUtils getPhotoUrl:[SCIUtils getIvarForObj:self name:"photo"]]
        ?: [SCIUtils getPhotoUrlForMedia:SCISafeGet(feedVC, @"currentPlaybackMediaAccess")]
        ?: [SCIUtils getPhotoUrl:SCISafeGet(self, @"currentPhoto")];
    if (!photoUrl) {
        [SCIUtils showErrorHUDWithDescription:@"Reels fotoğrafının adresi alınamadı"];

        return;
    }

    [SCIDownloadDelegate downloadPhotoWithURL:photoUrl];
}
%end

// Download reels (videos)
%hook IGSundialViewerVideoCell
- (void)didMoveToSuperview {
    %orig;

    if ([SCIUtils getBoolPref:@"dw_reels"]) {
        [self addLongPressGestureRecognizer];
    }

    return;
}
%new - (void)addLongPressGestureRecognizer {
    NSLog(@"[SCInsta] Adding reels video download long press gesture recognizer");

    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(handleLongPress:)];
    longPress.minimumPressDuration = [SCIUtils getDoublePref:@"dw_finger_duration"];
    longPress.numberOfTouchesRequired = [SCIUtils getDoublePref:@"dw_finger_count"];

    [self addGestureRecognizer:longPress];
}
%new - (void)handleLongPress:(UILongPressGestureRecognizer *)sender {
    if (sender.state != UIGestureRecognizerStateBegan) return;
    
    // The cell no longer exposes its media, ask the reels feed for the one being played
    IGSundialFeedViewController *feedVC = (IGSundialFeedViewController *)[SCIUtils nearestViewControllerForView:self];
    id media = [feedVC respondsToSelector:@selector(currentPlaybackMediaAccess)] ? [feedVC currentPlaybackMediaAccess] : nil;

    id video = SCISafeGet(media, @"video");
    if (!video) {
        [SCIUtils showErrorHUDWithDescription:@"Reels videosunun adresi alınamadı"];

        return;
    }

    [SCIDownloadDelegate downloadVideo:video media:media];
}
%end


/* * Stories * */

// Download story (images)
%hook IGStoryPhotoView
- (void)didMoveToSuperview {
    %orig;

    if ([SCIUtils getBoolPref:@"dw_story"]) {
        [self addLongPressGestureRecognizer];
    }

    return;
}
%new - (void)addLongPressGestureRecognizer {
    NSLog(@"[SCInsta] Adding story photo download long press gesture recognizer");

    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(handleLongPress:)];
    longPress.minimumPressDuration = [SCIUtils getDoublePref:@"dw_finger_duration"];
    longPress.numberOfTouchesRequired = [SCIUtils getDoublePref:@"dw_finger_count"];

    [self addGestureRecognizer:longPress];
}
%new - (void)handleLongPress:(UILongPressGestureRecognizer *)sender {
    if (sender.state != UIGestureRecognizerStateBegan) return;

    NSURL *photoUrl = [SCIUtils getPhotoUrlForMedia:SCISafeGet(self, @"item")];
    if (!photoUrl) {
        [SCIUtils showErrorHUDWithDescription:@"Hikayedeki fotoğrafın adresi alınamadı"];
        
        return;
    }

    [SCIDownloadDelegate downloadPhotoWithURL:photoUrl];
}
%end

// Download story (videos)
%hook IGStoryModernVideoView
- (void)didMoveToSuperview {
    %orig;

    if ([SCIUtils getBoolPref:@"dw_story"]) {
        [self addLongPressGestureRecognizer];
    }

    return;
}
%new - (void)addLongPressGestureRecognizer {
    //NSLog(@"[SCInsta] Adding story video download long press gesture recognizer");

    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(handleLongPress:)];
    longPress.minimumPressDuration = [SCIUtils getDoublePref:@"dw_finger_duration"];
    longPress.numberOfTouchesRequired = [SCIUtils getDoublePref:@"dw_finger_count"];

    [self addGestureRecognizer:longPress];
}
%new - (void)handleLongPress:(UILongPressGestureRecognizer *)sender {
    if (sender.state != UIGestureRecognizerStateBegan) return;

    id media = self.item;
    id video = SCISafeGet(media, @"video");
    if (!video) {
        [SCIUtils showErrorHUDWithDescription:@"Hikayedeki videonun adresi alınamadı"];

        return;
    }

    [SCIDownloadDelegate downloadVideo:video media:media];
}
%end

// Download story (videos, legacy)
%hook IGStoryVideoView
- (void)didMoveToSuperview {
    %orig;

    if ([SCIUtils getBoolPref:@"dw_story"]) {
        [self addLongPressGestureRecognizer];
    }

    return;
}
%new - (void)addLongPressGestureRecognizer {
    //NSLog(@"[SCInsta] Adding story video download long press gesture recognizer");

    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(handleLongPress:)];
    longPress.minimumPressDuration = [SCIUtils getDoublePref:@"dw_finger_duration"];
    longPress.numberOfTouchesRequired = [SCIUtils getDoublePref:@"dw_finger_count"];

    [self addGestureRecognizer:longPress];
}
%new - (void)handleLongPress:(UILongPressGestureRecognizer *)sender {
    if (sender.state != UIGestureRecognizerStateBegan) return;

    id video;
    id media;

    // Direct messages video player
    id parentVC = [SCIUtils nearestViewControllerForView:self];
    if ([parentVC isKindOfClass:%c(IGDirectVisualMessageViewerController)]) {
        id dataSource = [SCIUtils getIvarForObj:parentVC name:"_dataSource"];
        video = SCISafeGet([SCIUtils getIvarForObj:dataSource name:"currentMessage"], @"rawVideo");
    }

    // The caption delegate no longer knows the story item since Instagram v460, the view does
    if (!video) {
        media = SCISafeGet(self, @"item");
        video = SCISafeGet(media, @"video");
    }

    if (!video) {
        [SCIUtils showErrorHUDWithDescription:@"Hikayedeki videonun adresi alınamadı"];

        return;
    }

    [SCIDownloadDelegate downloadVideo:video media:media];
}
%end


/* * Profile pictures * */

%hook IGProfilePictureImageView
- (void)didMoveToSuperview {
    %orig;

    if ([SCIUtils getBoolPref:@"save_profile"]) {
        [self addLongPressGestureRecognizer];
    }

    return;
}
%new - (void)addLongPressGestureRecognizer {
    NSLog(@"[SCInsta] Adding profile picture long press gesture recognizer");

    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(handleLongPress:)];
    [self addGestureRecognizer:longPress];
}
%new - (void)handleLongPress:(UILongPressGestureRecognizer *)sender {
    if (sender.state != UIGestureRecognizerStateBegan) return;

    NSURL *imageUrl = [SCIUtils getPhotoUrl:[SCIUtils getIvarForObj:self name:"_imageView"]];
    if (!imageUrl) return;

    // Download image & preview in quick look
    [SCIDownloadDelegate previewPhotoWithURL:imageUrl];
}
%end

// Moved to Swift, registered under mangled names (Instagram v460)
%ctor {
    %init(
        IGSundialViewerPhotoView = objc_getClass("_TtC32IGSundialViewerMediaDisplayViews24IGSundialViewerPhotoView")
    );
}
