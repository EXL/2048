#import <UIKit/UIKit.h>

@class BoardView;

@interface GameViewController : UIViewController <UIAlertViewDelegate, UIActionSheetDelegate> {
	BoardView *_boardView;
	UIBarButtonItem *_menuButton;
	CGPoint _touchStart;
	BOOL _trackingTouch;
}

- (void)saveGameState;

@end
