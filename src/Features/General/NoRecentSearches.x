#import "../../Utils.h"
#import "../../InstagramHeaders.h"

// Disable logging of searches at server-side
%hook IGSearchEntityRouter
- (id)initWithUserSession:(id)arg1 analyticsModule:(id)arg2 shouldAddToRecents:(BOOL)shouldAddToRecents {
    if ([SCIUtils getBoolPref:@"no_recent_searches"]) {
        NSLog(@"[SCInsta] Disabling recent searches");

        shouldAddToRecents = false;
    }
    
    return %orig(arg1, arg2, shouldAddToRecents);
}
%end

// Most in-app search bars
%hook IGRecentSearchStore
- (BOOL)addItem:(id)arg1 {
    if ([SCIUtils getBoolPref:@"no_recent_searches"]) {
        NSLog(@"[SCInsta] Disabling recent searches");

        return NO;
    }

    return %orig;
}
%end

// Recent dm message recipients search bar
%hook IGDirectRecipientRecentSearchStorage
- (id)initWithDiskManager:(id)arg1 directRepo:(id)arg2 launcherSet:(id)arg3 {
    if ([SCIUtils getBoolPref:@"no_recent_searches"]) {
        NSLog(@"[SCInsta] Disabling recent searches");

        return nil;
    }

    return %orig;
}
%end

// Moved to Swift, registered under mangled names (Instagram v460)
%ctor {
    %init(
        IGSearchEntityRouter = objc_getClass("_TtC20IGSearchEntityRouter20IGSearchEntityRouter"),
        IGRecentSearchStore = objc_getClass("_TtC19IGRecentSearchStore19IGRecentSearchStore")
    );
}
