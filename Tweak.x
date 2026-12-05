// CCGrid+ by MeLlamoCarl.
// Expands the iPad Control Center grid and keeps its layout in a separate file,
// so the stock 4x8 layout used outside the jailbreak is never modified.

#import <UIKit/UIKit.h>

static NSString *const kDomain = @"com.mellamocarl.ccgridplus";

typedef struct { uint16_t columns; uint16_t rows; } SBHIconGridSize;

static BOOL gEnabled = YES;
static NSUInteger gColumns = 5;
static NSUInteger gRows = 9;

static id PrefValue(NSString *key) {
    return CFBridgingRelease(CFPreferencesCopyAppValue((__bridge CFStringRef)key, (__bridge CFStringRef)kDomain));
}

static void LoadPrefs(void) {
    CFPreferencesAppSynchronize((__bridge CFStringRef)kDomain);
    id e = PrefValue(@"Enabled"), c = PrefValue(@"Columns"), r = PrefValue(@"Rows");
    gEnabled = e ? [e boolValue] : YES;
    gColumns = MIN(MAX(c ? [c unsignedIntegerValue] : 5, 4), 6);
    gRows = MIN(MAX(r ? [r unsignedIntegerValue] : 9, 8), 10);
}

static BOOL IsPad(void) {
    return UIDevice.currentDevice.userInterfaceIdiom == UIUserInterfaceIdiomPad;
}

static BOOL Active(void) { return gEnabled && IsPad(); }

// Only grow the grid: never report fewer cells than iOS wants.
static NSUInteger Columns(NSUInteger orig) { return MAX(orig, gColumns); }
static NSUInteger Rows(NSUInteger orig) { return MAX(orig, gRows); }

#pragma mark - Grid size

%group Grid

%hook CCGIconListLayout
- (NSUInteger)numberOfColumnsForOrientation:(NSInteger)orientation {
    NSUInteger o = %orig;
    return Active() ? Columns(o) : o;
}
- (NSUInteger)numberOfRowsForOrientation:(NSInteger)orientation {
    NSUInteger o = %orig;
    return Active() ? Rows(o) : o;
}
%end

%hook CCGIconModelLoader
- (SBHIconGridSize)iconModel:(id)model listGridSizeForFolderClass:(Class)folderClass {
    SBHIconGridSize o = %orig;
    if (Active()) {
        o.columns = (uint16_t)Columns(o.columns);
        o.rows = (uint16_t)Rows(o.rows);
    }
    return o;
}
- (NSUInteger)iconModel:(id)model maxColumnCountForListInRootFolderWithInterfaceOrientation:(NSInteger)orientation {
    NSUInteger o = %orig;
    return Active() ? MAX(o, gColumns) : o;
}
- (NSUInteger)iconModel:(id)model maxRowCountForListInRootFolderWithInterfaceOrientation:(NSInteger)orientation {
    NSUInteger o = %orig;
    return Active() ? MAX(o, gRows) : o;
}
%end

%end

#pragma mark - Separate saved layout

static NSURL *RedirectedURL(NSURL *url) {
    if (!url.isFileURL) return url;
    NSString *path = url.path;
    if (![path.stringByDeletingLastPathComponent.lastPathComponent isEqualToString:@"ControlCenter"]) return url;
    NSString *name = path.lastPathComponent;
    if (![name hasPrefix:@"ControlsIconState"] || [name containsString:@"CCGridPlus"]) return url;

    NSString *newPath = [path.stringByDeletingLastPathComponent stringByAppendingPathComponent:
        [NSString stringWithFormat:@"%@-CCGridPlus.%@", name.stringByDeletingPathExtension, name.pathExtension]];
    NSFileManager *fm = NSFileManager.defaultManager;
    // First run: start from the user's current stock layout.
    if (![fm fileExistsAtPath:newPath] && [fm fileExistsAtPath:path])
        [fm copyItemAtPath:path toPath:newPath error:nil];
    return [NSURL fileURLWithPath:newPath];
}

%hook SBIconModelPropertyListFileStore
- (id)initWithIconStateURL:(NSURL *)current desiredIconStateURL:(NSURL *)desired {
    if (Active()) {
        current = RedirectedURL(current);
        desired = RedirectedURL(desired);
    }
    return %orig(current, desired);
}
- (id)_load:(NSURL *)url error:(NSError **)error {
    return %orig(Active() ? RedirectedURL(url) : url, error);
}
- (BOOL)_save:(id)state url:(NSURL *)url error:(NSError **)error {
    return %orig(state, Active() ? RedirectedURL(url) : url, error);
}
%end

%ctor {
    LoadPrefs();
    // Layout files and grid size are read when SpringBoard starts; the panel asks for a respring.
    CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(), NULL,
        (CFNotificationCallback)LoadPrefs, CFSTR("com.mellamocarl.ccgridplus/prefs"), NULL,
        CFNotificationSuspensionBehaviorDeliverImmediately);

    Class layout = objc_getClass("ControlCenterUI.IconListLayout");
    Class loader = objc_getClass("ControlCenterUI.ControlsIconModelLoader");
    if (layout && loader) %init(Grid, CCGIconListLayout = layout, CCGIconModelLoader = loader);
    %init;
}
