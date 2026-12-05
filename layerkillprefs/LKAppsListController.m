#import "LKAppsListController.h"
#import <notify.h>
#import <dlfcn.h>

#pragma mark - LSApplicationWorkspace shim

@interface LSApplicationProxy : NSObject
@property (nonatomic, readonly) NSString *bundleIdentifier;
@property (nonatomic, readonly) NSString *localizedName;
@end

@interface LSApplicationWorkspace : NSObject
+ (instancetype)defaultWorkspace;
- (NSArray *)allInstalledApplications;
@end

static NSString * const kPrefsDomain = @"com.wardil.layerkill";
static NSString * const kAllowKey    = @"bundleAllowlist";

@interface LKAppsListController ()
@property (nonatomic, strong) NSArray<NSDictionary *> *appRows;      // {bundleId, name, isSystem}
@property (nonatomic, strong) NSMutableSet<NSString *> *allowedSet;
@property (nonatomic, assign) BOOL showSystem;
@end

@implementation LKAppsListController

- (id)init {
    self = [super init];
    if (self) {
        self.showSystem = NO;
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Apps";
    self.navigationItem.rightBarButtonItem =
        [[UIBarButtonItem alloc] initWithTitle:@"System"
                                         style:UIBarButtonItemStylePlain
                                        target:self
                                        action:@selector(toggleSystem:)];
    [self reload];
}

- (void)toggleSystem:(id)sender {
    self.showSystem = !self.showSystem;
    self.navigationItem.rightBarButtonItem.title = self.showSystem ? @"All" : @"System";
    [self reload];
}

- (void)reload {
    NSUserDefaults *d = [[NSUserDefaults alloc] initWithSuiteName:kPrefsDomain];
    NSArray *existing = [d arrayForKey:kAllowKey] ?: @[];
    self.allowedSet = [NSMutableSet setWithArray:existing];

    NSMutableArray *rows = [NSMutableArray array];
    Class wsClass = NSClassFromString(@"LSApplicationWorkspace");
    if (wsClass) {
        id ws = [wsClass performSelector:@selector(defaultWorkspace)];
        NSArray *apps = [ws performSelector:@selector(allInstalledApplications)];
        for (id proxy in apps) {
            NSString *bid  = [proxy valueForKey:@"bundleIdentifier"];
            NSString *name = [proxy valueForKey:@"localizedName"];
            if (!bid) continue;
            BOOL isSystem = ![bid hasPrefix:@"com.apple."] ? NO : YES;
            // User apps usually live under /private/var/containers/Bundle/Application/.
            @try {
                NSURL *url = [proxy valueForKey:@"bundleURL"];
                NSString *path = url.path ?: @"";
                if ([path containsString:@"/var/containers/Bundle/Application/"]) isSystem = NO;
            } @catch (__unused id e) {}
            [rows addObject:@{ @"bundleId": bid,
                               @"name"    : name ?: bid,
                               @"isSystem": @(isSystem) }];
        }
    }
    [rows sortUsingComparator:^NSComparisonResult(NSDictionary *a, NSDictionary *b) {
        return [a[@"name"] caseInsensitiveCompare:b[@"name"]];
    }];
    if (!self.showSystem) {
        NSMutableArray *filt = [NSMutableArray array];
        for (NSDictionary *r in rows) if (![r[@"isSystem"] boolValue]) [filt addObject:r];
        self.appRows = filt;
    } else {
        self.appRows = rows;
    }
    [self.table reloadData];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tv { return 1; }
- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)s {
    return self.appRows.count;
}

- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
    static NSString *CID = @"LKAppCell";
    UITableViewCell *cell = [tv dequeueReusableCellWithIdentifier:CID];
    if (!cell) cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle
                                             reuseIdentifier:CID];
    NSDictionary *row = self.appRows[ip.row];
    cell.textLabel.text       = row[@"name"];
    cell.detailTextLabel.text = row[@"bundleId"];
    UISwitch *sw = [[UISwitch alloc] init];
    sw.on = [self.allowedSet containsObject:row[@"bundleId"]];
    sw.tag = ip.row;
    [sw addTarget:self action:@selector(toggleApp:) forControlEvents:UIControlEventValueChanged];
    cell.accessoryView = sw;
    return cell;
}

- (void)toggleApp:(UISwitch *)sw {
    NSDictionary *row = self.appRows[sw.tag];
    NSString *bid = row[@"bundleId"];
    if (sw.on) [self.allowedSet addObject:bid];
    else       [self.allowedSet removeObject:bid];

    NSUserDefaults *d = [[NSUserDefaults alloc] initWithSuiteName:kPrefsDomain];
    [d setObject:[self.allowedSet allObjects] forKey:kAllowKey];
    [d synchronize];

    CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(),
                                         CFSTR("com.wardil.layerkill/prefs-changed"),
                                         NULL, NULL, YES);
}

- (NSString *)tableView:(UITableView *)tv titleForHeaderInSection:(NSInteger)s {
    return [NSString stringWithFormat:@"%lu apps  —  %lu enabled",
            (unsigned long)self.appRows.count, (unsigned long)self.allowedSet.count];
}

@end
