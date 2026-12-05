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

// Largest grid that fits this screen, worked out from the Control Center's own cell size,
// spacing and margins. The same layout is used in portrait and landscape, so both limits
// come from the short side of the screen.
static NSUInteger gMaxColumns = 6;
static NSUInteger gMaxRows = 10;
static CGFloat const kTopReserve = 60;     // status area above the grid
static CGFloat const kBottomReserve = 100; // "Add a Control" button and home indicator

static void ComputeLimits(CGFloat cell, CGFloat spacingX, CGFloat spacingY, UIEdgeInsets insets) {
    CGRect b = UIScreen.mainScreen.bounds;
    CGFloat shortSide = MIN(b.size.width, b.size.height);
    CGFloat w = shortSide - insets.left - insets.right;
    CGFloat h = shortSide - kTopReserve - insets.top - kBottomReserve;
    gMaxColumns = MAX((NSUInteger)floor((w + spacingX) / (cell + spacingX)), 4);
    gMaxRows = MAX((NSUInteger)floor((h + spacingY) / (cell + spacingY)), 8);
}

static void LoadPrefs(void) {
    CFPreferencesAppSynchronize((__bridge CFStringRef)kDomain);
    id e = PrefValue(@"Enabled"), c = PrefValue(@"Columns"), r = PrefValue(@"Rows");
    gEnabled = e ? [e boolValue] : YES;
    gColumns = MIN(MAX(c ? [c unsignedIntegerValue] : 5, 4), gMaxColumns);
    gRows = MIN(MAX(r ? [r unsignedIntegerValue] : 9, 8), gMaxRows);
}

// Tell the Settings panel how many columns and rows fit on this device.
static void PublishLimits(void) {
    CFPreferencesSetAppValue(CFSTR("MaxColumns"), (__bridge CFNumberRef)@(gMaxColumns), (__bridge CFStringRef)kDomain);
    CFPreferencesSetAppValue(CFSTR("MaxRows"), (__bridge CFNumberRef)@(gMaxRows), (__bridge CFStringRef)kDomain);
    CFPreferencesAppSynchronize((__bridge CFStringRef)kDomain);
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

typedef struct { CGSize size; CGFloat scale; CGFloat continuousCornerRadius; } CCGIconImageInfo;
@interface NSObject (CCGLayout)
- (CGSize)iconSpacingForOrientation:(NSInteger)o;
- (UIEdgeInsets)layoutInsetsForOrientation:(NSInteger)o;
- (CCGIconImageInfo)iconImageInfo;
@end

// Measures the real layout the first time iOS uses it (after launch), and publishes the
// limits for the Settings panel. They apply from the next respring.
static void MeasureOnce(id layoutObject) {
    static BOOL done = NO;
    if (done) return;
    done = YES;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        CCGIconImageInfo info = [layoutObject iconImageInfo];
        CGSize spacing = [layoutObject iconSpacingForOrientation:1];
        if (info.size.width > 0 && spacing.width > 0)
            ComputeLimits(info.size.width, spacing.width, spacing.height, [layoutObject layoutInsetsForOrientation:1]);
        PublishLimits();
    });
}

%hook CCGIconListLayout
- (NSUInteger)numberOfColumnsForOrientation:(NSInteger)orientation {
    MeasureOnce(self);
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
    return Active() ? gColumns : o;
}
- (NSUInteger)iconModel:(id)model maxRowCountForListInRootFolderWithInterfaceOrientation:(NSInteger)orientation {
    NSUInteger o = %orig;
    return Active() ? gRows : o;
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

#pragma mark - Keep modules in place when the grid changes

// Cells a module takes, by the gridSize name iOS stores.
static void SizeForGridSize(NSString *name, NSInteger *w, NSInteger *h) {
    *w = 1; *h = 1;
    if ([name isEqualToString:@"smallWide"]) *w = 2;
    else if ([name isEqualToString:@"smallTall"]) *h = 2;
    else if ([name isEqualToString:@"medium"]) { *w = 2; *h = 2; }
    else if ([name isEqualToString:@"mediumTall"]) { *w = 2; *h = 4; }
    else if ([name isEqualToString:@"large"]) { *w = 4; *h = 2; }
    else if ([name isEqualToString:@"extraLarge"]) { *w = 4; *h = 4; }
}

// Places every module on the grid it was saved with, the way iOS does (modules with a fixed
// location first, the rest in reading order in the first free cells), then pins all of them
// on the new grid, right-aligned. New columns (left) and rows (bottom) stay empty.
static NSDictionary *RemapList(NSArray *icons, NSDictionary *meta, NSInteger newCols, NSInteger newRows, BOOL *changed) {
    NSInteger cols = [meta[@"fixedLocationsGridColumns"] integerValue] ?: 4;
    NSInteger rows = [meta[@"fixedLocationsGridRows"] integerValue] ?: 8;
    if (cols == newCols && rows == newRows) return meta;

    NSDictionary *fixed = meta[@"fixedLocations"] ?: @{};
    NSInteger maxRows = rows + 64; // room for overflow while flowing
    NSMutableData *taken = [NSMutableData dataWithLength:cols * maxRows];
    char *grid = taken.mutableBytes;
    NSMutableDictionary *cell = [NSMutableDictionary dictionary];

    BOOL (^fits)(NSInteger, NSInteger, NSInteger, NSInteger) = ^BOOL(NSInteger r, NSInteger c, NSInteger w, NSInteger h) {
        if (c + w > cols || r + h > maxRows) return NO;
        for (NSInteger y = r; y < r + h; y++) for (NSInteger x = c; x < c + w; x++) if (grid[y * cols + x]) return NO;
        return YES;
    };
    void (^mark)(NSInteger, NSInteger, NSInteger, NSInteger) = ^(NSInteger r, NSInteger c, NSInteger w, NSInteger h) {
        for (NSInteger y = r; y < r + h; y++) for (NSInteger x = c; x < c + w; x++) grid[y * cols + x] = 1;
    };

    for (NSDictionary *icon in icons) {
        NSNumber *index = fixed[icon[@"displayIdentifier"] ?: @""];
        if (!index) continue;
        NSInteger w, h; SizeForGridSize(icon[@"gridSize"], &w, &h);
        NSInteger r = index.integerValue / cols, c = index.integerValue % cols;
        if (fits(r, c, w, h)) { mark(r, c, w, h); cell[icon[@"displayIdentifier"]] = @[@(r), @(c)]; }
    }
    for (NSDictionary *icon in icons) {
        NSString *ident = icon[@"displayIdentifier"];
        if (!ident || cell[ident]) continue;
        NSInteger w, h; SizeForGridSize(icon[@"gridSize"], &w, &h);
        for (NSInteger i = 0; i < cols * maxRows && !cell[ident]; i++) {
            NSInteger r = i / cols, c = i % cols;
            if (fits(r, c, w, h)) { mark(r, c, w, h); cell[ident] = @[@(r), @(c)]; }
        }
    }

    NSMutableDictionary *newFixed = [NSMutableDictionary dictionary];
    for (NSDictionary *icon in icons) {
        NSArray *rc = cell[icon[@"displayIdentifier"] ?: @""];
        if (!rc) continue;
        NSInteger w, h; SizeForGridSize(icon[@"gridSize"], &w, &h);
        // The Control Center hangs from the right edge: added columns go on the left, so every
        // module keeps its distance to the right edge. Added rows go at the bottom.
        NSInteger r = [rc[0] integerValue], c = [rc[1] integerValue] + (newCols - cols);
        // Doesn't fit the new grid (it got smaller): let iOS place it.
        if (c < 0 || c + w > newCols || r + h > newRows) continue;
        newFixed[icon[@"displayIdentifier"]] = @(r * newCols + c);
    }
    NSMutableDictionary *out = [meta mutableCopy];
    out[@"fixedLocations"] = newFixed;
    out[@"fixedLocationsGridColumns"] = @(newCols);
    out[@"fixedLocationsGridRows"] = @(newRows);
    *changed = YES;
    return out;
}

static void RemapLayoutFile(NSString *path) {
    NSMutableDictionary *state = [[NSDictionary dictionaryWithContentsOfFile:path] mutableCopy];
    NSArray *lists = state[@"iconLists"], *listIDs = state[@"listUniqueIdentifiers"];
    if (![lists isKindOfClass:NSArray.class] || ![listIDs isKindOfClass:NSArray.class] || lists.count != listIDs.count) return;

    NSMutableDictionary *metadata = [state[@"listMetadata"] mutableCopy] ?: [NSMutableDictionary dictionary];
    BOOL changed = NO;
    for (NSUInteger i = 0; i < lists.count; i++) {
        NSDictionary *meta = metadata[listIDs[i]] ?: @{};
        metadata[listIDs[i]] = RemapList(lists[i], meta, MAX(gColumns, 4), MAX(gRows, 8), &changed);
    }
    if (!changed) return;
    state[@"listMetadata"] = metadata;
    [state writeToFile:path atomically:YES];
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
    if (Active()) {
        url = RedirectedURL(url);
        if ([url.lastPathComponent hasSuffix:@"-CCGridPlus.plist"]) RemapLayoutFile(url.path);
    }
    return %orig(url, error);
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
    // iOS 18 Control Center on iPad only; anything else stays untouched.
    if (!layout || !loader || !IsPad()) return;
    // Measure a stock layout before any hook is active.
    // Until the first measurement, the limits stay at 6 columns and 10 rows.
    // Use the limits measured on a previous launch, if any (see MeasureOnce).
    id savedCols = PrefValue(@"MaxColumns"), savedRows = PrefValue(@"MaxRows");
    if (savedCols && savedRows) { gMaxColumns = [savedCols unsignedIntegerValue]; gMaxRows = [savedRows unsignedIntegerValue]; }
    LoadPrefs();

    %init(Grid, CCGIconListLayout = layout, CCGIconModelLoader = loader);
    %init;
}
