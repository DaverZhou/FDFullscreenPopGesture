#import <UIKit/UIKit.h>
#import "UINavigationController+FDFullscreenPopGesture.h"

typedef NS_ENUM(NSInteger, FDNavigationBarStyle) {
    FDNavigationBarStyleGray,
    FDNavigationBarStyleBlue,
    FDNavigationBarStyleHidden,
    FDNavigationBarStyleTransparent,
};

static const FDNavigationBarStyle FDNavigationBarDestinationStyles[] = {
    FDNavigationBarStyleBlue, FDNavigationBarStyleHidden, FDNavigationBarStyleTransparent,
};

static FDNavigationBarStyle FDNavigationBarSourceStyle(FDNavigationBarStyle destinationStyle)
{
    return destinationStyle == FDNavigationBarStyleBlue ? FDNavigationBarStyleGray : FDNavigationBarStyleBlue;
}

static NSString *FDNavigationBarStyleName(FDNavigationBarStyle style)
{
    switch (style) {
        case FDNavigationBarStyleGray: return @"灰色";
        case FDNavigationBarStyleBlue: return @"蓝色";
        case FDNavigationBarStyleHidden: return @"隐藏";
        case FDNavigationBarStyleTransparent: return @"全透明";
    }
}

@interface FDNavigationBarDemoPage : UIViewController

- (instancetype)initWithDestinationStyle:(FDNavigationBarStyle)destinationStyle detail:(BOOL)detail;

@end

@implementation FDNavigationBarDemoPage {
    FDNavigationBarStyle _destinationStyle;
    FDNavigationBarStyle _style;
    BOOL _detail;
}

- (instancetype)initWithDestinationStyle:(FDNavigationBarStyle)destinationStyle detail:(BOOL)detail
{
    self = [super initWithNibName:nil bundle:nil];
    if (self) {
        _destinationStyle = destinationStyle;
        _detail = detail;
        _style = detail ? destinationStyle : FDNavigationBarSourceStyle(destinationStyle);
        self.title = detail ? @"页面 B" : @"页面 A";
        self.fd_prefersNavigationBarHidden = _style == FDNavigationBarStyleHidden;

        UINavigationBarAppearance *appearance = [[UINavigationBarAppearance alloc] init];
        if (_style == FDNavigationBarStyleTransparent) {
            [appearance configureWithTransparentBackground];
        } else {
            [appearance configureWithOpaqueBackground];
            appearance.backgroundColor = _style == FDNavigationBarStyleGray ? UIColor.systemGrayColor : UIColor.systemBlueColor;
            appearance.titleTextAttributes = @{NSForegroundColorAttributeName: UIColor.whiteColor};
        }
        self.navigationItem.standardAppearance = appearance;
        self.navigationItem.scrollEdgeAppearance = appearance;
        self.navigationItem.compactAppearance = appearance;
        self.navigationItem.compactScrollEdgeAppearance = appearance;
    }
    return self;
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.view.backgroundColor = _detail ? [UIColor colorWithRed:1.0 green:0.86 blue:0.69 alpha:1.0]
                                        : [UIColor colorWithRed:0.79 green:0.92 blue:0.85 alpha:1.0];

    UILabel *heading = [[UILabel alloc] init];
    heading.text = [NSString stringWithFormat:@"%@ · %@导航栏", self.title, FDNavigationBarStyleName(_style)];
    heading.font = [UIFont preferredFontForTextStyle:UIFontTextStyleTitle2];
    heading.textColor = UIColor.blackColor;
    heading.adjustsFontForContentSizeCategory = YES;
    heading.textAlignment = NSTextAlignmentCenter;
    heading.numberOfLines = 0;

    UIView *action;
    if (_detail) {
        UILabel *instructions = [[UILabel alloc] init];
        instructions.text = @"从页面中部向右拖动，分别试试短拖松手取消和长拖松手返回。";
        instructions.font = [UIFont preferredFontForTextStyle:UIFontTextStyleBody];
        instructions.textColor = UIColor.blackColor;
        instructions.adjustsFontForContentSizeCategory = YES;
        instructions.textAlignment = NSTextAlignmentCenter;
        instructions.numberOfLines = 0;
        action = instructions;
    } else {
        UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
        button.configuration = [UIButtonConfiguration filledButtonConfiguration];
        [button setTitle:@"进入页面 B" forState:UIControlStateNormal];
        [button addTarget:self action:@selector(showDetail) forControlEvents:UIControlEventTouchUpInside];
        action = button;
    }

    UIStackView *content = [[UIStackView alloc] initWithArrangedSubviews:@[heading, action]];
    content.axis = UILayoutConstraintAxisVertical;
    content.spacing = 20;
    content.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:content];
    UILayoutGuide *safeArea = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [content.centerYAnchor constraintEqualToAnchor:safeArea.centerYAnchor],
        [content.leadingAnchor constraintEqualToAnchor:safeArea.leadingAnchor constant:24],
        [content.trailingAnchor constraintEqualToAnchor:safeArea.trailingAnchor constant:-24],
    ]];
}

- (void)showDetail
{
    FDNavigationBarDemoPage *detail = [[FDNavigationBarDemoPage alloc] initWithDestinationStyle:_destinationStyle detail:YES];
    [self.navigationController pushViewController:detail animated:YES];
}

@end

@interface FDNavigationBarDemoViewController : UITableViewController
@end

@implementation FDNavigationBarDemoViewController

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return sizeof(FDNavigationBarDestinationStyles) / sizeof(FDNavigationBarDestinationStyles[0]);
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"Scenario"];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"Scenario"];
    }
    FDNavigationBarStyle destinationStyle = FDNavigationBarDestinationStyles[indexPath.row];
    UIListContentConfiguration *configuration = [cell defaultContentConfiguration];
    configuration.text = [NSString stringWithFormat:@"场景 %ld · %@ → %@", (long)indexPath.row + 1,
                          FDNavigationBarStyleName(FDNavigationBarSourceStyle(destinationStyle)),
                          FDNavigationBarStyleName(destinationStyle)];
    cell.contentConfiguration = configuration;
    cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    FDNavigationBarDemoPage *page = [[FDNavigationBarDemoPage alloc] initWithDestinationStyle:FDNavigationBarDestinationStyles[indexPath.row] detail:NO];
    [self.navigationController pushViewController:page animated:YES];
}

@end
