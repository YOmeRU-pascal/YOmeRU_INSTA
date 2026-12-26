#import "../../Utils.h"
#import "../../InstagramHeaders.h"
#import "../../Downloader/VideoOptions.h"

#define SCI_KEPT_KEY @"SCInstaKeptMessages"
#define SCI_KEPT_LIMIT 1000

static NSMutableOrderedSet<NSString *> *keptMessages; // Unsent by others, still shown
static NSMutableSet<NSString *> *ownRemovals;         // Being removed by the user of this device
static NSHashTable<UIView *> *messageCells;           // Main thread only
static const void *markKey = &markKey;

// Messages are updated from background threads
static NSObject *SCIKeptLock() {
    static NSObject *lock;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        lock = [[NSObject alloc] init];
        ownRemovals = [NSMutableSet set];
        keptMessages = [NSMutableOrderedSet orderedSetWithArray:[[NSUserDefaults standardUserDefaults] stringArrayForKey:SCI_KEPT_KEY] ?: @[]];
    });
    return lock;
}

static id SCIServerId(id key) {
    return [SCIUtils getIvarForObj:key name:"_messageServerId"] ?: [SCIUtils getIvarForObj:key name:"_serverId"] ?: SCISafeGet(key, @"serverId");
}

static void SCIAllowRemoval(id messageId) {
    if (![messageId isKindOfClass:[NSString class]]) return;

    @synchronized (SCIKeptLock()) {
        [ownRemovals addObject:messageId];
    }
}

static BOOL SCIHasKept() {
    @synchronized (SCIKeptLock()) {
        return keptMessages.count > 0;
    }
}

static BOOL SCIIsKept(NSString *messageId) {
    if (![messageId isKindOfClass:[NSString class]]) return NO;

    @synchronized (SCIKeptLock()) {
        return [keptMessages containsObject:messageId];
    }
}

// Returns NO if the message has to be removed
static BOOL SCIKeepMessage(NSString *messageId) {
    @synchronized (SCIKeptLock()) {
        if ([ownRemovals containsObject:messageId]) return NO;

        [keptMessages addObject:messageId];
        // shortcut: only the last 1000 kept messages are marked, raise the limit if older marks matter
        while (keptMessages.count > SCI_KEPT_LIMIT) [keptMessages removeObjectAtIndex:0];
        [[NSUserDefaults standardUserDefaults] setObject:keptMessages.array forKey:SCI_KEPT_KEY];
    }

    // Nothing changes in the chat, so visible messages have to be told to show the mark
    dispatch_async(dispatch_get_main_queue(), ^{
        for (UIView *cell in messageCells) [cell setNeedsLayout];
    });

    return YES;
}

// Messages unsent by the other side
%hook IGDThreadDeltaUpdateFactory
- (id)removeItemUpdatesForThreadId:(id)threadId itemId:(id)itemId sequenceId:(id)sequenceId {
    if ([SCIUtils getBoolPref:@"keep_deleted_message"] && [itemId isKindOfClass:[NSString class]] && [itemId length] && SCIKeepMessage(itemId)) {
        return @[]; // Same as Instagram's result when there is nothing to remove
    }

    return %orig;
}
%end

// Messages removed on this device: the server sends these back as a removal too
%hook IGDirectMessageOutgoingUpdateRemoveMessagesMutationProcessor
- (id)initWithDirectRepo:(id)repo networker:(id)networker threadId:(id)threadId messageKeys:(id)messageKeys reason:(long long)reason dataProvider:(id)dataProvider {
    if ([messageKeys isKindOfClass:[NSArray class]]) {
        for (id key in messageKeys) {
            SCIAllowRemoval(SCIServerId(key));
        }
    }

    return %orig;
}
%end

%hook IGDirectBatchMessageUpdatePayload
- (id)initWithMessageIds:(id)messageIds threadId:(id)threadId threadIdentifier:(id)threadIdentifier action:(id)action messageClientContexts:(id)contexts updateClientContext:(id)context {
    if ([messageIds isKindOfClass:[NSArray class]]) {
        for (id messageId in messageIds) SCIAllowRemoval(messageId);
    }

    return %orig;
}
%end

// Small mark next to the message
static void SCIUpdateMark(UIView *cell) {
    if (!messageCells) messageCells = [NSHashTable weakObjectsHashTable];
    [messageCells addObject:cell];

    UIImageView *mark = objc_getAssociatedObject(cell, markKey);
    BOOL kept = NO;

    if (SCIHasKept() && [SCIUtils getBoolPref:@"keep_deleted_message"]) {
        // Read the ivar: the "messageCellViewModel" getter crashes while the cell has no message
        id viewModel = [SCIUtils getIvarForObj:cell name:"_viewModel"];
        id metadata = SCISafeGet(SCISafeGet(viewModel, @"messageCellViewModel") ?: viewModel, @"metadata");
        kept = SCIIsKept(SCIServerId(SCISafeGet(metadata, @"key")));
    }

    // Cells are reused for other messages
    if (!kept) {
        mark.hidden = YES;
        return;
    }

    if (!mark) {
        UIImageSymbolConfiguration *config = [UIImageSymbolConfiguration configurationWithPointSize:11 weight:UIImageSymbolWeightSemibold];
        mark = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"trash.slash" withConfiguration:config]];
        mark.contentMode = UIViewContentModeCenter;
        mark.tintColor = [UIColor colorWithRed:1 green:0.42 blue:0.32 alpha:1];
        mark.isAccessibilityElement = YES;
        mark.accessibilityLabel = @"Silinmiş mesaj";
        mark.userInteractionEnabled = NO;
        mark.layer.zPosition = 100; // Reordering the subviews on every layout could cause a layout loop
        [cell addSubview:mark];
        objc_setAssociatedObject(cell, markKey, mark, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }

    UIView *content = SCISafeGet(cell, @"messageContentView");
    CGRect bubble = [content isKindOfClass:[UIView class]] && content.superview ? [content.superview convertRect:content.frame toView:cell] : cell.bounds;

    // Beside the bottom corner of the bubble: on the side with room or, if there is none, inside the corner
    CGSize size = CGSizeMake(16, 16);
    CGFloat x = CGRectGetMaxX(bubble) + 5;
    CGFloat y = CGRectGetMaxY(bubble) - size.height - 2;
    if (x + size.width > cell.bounds.size.width) x = CGRectGetMinX(bubble) - size.width - 5;
    if (x < 0) x = MIN(CGRectGetMaxX(bubble), cell.bounds.size.width) - size.width - 5;

    mark.frame = CGRectMake(x, y, size.width, size.height);
    mark.hidden = NO;
}

%hook IGDirectMessageCell
// Swift subclasses can skip a hooked "layoutSubviews", but UIKit always sends this one
- (void)layoutSublayersOfLayer:(CALayer *)layer {
    %orig;

    UIView *cell = (UIView *)self;
    if (layer == cell.layer) SCIUpdateMark(cell);
}
%end

// Swift class, registered under its mangled name (Instagram v460)
%ctor {
    %init(
        IGDirectMessageCell = objc_getClass("_TtC19IGDirectMessageCell19IGDirectMessageCell")
    );
}
