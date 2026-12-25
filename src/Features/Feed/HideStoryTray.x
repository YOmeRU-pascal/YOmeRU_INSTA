#import "../../Utils.h"
#import "../../InstagramHeaders.h"

// Disable story data source
%hook IGMainStoryTrayDataSource
// Returning nil from a Swift initializer would crash its callers, so empty the tray instead
- (id)allItemsForTrayUsingCachedValue:(BOOL)cached {
    if ([SCIUtils getBoolPref:@"hide_stories_tray"]) {
        NSLog(@"[SCInsta] Hiding story tray");

        return @[];
    }
    
    return %orig;
}
%end

// Moved to Swift, registered under mangled names (Instagram v460)
%ctor {
    %init(
        IGMainStoryTrayDataSource = objc_getClass("_TtC25IGMainStoryTrayDataSource25IGMainStoryTrayDataSource")
    );
}
