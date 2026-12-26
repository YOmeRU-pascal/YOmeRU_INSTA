#import "../../InstagramHeaders.h"
#import "../../Utils.h"
#import "../../Downloader/Download.h"

static IGCommentModel *SCICommentAtIndexPath(id controller, NSIndexPath *indexPath) {
    // Same lookup Instagram uses to build this menu
    id adapter = [SCIUtils getIvarForObj:controller name:"_listAdapter"];
    if (![adapter respondsToSelector:@selector(sectionControllerForSection:)]) return nil;

    NSArray *viewModels = SCISafeGet([(IGListAdapter *)adapter sectionControllerForSection:indexPath.section], @"viewModels");
    if (![viewModels isKindOfClass:[NSArray class]] || indexPath.row >= (NSInteger)viewModels.count) return nil;

    id comment = viewModels[indexPath.row];
    return [comment isKindOfClass:%c(IGCommentModel)] ? comment : nil;
}

// Largest version of the photo attached to a comment
static NSURL *SCICommentPhotoURL(id commentDict) {
    for (NSString *key in @[@"mediaCommentInfo", @"mediaInfo"]) {
        id versions = SCISafeGet(SCISafeGet(SCISafeGet(commentDict, key), @"media"), @"imageVersions2");
        NSArray *candidates = SCISafeGet(versions, @"candidates");
        if (![candidates isKindOfClass:[NSArray class]]) continue;

        NSURL *best = nil;
        double bestArea = -1;
        for (id candidate in candidates) {
            NSURL *url = SCISafeURL(candidate, @"urlString");
            double area = [SCISafeGet(candidate, @"width") doubleValue] * [SCISafeGet(candidate, @"height") doubleValue];
            if (url && area > bestArea) {
                best = url;
                bestArea = area;
            }
        }
        if (best) return best;
    }

    return nil;
}

static NSArray<UIMenuElement *> *SCICommentActions(IGCommentModel *comment) {
    NSMutableArray<UIMenuElement *> *actions = [NSMutableArray array];

    // Read everything now, the comment may change while the menu is open
    NSString *text = SCISafeGet(comment, @"text");
    if ([SCIUtils getBoolPref:@"copy_comment"] && [text isKindOfClass:[NSString class]] && text.length) {
        text = [text copy];
        [actions addObject:[UIAction actionWithTitle:@"Yorumu Kopyala" image:[UIImage systemImageNamed:@"doc.on.doc"] identifier:nil handler:^(UIAction *action) {
            [UIPasteboard generalPasteboard].string = text;

            JGProgressHUD *HUD = [[JGProgressHUD alloc] init];
            HUD.textLabel.text = @"Yorum panoya kopyalandı";
            HUD.indicatorView = [[JGProgressHUDSuccessIndicatorView alloc] init];
            [HUD showInView:topMostController().view];
            [HUD dismissAfterDelay:1.5];
        }]];
    }

    if ([SCIUtils getBoolPref:@"dw_comment_media"]) {
        id commentDict = SCISafeGet(comment, @"apiCommentDict");
        UIImage *icon = [UIImage systemImageNamed:@"arrow.down.to.line"];

        id gif = SCISafeGet(SCISafeGet(SCISafeGet(commentDict, @"giphyMediaInfo"), @"images"), @"fixedHeight");
        NSURL *gifURL = SCISafeURL(gif, @"urlString") ?: SCISafeURL(gif, @"webp");
        NSURL *gifVideoURL = SCISafeURL(gif, @"mp4");
        if (gifURL || gifVideoURL) {
            [actions addObject:[UIAction actionWithTitle:@"GIF'i İndir" image:icon identifier:nil handler:^(UIAction *action) {
                [SCIDownloadDelegate downloadGIFWithURL:gifURL videoURL:gifVideoURL];
            }]];
        }

        NSURL *photoURL = SCICommentPhotoURL(commentDict);
        if (photoURL) {
            [actions addObject:[UIAction actionWithTitle:@"Fotoğrafı İndir" image:icon identifier:nil handler:^(UIAction *action) {
                [SCIDownloadDelegate downloadPhotoWithURL:photoURL];
            }]];
        }
    }

    return actions;
}

// Comments of posts and reels
%hook IGCommentThreadViewController
- (id)collectionView:(id)collectionView contextMenuConfigurationForItemAtIndexPath:(NSIndexPath *)indexPath point:(CGPoint)point {
    UIContextMenuConfiguration *configuration = %orig;

    // "actionProvider" is private. Without it leave Instagram's menu as it is
    if (![configuration respondsToSelector:@selector(actionProvider)] || ![configuration respondsToSelector:@selector(setActionProvider:)]) return configuration;

    UIContextMenuActionProvider original = [configuration actionProvider];
    if (!original) return configuration;

    NSArray<UIMenuElement *> *actions = SCICommentActions(SCICommentAtIndexPath(self, indexPath));
    if (!actions.count) return configuration;

    [configuration setActionProvider:^UIMenu *(NSArray<UIMenuElement *> *suggestedActions) {
        UIMenu *menu = original(suggestedActions);
        if (!menu) return [UIMenu menuWithTitle:@"" children:actions];

        return [menu menuByReplacingChildren:[menu.children arrayByAddingObjectsFromArray:actions]];
    }];

    return configuration;
}
%end
