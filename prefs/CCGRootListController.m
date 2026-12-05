// CCGrid+ panel in Settings.

#import <UIKit/UIKit.h>
#import <Preferences/PSListController.h>
#import <Preferences/PSSpecifier.h>

static NSString *const kDomain = @"com.mellamocarl.ccgridplus";
static NSString *const kPrefsChanged = @"com.mellamocarl.ccgridplus/prefs";

#define SBSRelaunchActionOptionsFadeToBlack 4

@interface SBSRelaunchAction : NSObject
+ (instancetype)actionWithReason:(NSString *)reason options:(NSUInteger)options targetURL:(NSURL *)url;
@end

@interface FBSSystemService : NSObject
+ (instancetype)sharedService;
- (void)sendActions:(NSSet *)actions withResult:(id)result;
@end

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

// Same respring Settings-friendly tweaks use: SpringBoard relaunches through FrontBoard without
// locking the device, then reopens this page in Settings.
// Write every change straight to CFPreferences so SpringBoard reads it after the respring.
- (void)setPreferenceValue:(id)value specifier:(PSSpecifier *)specifier {
    [super setPreferenceValue:value specifier:specifier];
    NSString *key = [specifier propertyForKey:@"key"];
    if (!key) return;
    CFPreferencesSetAppValue((__bridge CFStringRef)key, (__bridge CFPropertyListRef)value, (__bridge CFStringRef)kDomain);
    CFPreferencesAppSynchronize((__bridge CFStringRef)kDomain);
    CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(), (__bridge CFStringRef)kPrefsChanged, NULL, NULL, YES);
}

- (id)readPreferenceValue:(PSSpecifier *)specifier {
    NSString *key = [specifier propertyForKey:@"key"];
    CFPreferencesAppSynchronize((__bridge CFStringRef)kDomain);
    id value = key ? CFBridgingRelease(CFPreferencesCopyAppValue((__bridge CFStringRef)key, (__bridge CFStringRef)kDomain)) : nil;
    return value ?: [specifier propertyForKey:@"default"];
}

// Largest grid that fits this device, measured by the tweak in SpringBoard.
- (NSUInteger)limit:(NSString *)key fallback:(NSUInteger)fallback {
    CFPreferencesAppSynchronize((__bridge CFStringRef)kDomain);
    id value = CFBridgingRelease(CFPreferencesCopyAppValue((__bridge CFStringRef)key, (__bridge CFStringRef)kDomain));
    return value ? [value unsignedIntegerValue] : fallback;
}

- (NSArray *)rangeFrom:(NSUInteger)from to:(NSUInteger)to {
    NSMutableArray *values = [NSMutableArray array];
    for (NSUInteger v = from; v <= MAX(from, to); v++) [values addObject:@(v)];
    return values;
}

- (void)respring {
    Class actionClass = NSClassFromString(@"SBSRelaunchAction");
    Class serviceClass = NSClassFromString(@"FBSSystemService");
    if (!actionClass || !serviceClass) return;
    NSURL *returnURL = [NSURL URLWithString:@"prefs:root=CCGrid%2B"];
    id action = [actionClass actionWithReason:@"RestartRenderServer" options:SBSRelaunchActionOptionsFadeToBlack targetURL:returnURL];
    [[serviceClass sharedService] sendActions:[NSSet setWithObject:action] withResult:nil];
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

// Header with the tweak's icon above the first section (the name is already in the navigation bar).
- (void)viewDidLoad {
    [super viewDidLoad];
    UIImage *icon = [UIImage imageNamed:@"header" inBundle:[NSBundle bundleForClass:self.class] compatibleWithTraitCollection:nil];
    UIImageView *iconView = [[UIImageView alloc] initWithImage:icon];
    iconView.translatesAutoresizingMaskIntoConstraints = NO;
    iconView.layer.cornerRadius = 16;
    iconView.layer.cornerCurve = kCACornerCurveContinuous;
    iconView.clipsToBounds = YES;

    UIView *header = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 0, 120)];
    [header addSubview:iconView];
    [NSLayoutConstraint activateConstraints:@[
        [iconView.widthAnchor constraintEqualToConstant:72],
        [iconView.heightAnchor constraintEqualToConstant:72],
        [iconView.centerXAnchor constraintEqualToAnchor:header.centerXAnchor],
        [iconView.centerYAnchor constraintEqualToAnchor:header.centerYAnchor],
    ]];
    self.table.tableHeaderView = header;
}

- (NSArray *)specifiers {
    if (!_specifiers) {
        NSMutableArray *specs = [NSMutableArray array];
        [specs addObject:[self groupNamed:nil footer:nil]];
        [specs addObject:[self switchNamed:@"Enabled" key:@"Enabled" default:YES]];

        [specs addObject:[self groupNamed:@"Columns" footer:nil]];
        [specs addObject:[self segmentNamed:@"Columns" key:@"Columns" values:[self rangeFrom:4 to:[self limit:@"MaxColumns" fallback:6]] default:@5]];
        [specs addObject:[self groupNamed:@"Rows" footer:[NSString stringWithFormat:@"Up to %lu columns and %lu rows fit on this device. Modules keep their stock size and spacing. Changes apply after a respring.", (unsigned long)[self limit:@"MaxColumns" fallback:6], (unsigned long)[self limit:@"MaxRows" fallback:10]]]];
        [specs addObject:[self segmentNamed:@"Rows" key:@"Rows" values:[self rangeFrom:8 to:[self limit:@"MaxRows" fallback:10]] default:@9]];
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
