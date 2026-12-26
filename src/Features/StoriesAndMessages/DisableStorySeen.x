#import "../../Utils.h"
#import "../../InstagramHeaders.h"
#import "../../Downloader/VideoOptions.h"

// Seen receipts of stories
// - Blocks all of them
// - Adds a button that sends the one of the story on screen

@interface NSObject (SCIStorySeen)
+ (NSString *)keyForStoryItem:(id)item inReelWithPK:(NSString *)reelPK;
+ (NSString *)valueForStoryItem:(id)item;
- (id)initWithReelSeenDictionary:(NSDictionary *)seen liveSeenDictionary:(NSDictionary *)liveSeen reelSkippedDictionary:(NSDictionary *)skipped liveSkippedDictionary:(NSDictionary *)liveSkipped containerModule:(NSString *)module pushCategory:(NSString *)category forceSeenIds:(NSArray *)ids;
- (id)initWithUserSessionPK:(NSString *)pk networker:(id)networker;
- (id)initWithUserPK:(NSString *)pk;
- (id)initWithUserSessionPK:(NSString *)pk uploader:(id)uploader fileManager:(id)fileManager uploadInBackgroundTask:(BOOL)background;
- (void)processSeenState:(id)state;
@end

static BOOL creatingUploader; // Main thread only
static const void *manualKey = &manualKey;
static const void *buttonKey = &buttonKey;
static NSMutableSet<NSString *> *sentKeys;

// MARK: - Blocking

%hook IGStorySeenStateUploader
- (id)initWithUserSessionPK:(id)arg1 networker:(id)arg2 {
    if ([SCIUtils getBoolPref:@"no_seen_receipt"] && !([NSThread isMainThread] && creatingUploader)) {
        NSLog(@"[SCInsta] Prevented seen receipt from being sent");

        return nil;
    }
    
    return %orig;
}

- (id)networker {
    if ([SCIUtils getBoolPref:@"no_seen_receipt"] && !objc_getAssociatedObject(self, manualKey)) {
        NSLog(@"[SCInsta] Prevented seen receipt from being sent");

        return nil;
    }
    
    return %orig;
}
%end

// MARK: - Sending one receipt

static NSString *SCISafeString(id obj, NSString *key) {
    id value = SCISafeGet(obj, key);
    return [value isKindOfClass:[NSString class]] && [value length] ? value : nil;
}

// Identifies the story on screen, nil if it has no receipt to send
static NSString *SCIStoryKey(UIView *overlay) {
    id context = SCISafeGet(overlay, @"currentStoryItemContext");
    id item = SCISafeGet(context, @"storyItem");
    id viewModel = SCISafeGet(context, @"viewModel");
    NSString *reelPK = SCISafeString(viewModel, @"reelPK");

    if (!reelPK || !SCISafeString(item, @"mediaID")) return nil;
    if ([SCISafeGet(context, @"isCurrentUserItem") boolValue] || [SCISafeGet(viewModel, @"isArchive") boolValue]) return nil;

    Class stateClass = objc_getClass("IGStorySeenState");
    if (![stateClass respondsToSelector:@selector(keyForStoryItem:inReelWithPK:)]) return nil;

    NSString *key = [stateClass keyForStoryItem:item inReelWithPK:reelPK];
    return [key isKindOfClass:[NSString class]] && key.length ? key : nil;
}

// Instagram's own upload queue, but a separate one: views that were blocked before stay out of it
static id SCIManualStore(id session) {
    static NSMutableDictionary<NSString *, id> *stores;
    if (!stores) stores = [NSMutableDictionary dictionary];

    NSString *pk = SCISafeString(session, @"pk");
    id networker = SCISafeGet(session, @"networker");
    if (!pk || !networker) return nil;
    if (stores[pk]) return stores[pk];

    Class uploaderClass = objc_getClass("IGStorySeenStateUploader");
    Class fileManagerClass = objc_getClass("IGStorySeenStateFileManager");
    Class storeClass = objc_getClass("_TtC26IGStoryPendingSeenStateKit28IGStoryPendingSeenStateStore");
    if (![uploaderClass instancesRespondToSelector:@selector(initWithUserSessionPK:networker:)]
        || ![fileManagerClass instancesRespondToSelector:@selector(initWithUserPK:)]
        || ![storeClass instancesRespondToSelector:@selector(initWithUserSessionPK:uploader:fileManager:uploadInBackgroundTask:)]
        || ![storeClass instancesRespondToSelector:@selector(processSeenState:)]) return nil;

    creatingUploader = YES;
    id uploader = [[uploaderClass alloc] initWithUserSessionPK:pk networker:networker];
    creatingUploader = NO;
    if (!uploader) return nil;
    objc_setAssociatedObject(uploader, manualKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);

    // The queue starts with what its folder contains, so it needs its own folder
    id fileManager = [[fileManagerClass alloc] initWithUserPK:[pk stringByAppendingString:@"_manual"]];
    if (!fileManager) return nil;

    id store = [[storeClass alloc] initWithUserSessionPK:pk uploader:uploader fileManager:fileManager uploadInBackgroundTask:NO];
    if (store) stores[pk] = store;
    return store;
}

static BOOL SCISendSeen(UIView *overlay, NSString *key) {
    id context = SCISafeGet(overlay, @"currentStoryItemContext");
    id sectionContext = SCISafeGet(context, @"sectionContext");
    id store = SCIManualStore(SCISafeGet(sectionContext, @"userSession") ?: SCISafeGet(overlay, @"userSession"));

    Class stateClass = objc_getClass("IGStorySeenState");
    if (!store
        || ![stateClass respondsToSelector:@selector(valueForStoryItem:)]
        || ![stateClass instancesRespondToSelector:@selector(initWithReelSeenDictionary:liveSeenDictionary:reelSkippedDictionary:liveSkippedDictionary:containerModule:pushCategory:forceSeenIds:)]) return NO;

    NSString *value = [stateClass valueForStoryItem:SCISafeGet(context, @"storyItem")];
    if (![value isKindOfClass:[NSString class]] || !value.length) return NO;

    // Where the viewer was opened from
    id pending = SCISafeGet(SCISafeGet(SCISafeGet(sectionContext, @"viewerContext"), @"pendingSeenStateController"), @"pendingSeenState");

    id state = [[stateClass alloc] initWithReelSeenDictionary:@{ key: @[value] }
                                           liveSeenDictionary:@{}
                                        reelSkippedDictionary:@{}
                                        liveSkippedDictionary:@{}
                                              containerModule:SCISafeString(pending, @"containerModule")
                                                 pushCategory:SCISafeString(pending, @"pushCategory")
                                                 forceSeenIds:@[]];
    if (!state) return NO;

    [store processSeenState:state];
    return YES;
}

// MARK: - Button

static void SCIUpdateSeenButton(UIView *overlay) {
    UIButton *button = objc_getAssociatedObject(overlay, buttonKey);
    NSString *key = [SCIUtils getBoolPref:@"no_seen_receipt"] ? SCIStoryKey(overlay) : nil;
    if (!key) {
        button.hidden = YES;
        return;
    }

    if (!button) {
        button = [UIButton buttonWithType:UIButtonTypeSystem];
        button.tintColor = [UIColor whiteColor];
        button.backgroundColor = [UIColor colorWithWhite:0 alpha:0.3];
        button.layer.cornerRadius = 20;
        button.layer.zPosition = 100;
        [button addTarget:overlay action:@selector(sciSeenButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
        [overlay addSubview:button];
        objc_setAssociatedObject(overlay, buttonKey, button, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }

    BOOL sent = [sentKeys containsObject:key];
    UIImageSymbolConfiguration *config = [UIImageSymbolConfiguration configurationWithPointSize:17 weight:UIImageSymbolWeightMedium];
    [button setImage:[UIImage systemImageNamed:sent ? @"eye.fill" : @"eye" withConfiguration:config] forState:UIControlStateNormal];
    button.accessibilityLabel = sent ? @"Görüldü atıldı" : @"Görüldü at";
    button.hidden = NO;

    // Under the close button, away from the reply bar and the progress bar
    UIView *header = SCISafeGet(overlay, @"headerView");
    CGFloat top = overlay.safeAreaInsets.top + 60;
    if ([header isKindOfClass:[UIView class]] && header.superview) top = CGRectGetMaxY([header.superview convertRect:header.frame toView:overlay]) + 6;

    // Instagram's header can be as tall as the screen
    top = MIN(top, overlay.safeAreaInsets.top + 110);
    button.frame = CGRectMake(overlay.bounds.size.width - 40 - 12, top, 40, 40);
}

%hook IGStoryFullscreenOverlayView
- (void)layoutSubviews {
    %orig;
    SCIUpdateSeenButton((UIView *)self);
}

// Hidden together with the rest while the story is held
- (void)setChromeHidden:(BOOL)hidden {
    %orig;
    [objc_getAssociatedObject(self, buttonKey) setAlpha:hidden ? 0 : 1];
}
- (void)setHeaderChromeHidden:(BOOL)hidden {
    %orig;
    [objc_getAssociatedObject(self, buttonKey) setAlpha:hidden ? 0 : 1];
}

// Views that Instagram adds later must not cover the button
- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event {
    UIView *button = objc_getAssociatedObject(self, buttonKey);
    if (button && !button.hidden && button.alpha > 0.01 && CGRectContainsPoint(button.frame, point)) return button;

    return %orig;
}

// A tap on the button must not skip to another story
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)recognizer shouldReceiveTouch:(UITouch *)touch {
    UIView *button = objc_getAssociatedObject(self, buttonKey);
    if (button && [touch.view isDescendantOfView:button]) return NO;

    return %orig;
}

%new - (void)sciSeenButtonTapped:(UIButton *)sender {
    UIView *overlay = (UIView *)self;
    NSString *key = SCIStoryKey(overlay);
    if (!key || [sentKeys containsObject:key]) return;

    if (!SCISendSeen(overlay, key)) {
        [SCIUtils showErrorHUDWithDescription:@"Görüldü atılamadı"];
        return;
    }

    if (!sentKeys) sentKeys = [NSMutableSet set];
    [sentKeys addObject:key];
    SCIUpdateSeenButton(overlay);

    [SCIUtils showToastForDuration:1.5 title:@"Görüldü atıldı"];
}
%end

// The next story of the same person reuses the overlay, but always gets a new header
%hook IGStoryFullscreenHeaderView
- (void)configureWithViewModel:(id)viewModel attributionViews:(id)views userSession:(id)session module:(id)module followController:(id)controller {
    %orig;

    __weak UIView *header = (UIView *)self;
    dispatch_async(dispatch_get_main_queue(), ^{
        UIView *view = header;
        while (view && ![view isKindOfClass:%c(IGStoryFullscreenOverlayView)]) view = view.superview;
        if (view) SCIUpdateSeenButton(view);
    });
}
%end
