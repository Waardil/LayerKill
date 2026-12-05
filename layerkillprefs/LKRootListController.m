#import "LKRootListController.h"
#import <notify.h>

@implementation LKRootListController

- (NSArray *)specifiers {
    if (!_specifiers) {
        _specifiers = [self loadSpecifiersFromPlistName:@"Root" target:self];
    }
    return _specifiers;
}

- (void)setPreferenceValue:(id)value specifier:(PSSpecifier *)specifier {
    NSString *key = [specifier propertyForKey:@"key"];
    NSUserDefaults *d = [[NSUserDefaults alloc] initWithSuiteName:@"com.wardil.layerkill"];

    // For the comma-separated list fields, store both the raw string and a parsed array.
    if ([key isEqualToString:@"bundleAllowlistRaw"] || [key isEqualToString:@"classBlocklistRaw"]) {
        [d setObject:value forKey:key];
        NSString *targetArrayKey = [key isEqualToString:@"bundleAllowlistRaw"] ? @"bundleAllowlist" : @"classBlocklist";
        NSMutableArray *parsed = [NSMutableArray array];
        for (NSString *raw in [value componentsSeparatedByString:@","]) {
            NSString *trim = [raw stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
            if (trim.length > 0) [parsed addObject:trim];
        }
        [d setObject:parsed forKey:targetArrayKey];
    } else {
        [d setObject:value forKey:key];
    }
    [d synchronize];

    CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(),
                                         CFSTR("com.wardil.layerkill/prefs-changed"),
                                         NULL, NULL, YES);
}

- (id)readPreferenceValue:(PSSpecifier *)specifier {
    NSString *key = [specifier propertyForKey:@"key"];
    NSUserDefaults *d = [[NSUserDefaults alloc] initWithSuiteName:@"com.wardil.layerkill"];
    id v = [d objectForKey:key];
    if (v == nil) v = [specifier propertyForKey:@"default"];
    return v;
}

@end
