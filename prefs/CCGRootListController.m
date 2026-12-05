// CCGrid+ panel in Settings.

#import <UIKit/UIKit.h>
#import <Preferences/PSListController.h>
#import <Preferences/PSSpecifier.h>
#import <rootless.h>
#import <spawn.h>

static NSString *const kDomain = @"com.mellamocarl.ccgridplus";
static NSString *const kPrefsChanged = @"com.mellamocarl.ccgridplus/prefs";

@interface PSSpecifier (CCGValues)
- (void)setValues:(NSArray *)values titles:(NSArray *)titles;
@end

@interface CCGRootListController : PSListController
@end

@implementation CCGRootListController

- (PSSpecifier *)switchNamed:(NSString *)name key:(NSString *)key default:(BOOL)defaultValue {
    PSSpecifier *s = [PSSpecifier preferenceSpecifierNamed:name target:self
        set:@selector(setPreferenceValue:specifier:) get:@selector(readPreferenceValue:)
        detail:nil cell:PSSwitchCell edit:nil];
    [s setProperty:key forKey:@"key"];
    [s setProperty:kDomain forKey:@"defaults"];
    [s setProperty:@(defaultValue) forKey:@"default"];
    [s setProperty:kPrefsChanged forKey:@"PostNotification"];
    return s;
}

- (PSSpecifier *)segmentNamed:(NSString *)name key:(NSString *)key values:(NSArray *)values default:(NSNumber *)defaultValue {
    PSSpecifier *s = [PSSpecifier preferenceSpecifierNamed:name target:self
        set:@selector(setPreferenceValue:specifier:) get:@selector(readPreferenceValue:)
        detail:nil cell:PSSegmentCell edit:nil];
    NSMutableArray *titles = [NSMutableArray array];
    for (NSNumber *v in values) [titles addObject:v.stringValue];
    [s setValues:values titles:titles];
    [s setProperty:key forKey:@"key"];
    [s setProperty:kDomain forKey:@"defaults"];
    [s setProperty:defaultValue forKey:@"default"];
    [s setProperty:kPrefsChanged forKey:@"PostNotification"];
    return s;
}

- (void)respring {
    pid_t pid;
    const char *path = ROOT_PATH("/usr/bin/killall");
    const char *args[] = {"killall", "backboardd", NULL};
    posix_spawn(&pid, path, NULL, NULL, (char *const *)args, NULL);
}

- (PSSpecifier *)groupNamed:(NSString *)name footer:(NSString *)footer {
    PSSpecifier *g = [PSSpecifier groupSpecifierWithName:name];
    if (footer) [g setProperty:footer forKey:@"footerText"];
    return g;
}

- (PSSpecifier *)linkNamed:(NSString *)name url:(NSString *)url {
    PSSpecifier *b = [PSSpecifier preferenceSpecifierNamed:name target:self set:nil get:nil detail:nil cell:PSButtonCell edit:nil];
    b.buttonAction = @selector(openLink:);
    [b setProperty:url forKey:@"url"];
    return b;
}

- (void)openLink:(PSSpecifier *)specifier {
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:[specifier propertyForKey:@"url"]] options:@{} completionHandler:nil];
}

- (NSArray *)specifiers {
    if (!_specifiers) {
        NSMutableArray *specs = [NSMutableArray array];
        [specs addObject:[self groupNamed:nil footer:nil]];
        [specs addObject:[self switchNamed:@"Enabled" key:@"Enabled" default:YES]];

        [specs addObject:[self groupNamed:@"Grid" footer:@"Size of the Control Center grid. If the screen is too small for your choice, CCGrid+ shrinks it to fit. Changes apply after a respring."]];
        [specs addObject:[self segmentNamed:@"Columns" key:@"Columns" values:@[@4, @5, @6] default:@5]];
        [specs addObject:[self segmentNamed:@"Rows" key:@"Rows" values:@[@8, @9, @10] default:@9]];
        PSSpecifier *r = [PSSpecifier preferenceSpecifierNamed:@"Respring" target:self set:nil get:nil detail:nil cell:PSButtonCell edit:nil];
        r.buttonAction = @selector(respring);
        [specs addObject:r];

        [specs addObject:[self groupNamed:@"Layout" footer:@"While CCGrid+ is enabled, the Control Center uses its own saved layout. Your stock 4×8 layout is never touched, so it is still there when you boot without the jailbreak or disable the tweak."]];

        [specs addObject:[self groupNamed:@"Contact" footer:@"CCGrid+ by MeLlamoCarl. Licensed under MIT."]];
        [specs addObject:[self linkNamed:@"X (@mellamocarl69)" url:@"https://x.com/mellamocarl69"]];
        [specs addObject:[self linkNamed:@"GitHub (MeLlamoCarl)" url:@"https://github.com/MeLlamoCarl"]];
        _specifiers = specs;
    }
    return _specifiers;
}

@end
