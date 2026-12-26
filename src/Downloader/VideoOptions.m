#import "VideoOptions.h"

id SCISafeGet(id obj, NSString *key) {
    if ([obj isKindOfClass:[NSDictionary class]]) return [obj objectForKey:key];
    if (![obj respondsToSelector:NSSelectorFromString(key)]) return nil;

    @try {
        return [obj valueForKey:key];
    }
    @catch (NSException *exception) {
        return nil;
    }
}

NSURL *SCISafeURL(id obj, NSString *key) {
    id value = SCISafeGet(obj, key);
    if ([value isKindOfClass:[NSURL class]]) return value;
    if (![value isKindOfClass:[NSString class]] || ![value length]) return nil;

    NSURL *url = [NSURL URLWithString:value];
    return [[url scheme] hasPrefix:@"http"] ? url : nil;
}

static long long SCISafeNumber(id obj, NSString *key) {
    id value = SCISafeGet(obj, key);
    return [value respondsToSelector:@selector(longLongValue)] ? [value longLongValue] : 0;
}

// MARK: - DASH manifest

@interface SCIManifestParser : NSObject <NSXMLParserDelegate>
@property (nonatomic, strong) NSMutableArray<SCIVideoOption *> *videos;
@property (nonatomic, strong) NSURL *audioURL;
@property (nonatomic) long long audioBandwidth;
@property (nonatomic, strong) NSDictionary *set;
@property (nonatomic, strong) NSMutableDictionary *representation;
@property (nonatomic, strong) NSMutableString *text;
@property (nonatomic) BOOL unusable; // Encrypted, or split into many segment files
@end

@implementation SCIManifestParser

- (void)parser:(NSXMLParser *)parser didStartElement:(NSString *)name namespaceURI:(NSString *)uri qualifiedName:(NSString *)qName attributes:(NSDictionary *)attributes {
    if ([name isEqualToString:@"AdaptationSet"]) {
        self.set = attributes;
        self.unusable = NO;
    }
    else if ([name isEqualToString:@"Representation"]) {
        // Attributes missing on the representation are inherited from its set
        self.representation = [NSMutableDictionary dictionaryWithDictionary:self.set];
        [self.representation addEntriesFromDictionary:attributes];
    }
    else if ([name isEqualToString:@"BaseURL"]) {
        self.text = [NSMutableString string];
    }
    else if ([@[@"SegmentTemplate", @"SegmentList", @"ContentProtection"] containsObject:name]) {
        if (self.representation) self.representation[@"unusable"] = @"1";
        else self.unusable = YES;
    }
}

- (void)parser:(NSXMLParser *)parser foundCharacters:(NSString *)string {
    [self.text appendString:string];
}

- (void)parser:(NSXMLParser *)parser didEndElement:(NSString *)name namespaceURI:(NSString *)uri qualifiedName:(NSString *)qName {
    if ([name isEqualToString:@"BaseURL"]) {
        NSString *url = [self.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
        if (url.length) self.representation[@"url"] = url;
        self.text = nil;
    }
    else if ([name isEqualToString:@"Representation"]) {
        [self addRepresentation:self.representation];
        self.representation = nil;
    }
}

- (void)addRepresentation:(NSDictionary *)rep {
    NSURL *url = SCISafeURL(rep, @"url");
    if (!url || self.unusable || rep[@"unusable"]) return;

    NSString *codecs = [rep[@"codecs"] lowercaseString];
    long long bandwidth = [rep[@"bandwidth"] longLongValue];
    NSInteger quality = MIN([rep[@"width"] integerValue], [rep[@"height"] integerValue]) ?: [rep[@"FBQualityLabel"] integerValue];

    if ([codecs hasPrefix:@"mp4a"]) {
        if (bandwidth > self.audioBandwidth || !self.audioURL) {
            self.audioURL = url;
            self.audioBandwidth = bandwidth;
        }
    }
    // Other sound formats and subtitles have no size
    else if (quality > 0) {
        NSString *type = [codecs componentsSeparatedByString:@"."].firstObject;

        SCIVideoOption *option = [[SCIVideoOption alloc] init];
        option.videoURL = url;
        option.quality = quality;
        option.bandwidth = bandwidth;
        option.codec = @{ @"avc1": @"H.264", @"avc3": @"H.264 (avc3)", @"hvc1": @"HEVC", @"hev1": @"HEVC (hev1)", @"vp09": @"VP9", @"vp9": @"VP9", @"av01": @"AV1" }[type ?: @""] ?: type.uppercaseString ?: @"?";
        [self.videos addObject:option];
    }
}

@end

// MARK: - Options

@implementation SCIVideoOption

- (BOOL)savable {
    return self.complete || [@[@"H.264", @"HEVC"] containsObject:self.codec ?: @""];
}

- (NSString *)label {
    NSMutableArray *parts = [NSMutableArray array];
    [parts addObject:self.quality > 0 ? [NSString stringWithFormat:@"%ldp", (long)self.quality] : @"Standart"];

    if (self.bandwidth >= 1000000) {
        NSString *rate = [NSString stringWithFormat:@"%.1f Mbps", self.bandwidth / 1000000.0];
        [parts addObject:[rate stringByReplacingOccurrencesOfString:@"." withString:@","]];
    }
    else if (self.bandwidth > 0) {
        [parts addObject:[NSString stringWithFormat:@"%lld kbps", self.bandwidth / 1000]];
    }

    if (self.codec) [parts addObject:self.codec];

    return [parts componentsJoinedByString:@" · "];
}

+ (NSArray<SCIVideoOption *> *)optionsForVideo:(id)video media:(id)media {
    NSMutableArray *versions = [NSMutableArray array];
    for (id source in @[video ?: @{}, media ?: @{}]) {
        id list = SCISafeGet(source, @"videoVersions");
        if ([list isKindOfClass:[NSArray class]]) [versions addObjectsFromArray:list];
    }

    // The video has its manifest as data, the media has it as text
    NSData *manifest = SCISafeGet(video, @"dashManifestData");
    if (![manifest isKindOfClass:[NSData class]] || !manifest.length) {
        NSString *text = SCISafeGet(media, @"videoDashManifest");
        manifest = [text isKindOfClass:[NSString class]] ? [text dataUsingEncoding:NSUTF8StringEncoding] : nil;
    }

    NSArray *options = [self optionsForVersions:versions manifest:manifest];
    if (options.count) return options;

    // Qualities aren't known, use any address
    id urls = SCISafeGet(video, @"allVideoURLs");
    id url = [urls isKindOfClass:[NSSet class]] ? [urls anyObject] : [urls isKindOfClass:[NSArray class]] ? [urls firstObject] : nil;
    if (![url isKindOfClass:[NSURL class]]) return @[];

    SCIVideoOption *option = [[SCIVideoOption alloc] init];
    option.videoURL = url;
    option.complete = YES;
    return @[option];
}

+ (NSArray<SCIVideoOption *> *)optionsForVersions:(NSArray *)versions manifest:(NSData *)manifest {
    NSMutableArray<SCIVideoOption *> *all = [NSMutableArray array];

    for (id version in versions) {
        SCIVideoOption *option = [[SCIVideoOption alloc] init];
        option.videoURL = SCISafeURL(version, @"urlString") ?: SCISafeURL(version, @"url");
        option.quality = (NSInteger)MIN(SCISafeNumber(version, @"width"), SCISafeNumber(version, @"height"));
        option.bandwidth = SCISafeNumber(version, @"bandwidth");
        option.complete = YES;
        if (option.videoURL) [all addObject:option];
    }

    if (manifest.length) {
        SCIManifestParser *delegate = [[SCIManifestParser alloc] init];
        delegate.videos = [NSMutableArray array];

        NSXMLParser *parser = [[NSXMLParser alloc] initWithData:manifest];
        parser.delegate = delegate;
        parser.shouldProcessNamespaces = YES; // Element names can have a prefix

        if ([parser parse]) {
            for (SCIVideoOption *option in delegate.videos) option.audioURL = delegate.audioURL;
            [all addObjectsFromArray:delegate.videos];
        }
    }

    // Best quality first. For equal qualities prefer files that work everywhere and don't have to be merged
    [all sortUsingComparator:^NSComparisonResult(SCIVideoOption *a, SCIVideoOption *b) {
        if (a.quality != b.quality) return a.quality > b.quality ? NSOrderedAscending : NSOrderedDescending;
        if (a.savable != b.savable) return a.savable ? NSOrderedAscending : NSOrderedDescending;
        if (a.complete != b.complete) return a.complete ? NSOrderedAscending : NSOrderedDescending;
        if (a.bandwidth != b.bandwidth) return a.bandwidth > b.bandwidth ? NSOrderedAscending : NSOrderedDescending;
        return NSOrderedSame;
    }];

    NSMutableArray<SCIVideoOption *> *options = [NSMutableArray array];
    NSMutableSet<NSString *> *labels = [NSMutableSet set];
    for (SCIVideoOption *option in all) {
        // The same file is often listed more than once
        if ([labels containsObject:option.label]) continue;

        [labels addObject:option.label];
        [options addObject:option];
    }

    return options;
}

+ (NSArray<SCIVideoOption *> *)savableOptionsIn:(NSArray<SCIVideoOption *> *)options {
    NSMutableArray<SCIVideoOption *> *savable = [NSMutableArray array];
    for (SCIVideoOption *option in options) {
        if (option.savable) [savable addObject:option];
    }

    return savable.count ? savable : options;
}

+ (SCIVideoOption *)highestOptionIn:(NSArray<SCIVideoOption *> *)options {
    return [self savableOptionsIn:options].firstObject;
}

+ (SCIVideoOption *)mediumOptionIn:(NSArray<SCIVideoOption *> *)options {
    NSArray<SCIVideoOption *> *savable = [self savableOptionsIn:options];
    for (SCIVideoOption *option in savable) {
        if (option.quality > 0 && option.quality <= 480) return option;
    }

    return savable.lastObject;
}

@end
