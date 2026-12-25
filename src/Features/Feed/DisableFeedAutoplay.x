#import "../../Utils.h"

// Demangled name: IGFeedPlayback.IGFeedPlaybackStrategy
%hook _TtC14IGFeedPlayback22IGFeedPlaybackStrategy
- (id)initWithShouldDisableAutoplay:(_Bool)autoplay shouldClearStaleReservation:(_Bool)arg2 {
    return %orig([SCIUtils getBoolPref:@"disable_feed_autoplay"] ? true : autoplay, arg2);
}
- (id)initWithShouldDisableAutoplay:(_Bool)autoplay shouldClearStaleReservation:(_Bool)arg2 blocksAutomaticPlayback:(id)arg3 {
    return %orig([SCIUtils getBoolPref:@"disable_feed_autoplay"] ? true : autoplay, arg2, arg3);
}
- (id)initWithShouldDisableAutoplay:(_Bool)autoplay shouldClearStaleReservation:(_Bool)arg2 shouldBypassDisabledAutoplayForVoiceover:(_Bool)arg3 {
    return %orig([SCIUtils getBoolPref:@"disable_feed_autoplay"] ? true : autoplay, arg2, arg3);
}
- (id)initWithShouldDisableAutoplay:(_Bool)autoplay shouldClearStaleReservation:(_Bool)arg2 shouldBypassDisabledAutoplayForVoiceover:(_Bool)arg3 shouldOverrideDefaultThresholds:(_Bool)arg4 mobileConfig:(id)arg5 blocksAutomaticPlayback:(id)arg6 {
    return %orig([SCIUtils getBoolPref:@"disable_feed_autoplay"] ? true : autoplay, arg2, arg3, arg4, arg5, arg6);
}
%end