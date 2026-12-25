#import "../../Utils.h"

%hook IGSundialViewerNavigationBarOld
- (void)didMoveToWindow {
    %orig;

    if ([SCIUtils getBoolPref:@"hide_reels_header"]) {
        NSLog(@"[SCInsta] Hiding reels header");

        [self removeFromSuperview];
    }
}
%end

// Moved to Swift, registered under mangled names (Instagram v460)
%ctor {
    %init(
        IGSundialViewerNavigationBarOld = objc_getClass("_TtC33IGSundialViewerNavigationBarSwift28IGSundialViewerNavigationBar")
    );
}
