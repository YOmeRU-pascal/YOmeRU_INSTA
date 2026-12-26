#import "../../InstagramHeaders.h"
#import "../../Utils.h"

// Seen button (in DMs)
// - Enables no seen for messages

static NSHashTable<UIView *> *seenButtons; // Main thread only, like the next one
static NSHashTable<UIView *> *threadTitles;

// Instagram sizes the title from the screen width and doesn't know about our button: keep them apart
static void SCIFitTitle(UIView *title) {
    if (!title.window || !title.superview) return;

    for (UIView *button in seenButtons) {
        // While switching screens, the previous one still has its own button in the window
        if (button.window != title.window) continue;
        if (![[SCIUtils nearestViewControllerForView:button] isKindOfClass:objc_getClass("IGDirectThreadViewController")]) continue;

        CGRect buttonFrame = [button convertRect:button.bounds toView:title.superview];
        CGRect frame = title.frame;
        CGFloat width = CGRectGetMinX(buttonFrame) - 6 - frame.origin.x;

        if (width < 80 || width >= frame.size.width - 0.5) continue;
        if (CGRectGetMaxY(buttonFrame) < frame.origin.y || buttonFrame.origin.y > CGRectGetMaxY(frame)) continue;

        frame.size.width = width;
        title.frame = frame;
    }
}

%hook IGTallNavigationBarView
- (void)setRightBarButtonItems:(NSArray <UIBarButtonItem *> *)items {
    NSMutableArray *new_items = [[items filteredArrayUsingPredicate:
        [NSPredicate predicateWithBlock:^BOOL(UIView *value, NSDictionary *_) {
            if ([SCIUtils getBoolPref:@"hide_reels_blend"]) {
                return ![value.accessibilityIdentifier isEqualToString:@"blend-button"];
            }

            return true;
        }]
    ] mutableCopy];

    // Messages seen
    if ([SCIUtils getBoolPref:@"remove_lastseen"]) {
        UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
        UIImageSymbolConfiguration *config = [UIImageSymbolConfiguration configurationWithPointSize:17 weight:UIImageSymbolWeightRegular];
        [button setImage:[UIImage systemImageNamed:@"checkmark.message" withConfiguration:config] forState:UIControlStateNormal];
        [button addTarget:self action:@selector(seenButtonHandler:) forControlEvents:UIControlEventTouchUpInside];
        button.accessibilityLabel = @"Mesajları görüldü olarak işaretle";
        button.frame = CGRectMake(0, 0, 30, 44);
        [button.widthAnchor constraintEqualToConstant:30].active = YES;
        [button.heightAnchor constraintEqualToConstant:44].active = YES;

        if (!seenButtons) seenButtons = [NSHashTable weakObjectsHashTable];
        [seenButtons addObject:button];

        // iOS 26: leave the size of the capsule around Instagram's own buttons alone
        UIBarButtonItem *seenButton = [[UIBarButtonItem alloc] initWithCustomView:button];
        if ([seenButton respondsToSelector:NSSelectorFromString(@"setHidesSharedBackground:")]) {
            [seenButton setValue:@YES forKey:@"hidesSharedBackground"];
        }

        [new_items addObject:seenButton];
    }

    %orig([new_items copy]);
}

- (void)layoutSubviews {
    %orig;

    // The buttons are placed after this
    dispatch_async(dispatch_get_main_queue(), ^{
        for (UIView *title in threadTitles.allObjects) SCIFitTitle(title);
    });
}

// Messages seen button
%new - (void)seenButtonHandler:(id)sender {
    UIViewController *nearestVC = [SCIUtils nearestViewControllerForView:self];
    if ([nearestVC isKindOfClass:%c(IGDirectThreadViewController)]) {
        IGDirectThreadViewFeatureManager *featureManager = [SCIUtils getIvarForObj:nearestVC name:"_featureManager"];
        if (![featureManager respondsToSelector:@selector(markLastMessageAsSeen)]) {
            [SCIUtils showErrorHUDWithDescription:@"Mesajlar görüldü olarak işaretlenemedi"];

            return;
        }

        [featureManager markLastMessageAsSeen];

        [SCIUtils showToastForDuration:2.5 title:@"Mesajlar görüldü olarak işaretlendi"];
    }
}
%end

%hook IGDirectLeftAlignedTitleView
- (void)layoutSubviews {
    if (!threadTitles) threadTitles = [NSHashTable weakObjectsHashTable];
    [threadTitles addObject:(UIView *)self];
    SCIFitTitle((UIView *)self);

    %orig;
}
%end

// Messages seen logic
%hook IGDirectThreadViewListAdapterDataSource
- (BOOL)shouldUpdateLastSeenMessage {
    if ([SCIUtils getBoolPref:@"remove_lastseen"]) {
        return false;
    }
    
    return %orig;
}
%end

// DM visual messages: never marked as viewed while unlimited replay is on
%hook IGDirectVisualMessageViewerEventHandler
- (void)visualMessageViewerController:(id)arg1 didBeginPlaybackForVisualMessage:(id)arg2 atIndex:(NSInteger)arg3 {
    if (![SCIUtils getBoolPref:@"unlimited_replay"]) {
        %orig;
    }
}
- (void)visualMessageViewerController:(id)arg1 didEndPlaybackForVisualMessage:(id)arg2 atIndex:(NSInteger)arg3 mediaCurrentTime:(CGFloat)arg4 forNavType:(NSInteger)arg5 {
    if (![SCIUtils getBoolPref:@"unlimited_replay"]) {
        %orig;
    }
}
%end

// Moved to Swift, registered under mangled names (Instagram v460)
%ctor {
    %init(
        IGDirectThreadViewListAdapterDataSource = objc_getClass("_TtC39IGDirectThreadViewListAdapterDataSource39IGDirectThreadViewListAdapterDataSource")
    );
}
