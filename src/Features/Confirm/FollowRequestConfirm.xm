#import "../../Utils.h"

%hook IGPendingRequestView
- (BOOL)_onApproveButtonTapped {
    if ([SCIUtils getBoolPref:@"follow_request_confirm"]) {
        NSLog(@"[SCInsta] Confirm follow request triggered");

        [SCIUtils showConfirmation:^(void) { %orig; }];

        return YES;
    } else {
        return %orig;
    }
}
- (BOOL)_onIgnoreButtonTapped {
    if ([SCIUtils getBoolPref:@"follow_request_confirm"]) {
        NSLog(@"[SCInsta] Confirm follow request triggered");

        [SCIUtils showConfirmation:^(void) { %orig; }];

        return YES;
    } else {
        return %orig;
    }
}
%end