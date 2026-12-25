#import "../../Utils.h"
#import "../../InstagramHeaders.h"

%hook IGDSSegmentedPillBarView
- (void)didMoveToWindow {
    %orig;

    if ([[self delegate] isKindOfClass:%c(_TtC15IGGenericSearch39IGSearchTypeaheadSearchBarContainerView)]) {
        if ([SCIUtils getBoolPref:@"hide_trending_searches"]) {
            NSLog(@"[SCInsta] Hiding trending searches");

            [self removeFromSuperview];
        }
    }
}
%end