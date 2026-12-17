#import <UIKit/UIKit.h>

extern NSString *const kDefaultsSoundMutedKey;
extern NSString *const kDefaultsVibrationEnabledKey;

@interface SettingsViewController : UITableViewController {
	UISwitch *_muteSwitch;
	UISwitch *_vibrationSwitch;
}

@end
