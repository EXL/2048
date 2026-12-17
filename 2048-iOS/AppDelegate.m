#import "AppDelegate.h"
#import "GameViewController.h"

@implementation AppDelegate

@synthesize window = _window;
@synthesize navigationController = _navigationController;
@synthesize gameViewController = _gameViewController;

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
	(void)application;
	(void)launchOptions;

	UIWindow *win = [[UIWindow alloc] initWithFrame:[[UIScreen mainScreen] bounds]];
	self.window = win;
	[win release];

	GameViewController *gvc = [[GameViewController alloc] init];
	self.gameViewController = gvc;
	[gvc release];

	UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:self.gameViewController];
	nav.navigationBar.barStyle = UIBarStyleBlack;
	nav.navigationBar.tintColor = [UIColor colorWithRed:0.46f green:0.43f blue:0.39f alpha:1.0f];
	self.navigationController = nav;
	[nav release];

	/* rootViewController requires iOS 4.0+; fall back to addSubview on iOS 3.x */
	if ([self.window respondsToSelector:@selector(setRootViewController:)]) {
		self.window.rootViewController = self.navigationController;
	} else {
		[self.window addSubview:self.navigationController.view];
	}
	[self.window makeKeyAndVisible];

	return YES;
}

- (void)applicationWillResignActive:(UIApplication *)application {
	(void)application;
	[self.gameViewController saveGameState];
}

- (void)applicationDidEnterBackground:(UIApplication *)application {
	(void)application;
	[self.gameViewController saveGameState];
}

- (void)applicationWillTerminate:(UIApplication *)application {
	(void)application;
	[self.gameViewController saveGameState];
}

- (void)dealloc {
	[_gameViewController release];
	[_navigationController release];
	[_window release];
	[super dealloc];
}

@end
