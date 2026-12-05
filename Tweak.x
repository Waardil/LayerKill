// LayerKill 0.0.4 — custom Flex-style layer surgery.
//
// Two-finger long-press (0.3s) : show action sheet for the layer at the point
// Two-finger triple tap        : show hierarchy browser (window → hit view)
// Three-finger single tap      : undo the last action (up to 32 steps)

#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>

#pragma mark - Prefs keys

static NSString * const kPrefsDomain      = @"com.wardil.layerkill";
static NSString * const kPrefsEnabled     = @"enabled";
static NSString * const kPrefsHaptics     = @"haptics";
static NSString * const kPrefsDuration    = @"minPressDuration";
static NSString * const kPrefsUndoEnabled = @"undoEnabled";
static NSString * const kPrefsHierEnabled = @"hierarchyEnabled";
static NSString * const kPrefsBundleAllow = @"bundleAllowlist";   // NSArray<NSString*>
static NSString * const kPrefsClassList   = @"classBlocklist";    // NSArray<NSString*>
static NSString * const kPrefsAutoManage  = @"autoManageApps";    // BOOL

typedef NS_ENUM(NSInteger, LKActionMode) {
    LKActionModeRemove     = 0,
    LKActionModeSendToBack = 1,
    LKActionModeHide       = 2,
    LKActionModeAppClose   = 3,
};

#pragma mark - Undo entry

@interface LKUndoEntry : NSObject
@property (nonatomic, strong) UIView *view;
@property (nonatomic, weak)   UIView *superview;
@property (nonatomic, weak)   UIView *frontSibling;
@property (nonatomic, assign) BOOL wasHidden;
@property (nonatomic, assign) NSInteger subviewIndex;
@property (nonatomic, assign) LKActionMode mode;
@end

@implementation LKUndoEntry
@end

#pragma mark - Forward declarations

@class LKManager;

#pragma mark - Hierarchy browser VC

@interface LKHierarchyController : UITableViewController
@property (nonatomic, strong) NSMutableArray<UIView *> *chain; // outermost first
@property (nonatomic, weak)   LKManager *manager;
@end

#pragma mark - Manager

@interface LKManager : NSObject <UIGestureRecognizerDelegate>
@property (nonatomic, assign) BOOL           enabled;
@property (nonatomic, assign) BOOL           undoEnabled;
@property (nonatomic, assign) BOOL           hierarchyEnabled;
@property (nonatomic, assign) BOOL           haptics;
@property (nonatomic, assign) double         minPressDuration;
@property (nonatomic, copy)   NSArray<NSString *> *classBlocklist;
@property (nonatomic, copy)   NSArray<NSString *> *bundleAllowlist;
@property (nonatomic, strong) NSHashTable    *instrumentedWindows;
@property (nonatomic, strong) NSMutableArray<LKUndoEntry *> *undoStack;
@property (nonatomic, strong) UIWindow       *uiWindow; // overlay for modals
+ (instancetype)shared;
- (void)reloadPrefs;
- (BOOL)allowedInCurrentProcess;
- (void)installOnWindow:(UIWindow *)window;
- (void)applyMode:(LKActionMode)mode toView:(UIView *)v;
- (BOOL)popOneUndo;
@end

@implementation LKManager

+ (instancetype)shared {
    static LKManager *s = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        s = [LKManager new];
        s.instrumentedWindows = [NSHashTable weakObjectsHashTable];
        s.undoStack = [NSMutableArray array];
        [s reloadPrefs];
    });
    return s;
}

- (void)reloadPrefs {
    NSUserDefaults *d = [[NSUserDefaults alloc] initWithSuiteName:kPrefsDomain];
    self.enabled          = d ? ([d objectForKey:kPrefsEnabled]     ? [d boolForKey:kPrefsEnabled]     : YES) : YES;
    self.undoEnabled      = d ? ([d objectForKey:kPrefsUndoEnabled] ? [d boolForKey:kPrefsUndoEnabled] : YES) : YES;
    self.hierarchyEnabled = d ? ([d objectForKey:kPrefsHierEnabled] ? [d boolForKey:kPrefsHierEnabled] : YES) : YES;
    self.haptics          = d ? ([d objectForKey:kPrefsHaptics]     ? [d boolForKey:kPrefsHaptics]     : YES) : YES;
    double dur            = d ? [d doubleForKey:kPrefsDuration] : 0.0;
    self.minPressDuration = (dur > 0.05) ? dur : 0.3;
    self.classBlocklist   = [d arrayForKey:kPrefsClassList]  ?: @[];
    self.bundleAllowlist  = [d arrayForKey:kPrefsBundleAllow] ?: @[];
}

- (BOOL)allowedInCurrentProcess {
    if (!self.enabled) return NO;
    NSString *bid = [[NSBundle mainBundle] bundleIdentifier];
    if (!bid) return NO;
    if (self.bundleAllowlist.count == 0) return YES;
    for (NSString *b in self.bundleAllowlist) {
        if ([bid caseInsensitiveCompare:b] == NSOrderedSame) return YES;
    }
    return NO;
}

#pragma mark Gesture install

- (void)installOnWindow:(UIWindow *)window {
    if (!window) return;
    if (![self allowedInCurrentProcess]) return;
    if ([self.instrumentedWindows containsObject:window]) return;

    UILongPressGestureRecognizer *kill =
        [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(handleKill:)];
    kill.numberOfTouchesRequired = 2;
    kill.minimumPressDuration    = self.minPressDuration;
    kill.cancelsTouchesInView    = NO;
    kill.delegate                = self;
    [window addGestureRecognizer:kill];

    UITapGestureRecognizer *undo =
        [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleUndo:)];
    undo.numberOfTouchesRequired = 3;
    undo.numberOfTapsRequired    = 1;
    undo.cancelsTouchesInView    = NO;
    undo.delegate                = self;
    [window addGestureRecognizer:undo];

    UITapGestureRecognizer *hier =
        [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleHierarchy:)];
    hier.numberOfTouchesRequired = 2;
    hier.numberOfTapsRequired    = 3;
    hier.cancelsTouchesInView    = NO;
    hier.delegate                = self;
    [window addGestureRecognizer:hier];

    [self.instrumentedWindows addObject:window];
}

- (BOOL)gestureRecognizer:(UIGestureRecognizer *)g
shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)o { return YES; }

#pragma mark Target picking

- (CGPoint)averagedPointForRecognizer:(UIGestureRecognizer *)gr inView:(UIView *)v {
    NSUInteger n = gr.numberOfTouches;
    if (n == 0) return CGPointZero;
    CGPoint acc = CGPointZero;
    for (NSUInteger i = 0; i < n; i++) {
        CGPoint p = [gr locationOfTouch:i inView:v];
        acc.x += p.x; acc.y += p.y;
    }
    return CGPointMake(acc.x / n, acc.y / n);
}

- (BOOL)viewIsContainer:(UIView *)v {
    if (!v) return NO;
    static NSArray<Class> *classes = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        NSMutableArray *a = [NSMutableArray array];
        void (^add)(NSString *) = ^(NSString *n) {
            Class c = NSClassFromString(n);
            if (c) [a addObject:c];
        };
        add(@"UIScrollView");
        add(@"UITextView");
        add(@"UICollectionView");
        add(@"UITableView");
        add(@"UIStackView");
        add(@"UIVisualEffectView");
        add(@"UIControl");
        add(@"UINavigationBar");
        add(@"UITabBar");
        add(@"UIToolbar");
        add(@"UIImageView");
        add(@"UILabel");
        add(@"UIPickerView");
        add(@"UIAlertController");
        add(@"WKWebView");
        add(@"_UIBackdropView");
        add(@"_UITransitionView");
        add(@"_UIRemoteView");
        classes = [a copy];
    });
    for (Class c in classes) {
        if ([v isKindOfClass:c]) return YES;
    }
    // Views that render visible shadow count as "visual containers".
    if (v.layer.shadowOpacity > 0.0 && v.layer.shadowRadius > 0.5) return YES;
    return NO;
}

- (NSArray<UIView *> *)ancestorChainFromView:(UIView *)hit toWindow:(UIWindow *)window {
    NSMutableArray *chain = [NSMutableArray array];
    UIView *c = hit;
    while (c) {
        [chain insertObject:c atIndex:0];
        if (c == window) break;
        c = c.superview;
    }
    return chain;
}

- (UIView *)smartTargetFromHitView:(UIView *)hit inWindow:(UIWindow *)window {
    if (!hit || hit == window) return nil;
    UIView *cursor = hit;
    while (cursor && cursor != window) {
        if ([self viewIsContainer:cursor] && cursor.superview) return cursor;
        cursor = cursor.superview;
    }
    UIResponder *r = hit;
    while (r) {
        if ([r isKindOfClass:[UIViewController class]]) {
            UIView *v = [(UIViewController *)r view];
            if (v && v.superview && v != window) return v;
            break;
        }
        r = [r nextResponder];
    }
    if (hit.superview && hit != window) return hit;
    return nil;
}

#pragma mark Action / undo / app-close

- (BOOL)isRootViewOfKeyWindow:(UIView *)v {
    for (UIWindow *w in [UIApplication sharedApplication].windows) {
        if (w.rootViewController.view == v) return YES;
    }
    return NO;
}

- (void)pushUndoForView:(UIView *)v mode:(LKActionMode)mode {
    if (!v || mode == LKActionModeAppClose) return;
    LKUndoEntry *e = [LKUndoEntry new];
    e.view = v;
    e.superview = v.superview;
    e.mode = mode;
    e.wasHidden = v.hidden;
    if (mode == LKActionModeRemove) {
        e.subviewIndex = [v.superview.subviews indexOfObject:v];
    } else if (mode == LKActionModeSendToBack) {
        NSArray *sibs = v.superview.subviews;
        NSUInteger idx = [sibs indexOfObject:v];
        if (idx != NSNotFound && idx + 1 < sibs.count) e.frontSibling = sibs[idx + 1];
    }
    [self.undoStack addObject:e];
    if (self.undoStack.count > 32) [self.undoStack removeObjectAtIndex:0];
}

- (void)applyMode:(LKActionMode)mode toView:(UIView *)v {
    if (mode == LKActionModeAppClose) {
        NSLog(@"[LayerKill] exit(0) by user");
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{ exit(0); });
        return;
    }
    if (!v) return;
    if (mode == LKActionModeRemove && [self isRootViewOfKeyWindow:v]) {
        // Would blank the window and lock out all gestures. Downgrade to hide.
        mode = LKActionModeHide;
    }
    [self pushUndoForView:v mode:mode];
    switch (mode) {
        case LKActionModeRemove:
            [v removeFromSuperview];
            break;
        case LKActionModeSendToBack: {
            UIView *sv = v.superview;
            if (sv) [sv sendSubviewToBack:v];
            v.layer.zPosition = -FLT_MAX;
            break;
        }
        case LKActionModeHide:
            v.hidden = !v.hidden;
            break;
        case LKActionModeAppClose:
            break; // handled above
    }
}

- (BOOL)popOneUndo {
    while (self.undoStack.count > 0) {
        LKUndoEntry *e = [self.undoStack lastObject];
        [self.undoStack removeLastObject];
        if (!e.view) continue;
        switch (e.mode) {
            case LKActionModeRemove: {
                UIView *sv = e.superview;
                if (!sv) continue;
                NSInteger idx = e.subviewIndex;
                if (idx < 0 || idx > (NSInteger)sv.subviews.count) idx = sv.subviews.count;
                [sv insertSubview:e.view atIndex:idx];
                [self flashHit:e.view color:[UIColor greenColor]];
                return YES;
            }
            case LKActionModeSendToBack: {
                UIView *sv = e.superview;
                if (!sv) continue;
                if (e.frontSibling && e.frontSibling.superview == sv) {
                    [sv insertSubview:e.view aboveSubview:e.frontSibling];
                } else {
                    [sv bringSubviewToFront:e.view];
                }
                e.view.layer.zPosition = 0;
                [self flashHit:e.view color:[UIColor greenColor]];
                return YES;
            }
            case LKActionModeHide:
                e.view.hidden = e.wasHidden;
                [self flashHit:e.view color:[UIColor greenColor]];
                return YES;
            case LKActionModeAppClose: continue;
        }
    }
    return NO;
}

#pragma mark Flash + description

- (void)flashHit:(UIView *)v color:(UIColor *)c {
    if (!v || !v.superview) return;
    UIView *flash = [[UIView alloc] initWithFrame:v.bounds];
    flash.backgroundColor = [c colorWithAlphaComponent:0.35];
    flash.userInteractionEnabled = NO;
    flash.layer.borderColor = c.CGColor;
    flash.layer.borderWidth = 2.0;
    [v addSubview:flash];
    [UIView animateWithDuration:0.18 delay:0.05 options:0 animations:^{ flash.alpha = 0; }
                     completion:^(BOOL _) { [flash removeFromSuperview]; }];
}

- (NSString *)describeView:(UIView *)v {
    NSString *cls = NSStringFromClass([v class]);
    CGRect f = v.frame;
    NSUInteger kids = v.subviews.count;
    NSString *vcName = @"";
    UIResponder *r = v.nextResponder;
    while (r) {
        if ([r isKindOfClass:[UIViewController class]]) {
            vcName = [NSString stringWithFormat:@"\nVC: %@", NSStringFromClass([r class])];
            break;
        }
        r = [r nextResponder];
    }
    NSMutableString *path = [NSMutableString string];
    UIView *p = v.superview;
    int depth = 0;
    while (p && depth < 4) {
        [path insertString:[NSString stringWithFormat:@"%@ › ", NSStringFromClass([p class])] atIndex:0];
        p = p.superview;
        depth++;
    }
    return [NSString stringWithFormat:@"Class: %@\nFrame: (%.0f, %.0f, %.0f, %.0f)\nSubviews: %lu%@\nPath: %@%@",
            cls, f.origin.x, f.origin.y, f.size.width, f.size.height,
            (unsigned long)kids, vcName, path, cls];
}

#pragma mark Presentation helper

- (UIViewController *)topVisibleVC {
    for (UIWindow *w in [[UIApplication sharedApplication].windows reverseObjectEnumerator]) {
        if (!w.isHidden && w.rootViewController) {
            UIViewController *vc = w.rootViewController;
            while (vc.presentedViewController) vc = vc.presentedViewController;
            return vc;
        }
    }
    return nil;
}

- (void)presentActionSheetForView:(UIView *)v fromWindow:(UIWindow *)window atPoint:(CGPoint)pt {
    NSString *desc = [self describeView:v];
    UIAlertController *ac =
        [UIAlertController alertControllerWithTitle:@"LayerKill — Layer"
                                            message:desc
                                     preferredStyle:UIAlertControllerStyleActionSheet];

    [ac addAction:[UIAlertAction actionWithTitle:@"Remove"
                                           style:UIAlertActionStyleDestructive
                                         handler:^(UIAlertAction *_){
        [self flashHit:v color:[UIColor redColor]];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.2 * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{ [self applyMode:LKActionModeRemove toView:v]; });
    }]];
    [ac addAction:[UIAlertAction actionWithTitle:@"Send to Last"
                                           style:UIAlertActionStyleDefault
                                         handler:^(UIAlertAction *_){
        [self flashHit:v color:[UIColor orangeColor]];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.2 * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{ [self applyMode:LKActionModeSendToBack toView:v]; });
    }]];
    [ac addAction:[UIAlertAction actionWithTitle:(v.hidden ? @"Un-hide" : @"Hide")
                                           style:UIAlertActionStyleDefault
                                         handler:^(UIAlertAction *_){
        [self applyMode:LKActionModeHide toView:v];
    }]];
    [ac addAction:[UIAlertAction actionWithTitle:@"Close App"
                                           style:UIAlertActionStyleDestructive
                                         handler:^(UIAlertAction *_){
        [self applyMode:LKActionModeAppClose toView:nil];
    }]];
    [ac addAction:[UIAlertAction actionWithTitle:@"Hierarchy…"
                                           style:UIAlertActionStyleDefault
                                         handler:^(UIAlertAction *_){
        [self presentHierarchyForHit:v inWindow:window];
    }]];
    [ac addAction:[UIAlertAction actionWithTitle:@"Cancel"
                                           style:UIAlertActionStyleCancel handler:nil]];

    UIPopoverPresentationController *pop = ac.popoverPresentationController;
    if (pop) {
        pop.sourceView = window;
        pop.sourceRect = CGRectMake(pt.x, pt.y, 1, 1);
        pop.permittedArrowDirections = UIPopoverArrowDirectionAny;
    }
    UIViewController *top = [self topVisibleVC];
    if (top) [top presentViewController:ac animated:YES completion:nil];
}

- (void)presentHierarchyForHit:(UIView *)hit inWindow:(UIWindow *)window {
    if (!self.hierarchyEnabled) return;
    LKHierarchyController *h = [[LKHierarchyController alloc] initWithStyle:UITableViewStylePlain];
    h.chain   = [[self ancestorChainFromView:hit toWindow:window] mutableCopy];
    h.manager = self;
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:h];
    nav.modalPresentationStyle = UIModalPresentationFullScreen;
    UIViewController *top = [self topVisibleVC];
    if (top) [top presentViewController:nav animated:YES completion:nil];
}

#pragma mark Gesture handlers

- (void)handleKill:(UILongPressGestureRecognizer *)gr {
    if (gr.state != UIGestureRecognizerStateBegan) return;
    if (![self allowedInCurrentProcess]) return;
    UIWindow *window = (UIWindow *)gr.view;
    if (![window isKindOfClass:[UIWindow class]]) return;

    CGPoint pt  = [self averagedPointForRecognizer:gr inView:window];
    UIView *hit = [window hitTest:pt withEvent:nil];
    UIView *tgt = [self smartTargetFromHitView:hit inWindow:window];
    if (!tgt) return;

    if (self.haptics) {
        UIImpactFeedbackGenerator *g =
            [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleHeavy];
        [g prepare]; [g impactOccurred];
    }
    [self flashHit:tgt color:[UIColor yellowColor]];
    [self presentActionSheetForView:tgt fromWindow:window atPoint:pt];
}

- (void)handleHierarchy:(UITapGestureRecognizer *)gr {
    if (gr.state != UIGestureRecognizerStateRecognized) return;
    if (![self allowedInCurrentProcess]) return;
    UIWindow *window = (UIWindow *)gr.view;
    if (![window isKindOfClass:[UIWindow class]]) return;
    CGPoint pt  = [self averagedPointForRecognizer:gr inView:window];
    UIView *hit = [window hitTest:pt withEvent:nil] ?: window;
    [self presentHierarchyForHit:hit inWindow:window];
}

- (void)handleUndo:(UITapGestureRecognizer *)gr {
    if (gr.state != UIGestureRecognizerStateRecognized) return;
    if (!self.undoEnabled) return;
    if (![self allowedInCurrentProcess]) return;
    BOOL did = [self popOneUndo];
    if (did && self.haptics) {
        UIImpactFeedbackGenerator *g =
            [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleMedium];
        [g prepare]; [g impactOccurred];
    }
}

@end

#pragma mark - Hierarchy controller

@implementation LKHierarchyController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Layer Hierarchy";
    self.navigationItem.leftBarButtonItem =
        [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemDone
                                                      target:self action:@selector(done)];
    self.navigationItem.rightBarButtonItem =
        [[UIBarButtonItem alloc] initWithTitle:@"Close App" style:UIBarButtonItemStyleDone
                                        target:self action:@selector(closeApp)];
    if (@available(iOS 13.0, *)) self.view.backgroundColor = [UIColor systemBackgroundColor];
    else self.view.backgroundColor = [UIColor whiteColor];
}

- (void)done { [self dismissViewControllerAnimated:YES completion:nil]; }
- (void)closeApp { [self.manager applyMode:LKActionModeAppClose toView:nil]; }

- (NSInteger)tableView:(UITableView *)t numberOfRowsInSection:(NSInteger)s { return self.chain.count; }

- (UITableViewCell *)tableView:(UITableView *)t cellForRowAtIndexPath:(NSIndexPath *)ip {
    UITableViewCell *cell = [t dequeueReusableCellWithIdentifier:@"c"];
    if (!cell) cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:@"c"];
    UIView *v = self.chain[ip.row];
    NSString *prefix = [@"" stringByPaddingToLength:(ip.row * 2) withString:@" " startingAtIndex:0];
    cell.textLabel.text = [NSString stringWithFormat:@"%@%@", prefix, NSStringFromClass([v class])];
    CGRect f = v.frame;
    cell.detailTextLabel.text =
        [NSString stringWithFormat:@"(%.0f, %.0f, %.0f×%.0f)  subviews:%lu%@",
         f.origin.x, f.origin.y, f.size.width, f.size.height,
         (unsigned long)v.subviews.count, v.hidden ? @"  HIDDEN" : @""];
    cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    return cell;
}

- (void)tableView:(UITableView *)t didSelectRowAtIndexPath:(NSIndexPath *)ip {
    [t deselectRowAtIndexPath:ip animated:YES];
    UIView *v = self.chain[ip.row];
    LKManager *m = self.manager;
    UIAlertController *ac =
        [UIAlertController alertControllerWithTitle:NSStringFromClass([v class])
                                            message:[m describeView:v]
                                     preferredStyle:UIAlertControllerStyleActionSheet];
    [ac addAction:[UIAlertAction actionWithTitle:@"Remove"
                                           style:UIAlertActionStyleDestructive
                                         handler:^(UIAlertAction *_){
        [self dismissViewControllerAnimated:YES completion:^{ [m applyMode:LKActionModeRemove toView:v]; }];
    }]];
    [ac addAction:[UIAlertAction actionWithTitle:@"Send to Last"
                                           style:UIAlertActionStyleDefault
                                         handler:^(UIAlertAction *_){
        [self dismissViewControllerAnimated:YES completion:^{ [m applyMode:LKActionModeSendToBack toView:v]; }];
    }]];
    [ac addAction:[UIAlertAction actionWithTitle:(v.hidden ? @"Un-hide" : @"Hide")
                                           style:UIAlertActionStyleDefault
                                         handler:^(UIAlertAction *_){ [m applyMode:LKActionModeHide toView:v]; }]];
    [ac addAction:[UIAlertAction actionWithTitle:@"Close App"
                                           style:UIAlertActionStyleDestructive
                                         handler:^(UIAlertAction *_){ [m applyMode:LKActionModeAppClose toView:nil]; }]];
    [ac addAction:[UIAlertAction actionWithTitle:@"Cancel"
                                           style:UIAlertActionStyleCancel handler:nil]];

    UIPopoverPresentationController *pop = ac.popoverPresentationController;
    if (pop) {
        UITableViewCell *cell = [t cellForRowAtIndexPath:ip];
        pop.sourceView = cell;
        pop.sourceRect = cell.bounds;
    }
    [self presentViewController:ac animated:YES completion:nil];
}

@end

#pragma mark - UIWindow hooks

%hook UIWindow
- (void)makeKeyAndVisible {
    %orig;
    [[LKManager shared] installOnWindow:self];
}
- (void)becomeKeyWindow {
    %orig;
    [[LKManager shared] installOnWindow:self];
}
%end

#pragma mark - Darwin notify

static void LKPrefsChangedCallback(CFNotificationCenterRef c, void *o,
                                   CFStringRef n, const void *obj,
                                   CFDictionaryRef ui) {
    [[LKManager shared] reloadPrefs];
}

%ctor {
    @autoreleasepool {
        [LKManager shared];
        CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(),
                                        NULL, LKPrefsChangedCallback,
                                        CFSTR("com.wardil.layerkill/prefs-changed"),
                                        NULL, CFNotificationSuspensionBehaviorDeliverImmediately);
    }
}
