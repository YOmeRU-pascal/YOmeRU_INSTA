// macOS: clang -fobjc-arc -framework Foundation -Isrc/Downloader tests/VideoOptionsTest.m src/Downloader/VideoOptions.m -o /tmp/t && /tmp/t
#import "VideoOptions.h"
#include <stdio.h>
#include <stdlib.h>
#define CHECK(c) do{ if(!(c)){ printf("FAIL line %d: %s\n",__LINE__,#c); exit(1);} n++; }while(0)
int main(){ @autoreleasepool { int n=0;
 #define REP(id,codec,bw,w,h,extra) @"<Representation id=\"" id "\" codecs=\"" codec "\" bandwidth=\"" bw "\" width=\"" w "\" height=\"" h "\"><BaseURL>https://x.test/" id ".mp4?a=1&amp;b=2</BaseURL>" extra "</Representation>"
 NSString *m=[@[@"<?xml version=\"1.0\"?><MPD xmlns=\"urn:mpeg:dash:schema:mpd:2011\"><Period><AdaptationSet contentType=\"video\">",
  REP("v1080","avc1.640028","3000000","1080","1920","<SegmentBase indexRange=\"800-900\"><Initialization range=\"0-799\"/></SegmentBase>"),
  REP("v1080lo","hvc1.1.6","1000000","1080","1920",""), REP("vp9","vp09.00.40","9000000","1440","2560",""), REP("av1","av01.0.08M","9000000","1440","2560",""),
  REP("seg","avc1.64","9000000","2160","3840","<SegmentTemplate/>"), REP("v720","avc1.64001f","900000","720","1280",""), REP("v480","avc1.4d","500000","480","854",""), REP("v360","avc1.4d","200000","360","640",""),
  @"</AdaptationSet><AdaptationSet codecs=\"mp4a.40.2\">",
  @"<Representation id=\"a1\" bandwidth=\"64000\"><BaseURL>https://x.test/a64.mp4</BaseURL></Representation><Representation id=\"a2\" bandwidth=\"128000\"><BaseURL>https://x.test/a128.mp4</BaseURL></Representation>",
  @"</AdaptationSet></Period></MPD>"] componentsJoinedByString:@""];
 NSData *d=[m dataUsingEncoding:NSUTF8StringEncoding];
 NSArray *v=@[@{@"urlString":@"https://x.test/p720.mp4",@"width":@720,@"height":@1280,@"bandwidth":@700000},@{@"urlString":@"https://x.test/p720b.mp4",@"width":@720,@"height":@1280,@"bandwidth":@600000},@{@"width":@99,@"height":@99},@{@"urlString":@"file:///etc/x",@"width":@5000,@"height":@5000}];
 NSArray *o=[SCIVideoOption optionsForVersions:v manifest:d];
 NSString *q=[[o valueForKey:@"quality"] componentsJoinedByString:@","];
 printf("options %s\n",[q UTF8String]);
 CHECK([q isEqualToString:@"1440,1440,1080,1080,720,720,720,480,360"]);
 CHECK([[[o objectAtIndex:2] label] isEqualToString:@"1080p · 3,0 Mbps · H.264"] && [[[o objectAtIndex:0] codec] isEqualToString:@"VP9"] && ![[o objectAtIndex:0] savable]);
 CHECK([SCIVideoOption highestOptionIn:o]==[o objectAtIndex:2] && [[SCIVideoOption highestOptionIn:[o subarrayWithRange:NSMakeRange(0,2)]] quality]==1440);
 // Prefixed elements, no size and no sound
 NSData *dash=[@"<d:MPD xmlns:d='urn:mpeg:dash:schema:mpd:2011'><d:Period><d:AdaptationSet><d:Representation codecs='av01.0' bandwidth='640000' FBQualityLabel='540p'><d:BaseURL>https://x.test/n.mp4</d:BaseURL></d:Representation></d:AdaptationSet></d:Period></d:MPD>" dataUsingEncoding:NSUTF8StringEncoding];
 SCIVideoOption *n1=[[SCIVideoOption optionsForVersions:nil manifest:dash] firstObject];
 CHECK([[n1 label] isEqualToString:@"540p · 640 kbps · AV1"] && ![n1 complete] && ![n1 audioURL]);
 // The media's text manifest is used when the video has none
 NSDictionary *media=@{@"videoDashManifest":m,@"videoVersions":v};
 CHECK([[SCIVideoOption optionsForVideo:@{@"videoVersions":v} media:media] count]==9);
 CHECK([[[[o objectAtIndex:2] videoURL] absoluteString] isEqualToString:@"https://x.test/v1080.mp4?a=1&b=2"]);
 CHECK([[[[o objectAtIndex:2] audioURL] absoluteString] isEqualToString:@"https://x.test/a128.mp4"]);
 CHECK([[[[o objectAtIndex:4] videoURL] absoluteString] hasSuffix:@"p720.mp4"] && [[o objectAtIndex:4] complete]);
 CHECK([[SCIVideoOption mediumOptionIn:o] quality]==480);
 CHECK([[SCIVideoOption mediumOptionIn:[SCIVideoOption optionsForVersions:v manifest:nil]] quality]==720);
 CHECK([[SCIVideoOption optionsForVersions:v manifest:[d subdataWithRange:NSMakeRange(0,900)]] count]==2);
 CHECK([[SCIVideoOption optionsForVersions:nil manifest:nil] count]==0);
 CHECK([[SCIVideoOption optionsForVideo:nil media:nil] count]==0);
 CHECK([[SCIVideoOption optionsForVideo:@{@"allVideoURLs":[NSSet setWithObject:[NSURL URLWithString:@"https://x.test/any.mp4"]]} media:nil] count]==1);
 CHECK(SCISafeGet(@"x",@"noSuchKey")==nil);
 printf("OK %d checks\n",n);
}return 0;}
