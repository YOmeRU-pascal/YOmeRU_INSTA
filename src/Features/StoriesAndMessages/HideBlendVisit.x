#import "../../InstagramHeaders.h"
#import "../../Utils.h"

// Opening a Blend sends this mutation, which posts "... visited the blend" in the chat.
// The videos are loaded by other requests

static void SCIFailBlendVisit(void (^failure)(NSError *), dispatch_queue_t queue) {
    if (!failure) return;

    // The caller awaits an answer, so it always has to get one
    dispatch_async(queue ?: dispatch_get_main_queue(), ^{
        failure([SCIUtils errorWithDescription:@"Blend ziyareti gizlendi"]);
    });
}

%hook UpdateBlendLastVisitedTimeMutationBuilder
- (id)handleFiniteWithService:(id)service updateCallback:(id)update failureCallback:(void (^)(NSError *))failure callbackQueue:(dispatch_queue_t)queue {
    if (![SCIUtils getBoolPref:@"hide_blend_visit"]) return %orig;

    SCIFailBlendVisit(failure, queue);
    return nil;
}
- (id)handleWithService:(id)service updateCallback:(id)update failureCallback:(void (^)(NSError *))failure callbackQueue:(dispatch_queue_t)queue {
    if (![SCIUtils getBoolPref:@"hide_blend_visit"]) return %orig;

    SCIFailBlendVisit(failure, queue);
    return nil;
}
%end
