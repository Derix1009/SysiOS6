#import "S6RootListController.h"
#import <Preferences/PSSpecifier.h>
#import <spawn.h>
#import <unistd.h>

#define S6_PREFS_PATH @"/var/mobile/Library/Preferences/com.derix.sysios6.plist"

@implementation S6RootListController

- (NSArray *)specifiers {
    if (!_specifiers) {
        _specifiers = [self loadSpecifiersFromPlistName:@"Root" target:self];
    }
    return _specifiers;
}

- (void)setPreferenceValue:(id)value specifier:(PSSpecifier *)specifier {
    [super setPreferenceValue:value specifier:specifier];
    NSString *key = [specifier propertyForKey:@"key"];
    if (key.length) {
        NSMutableDictionary *dict = [NSMutableDictionary dictionaryWithContentsOfFile:S6_PREFS_PATH] ?: [NSMutableDictionary dictionary];
        if (value) {
            dict[key] = value;
        } else {
            [dict removeObjectForKey:key];
        }
        [dict writeToFile:S6_PREFS_PATH atomically:YES];
    }
    CFPreferencesAppSynchronize(CFSTR("com.derix.sysios6"));
}

- (void)respring {
    CFPreferencesAppSynchronize(CFSTR("com.derix.sysios6"));
    sync();

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.18 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        pid_t pid;
        if (access("/usr/bin/sbreload", X_OK) == 0) {
            const char *args[] = {"sbreload", NULL};
            posix_spawn(&pid, "/usr/bin/sbreload", NULL, NULL, (char *const *)args, NULL);
        } else if (access("/usr/bin/killall", X_OK) == 0) {
            const char *args[] = {"killall", "-9", "SpringBoard", NULL};
            posix_spawn(&pid, "/usr/bin/killall", NULL, NULL, (char *const *)args, NULL);
        } else if (access("/bin/killall", X_OK) == 0) {
            const char *args[] = {"killall", "-9", "SpringBoard", NULL};
            posix_spawn(&pid, "/bin/killall", NULL, NULL, (char *const *)args, NULL);
        }
    });
}

@end