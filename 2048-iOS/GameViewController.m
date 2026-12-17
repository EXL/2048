#import "GameViewController.h"
#import "BoardView.h"
#import "SettingsViewController.h"
#include "2048.h"
#import <AudioToolbox/AudioToolbox.h>
#import <math.h>
#import <string.h>

static NSString *const kDefaultsBestScoreKey  = @"EXL2048_BestScore";
static NSString *const kDefaultsBoardKey      = @"EXL2048_BoardArray";
static NSString *const kDefaultsScoreKey      = @"EXL2048_CurrentScore";
static NSString *const kDefaultsWinKey        = @"EXL2048_WinFlag";
static NSString *const kDefaultsLoseKey       = @"EXL2048_LoseFlag";

static NSString *const kManualSaveDateKey     = @"EXL2048_ManualSaveDate";
static NSString *const kManualSaveBoardKey    = @"EXL2048_ManualSaveBoard";
static NSString *const kManualSaveScoreKey    = @"EXL2048_ManualSaveScore";
static NSString *const kManualSaveWinKey      = @"EXL2048_ManualSaveWin";
static NSString *const kManualSaveLoseKey     = @"EXL2048_ManualSaveLose";

enum {
	GameKeyEscape = 27,
	GameKeyLeft   = 1,
	GameKeyRight  = 2,
	GameKeyUp     = 3,
	GameKeyDown   = 4
};

enum {
	GameAlertTagNewGame = 1,
	GameAlertTagWin     = 2,
	GameAlertTagLose    = 3,
	GameAlertTagInfo    = 4
};

@interface GameViewController ()

@property (nonatomic, retain) BoardView *boardView;
@property (nonatomic, retain) UIBarButtonItem *menuButton;

- (void)showInfoAlert:(NSString *)title message:(NSString *)message;
- (void)syncUI;
- (void)restoreGameState;
- (void)saveManualState;
- (void)loadManualState;
- (void)openSettings;
- (void)confirmNewGame;
- (void)showAbout;
- (void)performDirectionKey:(int)keycode;
- (void)playMoveFeedback:(BOOL)mergedOrEnded;

@end

@implementation GameViewController

@synthesize boardView = _boardView;
@synthesize menuButton = _menuButton;

- (void)loadView {
	CGRect appFrame = [[UIScreen mainScreen] applicationFrame];
	BoardView *bv = [[BoardView alloc] initWithFrame:appFrame];
	self.boardView = bv;
	self.view = bv;
	[bv release];
}

- (void)viewDidLoad {
	[super viewDidLoad];

	self.title = @"2048";

	NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
	[defaults registerDefaults:[NSDictionary dictionaryWithObjectsAndKeys:
		[NSNumber numberWithBool:NO],  kDefaultsSoundMutedKey,
		[NSNumber numberWithBool:YES], kDefaultsVibrationEnabledKey,
		nil]];

	UIBarButtonItem *newBtn = [[UIBarButtonItem alloc]
		initWithTitle:@"New"
				style:UIBarButtonItemStyleBordered
			   target:self
			   action:@selector(confirmNewGame)];

	UIBarButtonItem *menuBtn = [[UIBarButtonItem alloc]
		initWithTitle:@"Menu"
				style:UIBarButtonItemStyleBordered
			   target:self
			   action:@selector(showMenu:)];
	self.menuButton = menuBtn;
	[menuBtn release];

	self.navigationItem.leftBarButtonItem = newBtn;
	self.navigationItem.rightBarButtonItem = self.menuButton;
	[newBtn release];

	e_init(GameKeyEscape, GameKeyLeft, GameKeyRight, GameKeyUp, GameKeyDown);
	[self restoreGameState];
	[self syncUI];
}

/* Native UITouch swipe detection works across iOS 3.0 through 6.1 (unlike UISwipeGestureRecognizer which requires iOS 3.2+) */
- (void)touchesBegan:(NSSet *)touches withEvent:(UIEvent *)event {
	(void)event;
	UITouch *touch = [touches anyObject];
	if (touch) {
		_touchStart = [touch locationInView:self.boardView];
		_trackingTouch = YES;
	}
}

- (void)touchesEnded:(NSSet *)touches withEvent:(UIEvent *)event {
	(void)event;
	if (!_trackingTouch) {
		return;
	}
	_trackingTouch = NO;

	UITouch *touch = [touches anyObject];
	if (!touch) {
		return;
	}

	CGPoint endPt = [touch locationInView:self.boardView];
	CGFloat dx = endPt.x - _touchStart.x;
	CGFloat dy = endPt.y - _touchStart.y;
	CGFloat absX = fabsf((float)dx);
	CGFloat absY = fabsf((float)dy);

	if (MAX(absX, absY) < 24.0f) {
		return;
	}

	if (absX > absY) {
		[self performDirectionKey:(dx > 0.0f) ? GameKeyRight : GameKeyLeft];
	} else {
		[self performDirectionKey:(dy > 0.0f) ? GameKeyDown : GameKeyUp];
	}
}

- (void)touchesCancelled:(NSSet *)touches withEvent:(UIEvent *)event {
	(void)touches;
	(void)event;
	_trackingTouch = NO;
}

- (void)playMoveFeedback:(BOOL)mergedOrEnded {
	NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
	if (![defaults boolForKey:kDefaultsSoundMutedKey]) {
		AudioServicesPlaySystemSound(1104);
	}
	if (mergedOrEnded && [defaults boolForKey:kDefaultsVibrationEnabledKey]) {
		AudioServicesPlaySystemSound(kSystemSoundID_Vibrate);
	}
}

- (void)performDirectionKey:(int)keycode {
	int prevBoard[BOARD_SIZE];
	int prevScore = e_score;
	int prevWin = e_win;
	int prevLose = e_lose;
	memcpy(prevBoard, e_board, sizeof(prevBoard));

	e_key(keycode);

	if (memcmp(prevBoard, e_board, sizeof(prevBoard)) != 0 || e_win != prevWin || e_lose != prevLose) {
		BOOL mergedOrEnded = (e_score != prevScore) || (e_win != prevWin) || (e_lose != prevLose);
		[self playMoveFeedback:mergedOrEnded];
		[self syncUI];
		[self saveGameState];

		if (e_win && !prevWin) {
			UIAlertView *alert = [[UIAlertView alloc]
				initWithTitle:@"You Won!"
					  message:[NSString stringWithFormat:@"2048 tile reached!\nScore: %d", e_score]
					 delegate:self
			cancelButtonTitle:@"OK"
			otherButtonTitles:@"New Game", nil];
			alert.tag = GameAlertTagWin;
			[alert show];
			[alert release];
		} else if (e_lose && !prevLose) {
			UIAlertView *alert = [[UIAlertView alloc]
				initWithTitle:@"Game Over!"
					  message:[NSString stringWithFormat:@"No valid moves remain.\nFinal Score: %d", e_score]
					 delegate:self
			cancelButtonTitle:@"OK"
			otherButtonTitles:@"New Game", nil];
			alert.tag = GameAlertTagLose;
			[alert show];
			[alert release];
		}
	}
}

- (void)showMenu:(id)sender {
	(void)sender;
	UIActionSheet *sheet = [[UIActionSheet alloc]
		initWithTitle:@"2048 Menu"
			 delegate:self
	cancelButtonTitle:@"Cancel"
destructiveButtonTitle:@"New Game"
	otherButtonTitles:@"Save State", @"Load State", @"Settings", @"About", nil];

	if (UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad &&
		[sheet respondsToSelector:@selector(showFromBarButtonItem:animated:)]) {
		[sheet showFromBarButtonItem:self.menuButton animated:YES];
	} else {
		[sheet showInView:self.view];
	}
	[sheet release];
}

- (void)actionSheet:(UIActionSheet *)actionSheet clickedButtonAtIndex:(NSInteger)buttonIndex {
	(void)actionSheet;
	switch (buttonIndex) {
		case 0:
			[self confirmNewGame];
			break;
		case 1:
			[self saveManualState];
			break;
		case 2:
			[self loadManualState];
			break;
		case 3:
			[self openSettings];
			break;
		case 4:
			[self showAbout];
			break;
		default:
			break;
	}
}

- (void)openSettings {
	SettingsViewController *settingsVC = [[SettingsViewController alloc] init];
	[self.navigationController pushViewController:settingsVC animated:YES];
	[settingsVC release];
}

- (void)saveManualState {
	NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
	NSMutableArray *cells = [NSMutableArray arrayWithCapacity:BOARD_SIZE];
	for (int i = 0; i < BOARD_SIZE; ++i) {
		[cells addObject:[NSNumber numberWithInt:e_board[i]]];
	}

	NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
	[formatter setDateStyle:NSDateFormatterMediumStyle];
	[formatter setTimeStyle:NSDateFormatterShortStyle];
	NSString *dateStr = [formatter stringFromDate:[NSDate date]];
	[formatter release];

	[defaults setObject:dateStr forKey:kManualSaveDateKey];
	[defaults setObject:cells forKey:kManualSaveBoardKey];
	[defaults setInteger:(NSInteger)e_score forKey:kManualSaveScoreKey];
	[defaults setInteger:(NSInteger)e_win forKey:kManualSaveWinKey];
	[defaults setInteger:(NSInteger)e_lose forKey:kManualSaveLoseKey];

	if ([defaults synchronize]) {
		[self showInfoAlert:@"Game Saved!"
					message:[NSString stringWithFormat:@"State saved on %@\nScore: %d", dateStr, e_score]];
	} else {
		[self showInfoAlert:@"Save Error!"
					message:@"Unable to persist game state to user defaults."];
	}
}

- (void)loadManualState {
	NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
	NSArray *savedBoard = [defaults arrayForKey:kManualSaveBoardKey];
	NSString *dateStr = [defaults stringForKey:kManualSaveDateKey];

	if (!savedBoard || [savedBoard count] != BOARD_SIZE || !dateStr) {
		[self showInfoAlert:@"Load Error!"
					message:@"No saved game state found. Use Save State first."];
		return;
	}

	for (int i = 0; i < BOARD_SIZE; ++i) {
		e_board[i] = [[savedBoard objectAtIndex:(NSUInteger)i] intValue];
	}
	e_score = (int)[defaults integerForKey:kManualSaveScoreKey];
	e_win = (int)[defaults integerForKey:kManualSaveWinKey];
	e_lose = (int)[defaults integerForKey:kManualSaveLoseKey];

	[self playMoveFeedback:NO];
	[self syncUI];
	[self saveGameState];

	[self showInfoAlert:@"Game Loaded!"
				message:[NSString stringWithFormat:@"Restored state from %@\nScore: %d", dateStr, e_score]];
}

- (void)confirmNewGame {
	UIAlertView *alert = [[UIAlertView alloc]
		initWithTitle:@"Start New Game?"
			  message:@"Your current board progress will be reset."
			 delegate:self
	cancelButtonTitle:@"Cancel"
	otherButtonTitles:@"New Game", nil];
	alert.tag = GameAlertTagNewGame;
	[alert show];
	[alert release];
}

- (void)showAbout {
	[self showInfoAlert:@"2048-iOS"
				message:@"Port for EXL/2048 using upstream src/2048.c + UIKit/CoreGraphics, built with Theos for iOS 3.0 - 6.1 (armv7 / armv7s)."];
}

- (void)showInfoAlert:(NSString *)title message:(NSString *)message {
	UIAlertView *alert = [[UIAlertView alloc]
		initWithTitle:title
			  message:message
			 delegate:self
	cancelButtonTitle:@"OK"
	otherButtonTitles:nil];
	alert.tag = GameAlertTagInfo;
	[alert show];
	[alert release];
}

- (void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex {
	if (alertView.tag == GameAlertTagNewGame && buttonIndex == 1) {
		e_key(GameKeyEscape);
		[self syncUI];
		[self saveGameState];
	} else if ((alertView.tag == GameAlertTagWin || alertView.tag == GameAlertTagLose) && buttonIndex == 1) {
		e_key(GameKeyEscape);
		[self syncUI];
		[self saveGameState];
	}
}

- (void)syncUI {
	NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
	NSInteger best = [defaults integerForKey:kDefaultsBestScoreKey];
	if ((NSInteger)e_score > best) {
		best = (NSInteger)e_score;
		[defaults setInteger:best forKey:kDefaultsBestScoreKey];
	}
	self.boardView.bestScore = best;
	[self.boardView setNeedsDisplay];
}

- (void)saveGameState {
	NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
	NSMutableArray *cells = [NSMutableArray arrayWithCapacity:BOARD_SIZE];
	for (int i = 0; i < BOARD_SIZE; ++i) {
		[cells addObject:[NSNumber numberWithInt:e_board[i]]];
	}
	[defaults setObject:cells forKey:kDefaultsBoardKey];
	[defaults setInteger:(NSInteger)e_score forKey:kDefaultsScoreKey];
	[defaults setInteger:(NSInteger)e_win forKey:kDefaultsWinKey];
	[defaults setInteger:(NSInteger)e_lose forKey:kDefaultsLoseKey];
	[defaults synchronize];
}

- (void)restoreGameState {
	NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
	NSArray *savedBoard = [defaults arrayForKey:kDefaultsBoardKey];
	if (savedBoard && [savedBoard count] == BOARD_SIZE) {
		int nonZero = 0;
		for (int i = 0; i < BOARD_SIZE; ++i) {
			int val = [[savedBoard objectAtIndex:(NSUInteger)i] intValue];
			e_board[i] = val;
			if (val > 0) {
				nonZero++;
			}
		}
		if (nonZero > 0) {
			e_score = (int)[defaults integerForKey:kDefaultsScoreKey];
			e_win = (int)[defaults integerForKey:kDefaultsWinKey];
			e_lose = (int)[defaults integerForKey:kDefaultsLoseKey];
		}
	}
}

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation {
	return (interfaceOrientation == UIInterfaceOrientationPortrait);
}
#pragma clang diagnostic pop

- (BOOL)shouldAutorotate {
	return YES;
}

- (NSUInteger)supportedInterfaceOrientations {
	return UIInterfaceOrientationMaskPortrait;
}

- (void)dealloc {
	[_menuButton release];
	[_boardView release];
	[super dealloc];
}

@end
