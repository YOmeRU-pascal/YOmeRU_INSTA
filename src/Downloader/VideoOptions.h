#import <Foundation/Foundation.h>

// One downloadable quality of a video
@interface SCIVideoOption : NSObject

@property (nonatomic, strong) NSURL *videoURL;
@property (nonatomic, strong) NSURL *audioURL; // Only for DASH, where the audio is a separate file
@property (nonatomic) NSInteger quality;       // Short edge in pixels (1080, 720, ...), 0 if unknown
@property (nonatomic) long long bandwidth;     // Bits per second, 0 if unknown
@property (nonatomic, copy) NSString *codec;   // "H.264", "VP9", ... nil if unknown
@property (nonatomic) BOOL complete;           // Video and sound in a single file

// Whether the Photos app can open it
@property (nonatomic, readonly) BOOL savable;

// "1080p · 2,4 Mbps · H.264"
@property (nonatomic, readonly) NSString *label;

// Every quality, best first. The media that contains the video can have more addresses (optional)
+ (NSArray<SCIVideoOption *> *)optionsForVideo:(id)video media:(id)media;
+ (NSArray<SCIVideoOption *> *)optionsForVersions:(NSArray *)versions manifest:(NSData *)manifest;

// Best option the Photos app can open, or simply the best one if there is none
+ (SCIVideoOption *)highestOptionIn:(NSArray<SCIVideoOption *> *)options;

// The same, but of at most 480p, or the lowest one available
+ (SCIVideoOption *)mediumOptionIn:(NSArray<SCIVideoOption *> *)options;

@end

// Reads a property only if the object has it (Instagram's models change between versions)
#ifdef __cplusplus
extern "C" {
#endif
id SCISafeGet(id obj, NSString *key);
NSURL *SCISafeURL(id obj, NSString *key);
#ifdef __cplusplus
}
#endif
