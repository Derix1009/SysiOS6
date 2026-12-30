#import <AudioToolbox/AudioToolbox.h>
#import <Foundation/Foundation.h>
#import <substrate.h>

#define S6_SOUNDS_DIR @"/Library/Application Support/SysiOS6/Sounds"

static NSDictionary<NSString *, NSString *> *S6GetSoundMap(void) {
    static NSDictionary<NSString *, NSString *> *soundMap = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSMutableDictionary *map = [NSMutableDictionary dictionary];
        NSFileManager *fm = [NSFileManager defaultManager];
        NSDirectoryEnumerator *enumerator = [fm enumeratorAtPath:S6_SOUNDS_DIR];
        NSString *relPath;
        while ((relPath = [enumerator nextObject])) {
            NSString *fullPath = [S6_SOUNDS_DIR stringByAppendingPathComponent:relPath];
            BOOL isDir = NO;
            if ([fm fileExistsAtPath:fullPath isDirectory:&isDir] && !isDir) {
                NSString *key = relPath.lastPathComponent.lowercaseString;
                if (!map[key]) {
                    map[key] = fullPath;
                }
            }
        }
        soundMap = [map copy];
    });
    return soundMap;
}

static OSStatus (*orig_AudioServicesCreateSystemSoundID)(CFURLRef inFileURL, SystemSoundID *outSystemSoundID);

static OSStatus hook_AudioServicesCreateSystemSoundID(CFURLRef inFileURL, SystemSoundID *outSystemSoundID) {
    if (inFileURL) {
        NSURL *url = (__bridge NSURL *)inFileURL;
        NSString *path = url.path;
        if ([path hasPrefix:@"/System/Library/Audio/UISounds/"]) {
            NSString *customPath = S6GetSoundMap()[path.lastPathComponent.lowercaseString];
            if (customPath) {
                NSURL *customURL = [NSURL fileURLWithPath:customPath];
                return orig_AudioServicesCreateSystemSoundID((__bridge CFURLRef)customURL, outSystemSoundID);
            }
        }
    }
    return orig_AudioServicesCreateSystemSoundID(inFileURL, outSystemSoundID);
}

void S6InitSoundHooks(void) {
    S6GetSoundMap();
    MSHookFunction((void *)AudioServicesCreateSystemSoundID,
                   (void *)hook_AudioServicesCreateSystemSoundID,
                   (void **)&orig_AudioServicesCreateSystemSoundID);
}