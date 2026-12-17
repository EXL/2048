#import <UIKit/UIKit.h>

@class GameViewController;

@interface AppDelegate : NSObject <UIApplicationDelegate> {
	UIWindow *_window;
	UINavigationController *_navigationController;
	GameViewController *_gameViewController;
}

@property (nonatomic, retain) UIWindow *window;
@property (nonatomic, retain) UINavigationController *navigationController;
@property (nonatomic, retain) GameViewController *gameViewController;

@end
