#import "SettingsViewController.h"

NSString *const kDefaultsSoundMutedKey       = @"EXL2048_SoundMuted";
NSString *const kDefaultsVibrationEnabledKey = @"EXL2048_VibrationEnabled";

@implementation SettingsViewController

- (id)init {
	self = [super initWithStyle:UITableViewStyleGrouped];
	if (self) {
		self.title = @"Settings";
	}
	return self;
}

- (void)viewDidLoad {
	[super viewDidLoad];

	NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];

	_muteSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
	_muteSwitch.on = [defaults boolForKey:kDefaultsSoundMutedKey];
	[_muteSwitch addTarget:self
					action:@selector(muteSwitchChanged:)
		  forControlEvents:UIControlEventValueChanged];

	_vibrationSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
	_vibrationSwitch.on = [defaults boolForKey:kDefaultsVibrationEnabledKey];
	[_vibrationSwitch addTarget:self
						 action:@selector(vibrationSwitchChanged:)
			   forControlEvents:UIControlEventValueChanged];
}

- (void)muteSwitchChanged:(UISwitch *)sender {
	NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
	[defaults setBool:sender.on forKey:kDefaultsSoundMutedKey];
	[defaults synchronize];
}

- (void)vibrationSwitchChanged:(UISwitch *)sender {
	NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
	[defaults setBool:sender.on forKey:kDefaultsVibrationEnabledKey];
	[defaults synchronize];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
	(void)tableView;
	return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
	(void)tableView;
	(void)section;
	return 2;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
	(void)tableView;
	(void)section;
	return @"Audio & Haptics";
}

- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section {
	(void)tableView;
	(void)section;
	return @"Vibration triggers on tile merges, victory, and game over.";
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
	static NSString *const CellId = @"SettingsCell";
	UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:CellId];
	if (!cell) {
		cell = [[[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault
									   reuseIdentifier:CellId] autorelease];
		cell.selectionStyle = UITableViewCellSelectionStyleNone;
	}

	if (indexPath.row == 0) {
		cell.textLabel.text = @"Mute Sound";
		cell.accessoryView = _muteSwitch;
	} else {
		cell.textLabel.text = @"Vibration";
		cell.accessoryView = _vibrationSwitch;
	}

	return cell;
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
	[_muteSwitch release];
	[_vibrationSwitch release];
	[super dealloc];
}

@end
