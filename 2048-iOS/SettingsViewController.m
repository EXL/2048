#import "SettingsViewController.h"

NSString *const kDefaultsSoundMutedKey       = @"EXL2048_SoundMuted";
NSString *const kDefaultsVibrationEnabledKey = @"EXL2048_VibrationEnabled";

static BOOL sSettingsInitialized = NO;
static BOOL sSoundMuted          = NO;
static BOOL sVibrationEnabled    = YES;

@implementation SettingsViewController

+ (void)registerDefaultSettings {
	NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
	[defaults registerDefaults:[NSDictionary dictionaryWithObjectsAndKeys:
		[NSNumber numberWithBool:NO],  kDefaultsSoundMutedKey,
		[NSNumber numberWithBool:YES], kDefaultsVibrationEnabledKey,
		nil]];

	if (!sSettingsInitialized) {
		id muteObj = [defaults objectForKey:kDefaultsSoundMutedKey];
		id vibeObj = [defaults objectForKey:kDefaultsVibrationEnabledKey];
		sSoundMuted = muteObj ? [muteObj boolValue] : NO;
		sVibrationEnabled = vibeObj ? [vibeObj boolValue] : YES;
		sSettingsInitialized = YES;
	}
}

+ (BOOL)isSoundMuted {
	[self registerDefaultSettings];
	return sSoundMuted;
}

+ (BOOL)isVibrationEnabled {
	[self registerDefaultSettings];
	return sVibrationEnabled;
}

+ (void)setSoundMuted:(BOOL)muted {
	[self registerDefaultSettings];
	sSoundMuted = muted;
	NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
	[defaults setBool:muted forKey:kDefaultsSoundMutedKey];
	[defaults synchronize];
}

+ (void)setVibrationEnabled:(BOOL)enabled {
	[self registerDefaultSettings];
	sVibrationEnabled = enabled;
	NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
	[defaults setBool:enabled forKey:kDefaultsVibrationEnabledKey];
	[defaults synchronize];
}

- (id)init {
	self = [super initWithStyle:UITableViewStyleGrouped];
	if (self) {
		self.title = @"Settings";
	}
	return self;
}

- (void)viewDidLoad {
	[super viewDidLoad];

	[SettingsViewController registerDefaultSettings];

	_muteSwitch = [[UISwitch alloc] init];
	_muteSwitch.on = [SettingsViewController isSoundMuted];
	[_muteSwitch addTarget:self
					action:@selector(muteSwitchChanged:)
		  forControlEvents:UIControlEventValueChanged];

	_vibrationSwitch = [[UISwitch alloc] init];
	_vibrationSwitch.on = [SettingsViewController isVibrationEnabled];
	[_vibrationSwitch addTarget:self
						 action:@selector(vibrationSwitchChanged:)
			   forControlEvents:UIControlEventValueChanged];
}

- (void)viewWillAppear:(BOOL)animated {
	[super viewWillAppear:animated];
	_muteSwitch.on = [SettingsViewController isSoundMuted];
	_vibrationSwitch.on = [SettingsViewController isVibrationEnabled];
}

- (void)viewWillDisappear:(BOOL)animated {
	[super viewWillDisappear:animated];
	if (_muteSwitch) {
		[SettingsViewController setSoundMuted:_muteSwitch.on];
	}
	if (_vibrationSwitch) {
		[SettingsViewController setVibrationEnabled:_vibrationSwitch.on];
	}
}

- (void)muteSwitchChanged:(UISwitch *)sender {
	[SettingsViewController setSoundMuted:sender.on];
}

- (void)vibrationSwitchChanged:(UISwitch *)sender {
	[SettingsViewController setVibrationEnabled:sender.on];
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
