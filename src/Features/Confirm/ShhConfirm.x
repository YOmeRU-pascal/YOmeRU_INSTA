#import "../../Utils.h"

%hook IGDirectThreadViewBottomSwipeFeatureController
- (void)swipeableScrollManagerDidEndDraggingAboveSwipeThreshold:(id)arg1 {
    if ([SCIUtils getBoolPref:@"shh_mode_confirm"]) {
        NSLog(@"[SCInsta] Confirm shh mode triggered");

        [SCIUtils showConfirmation:^(void) { %orig; }];
    } else {
        return %orig;
    }
}
%end

%hook IGDirectThreadViewMessageListFeatureController
- (void)messageListViewControllerDidToggleShhMode:(id)arg1 {
    if ([SCIUtils getBoolPref:@"shh_mode_confirm"]) {
        NSLog(@"[SCInsta] Confirm shh mode triggered");

        [SCIUtils showConfirmation:^(void) { %orig; }];
    } else {
        return %orig;
    }
}
%end

// Moved to Swift, registered under mangled names (Instagram v460)
%ctor {
    %init(
        IGDirectThreadViewBottomSwipeFeatureController = objc_getClass("_TtC46IGDirectThreadViewBottomSwipeFeatureController46IGDirectThreadViewBottomSwipeFeatureController"),
        IGDirectThreadViewMessageListFeatureController = objc_getClass("_TtC46IGDirectThreadViewMessageListFeatureController46IGDirectThreadViewMessageListFeatureController")
    );
}
