2048-iOS
========

Native iOS (`3.0` to `6.1`, `armv7` + `armv7s`) port of **2048** for [EXL/2048](https://github.com/EXL/2048), built with Theos against the iPhoneOS 6.1 SDK and linked directly against the shared upstream `../src/2048.c` and `../src/2048.h` core engine.

## Features

* **iOS 3.0 – 6.1 Compatibility**: Uses Manual Reference Counting (`-fno-objc-arc`), `NSAutoreleasePool`, `UITouch` swipe detection, and pure `CoreGraphics` rounded-rect paths (`CGContextAddArcToPoint`) so the binary runs cleanly on iPhone OS 3.0 through iOS 6.1.
* **Menu (`UIActionSheet`)**: Accessible from the top-right **Menu** bar button (`showFromBarButtonItem:` on iPad and `showInView:` on iPhone).
* **Save State / Load State**: Manual checkpoint persistence in `NSUserDefaults` (`e_board`, `e_score`, `e_win`, `e_lose`, and formatted save timestamp), plus automatic session resume.
* **Settings (`SettingsViewController`)**: Grouped `UITableView` preferences for **Mute Sound** (`AudioServicesPlaySystemSound(1104)`) and **Vibration** (`kSystemSoundID_Vibrate` on tile merges, win, and game over).
* **Universal iOS Icons**: Complete Home Screen, Settings, and Spotlight icon set for non-Retina and Retina iPhone and iPad devices:
  * `Icon.png` (`57x57`, iPhone) & `Icon@2x.png` (`114x114`, iPhone Retina)
  * `Icon-72.png` (`72x72`, iPad) & `Icon-72@2x.png` (`144x144`, iPad Retina)
  * `Icon-Small.png` (`29x29`, iPhone Spotlight/Settings & iPad Settings) & `Icon-Small@2x.png` (`58x58`, Retina)
  * `Icon-Small-50.png` (`50x50`, iPad Spotlight) & `Icon-Small-50@2x.png` (`100x100`, iPad Retina Spotlight)

## Repository Layout

Place this directory directly under the root of `EXL/2048`:

```text
2048/
├── src/
│   ├── 2048.c
│   └── 2048.h
└── 2048-iOS/
    ├── Makefile
    ├── control
    ├── ReadMe.md
    ├── main.m
    ├── AppDelegate.h / AppDelegate.m
    ├── BoardView.h / BoardView.m
    ├── GameViewController.h / GameViewController.m
    ├── SettingsViewController.h / SettingsViewController.m
    └── Resources/
        ├── Info.plist
        ├── Icon.png / Icon@2x.png
        ├── Icon-72.png / Icon-72@2x.png
        ├── Icon-Small.png / Icon-Small@2x.png
        └── Icon-Small-50.png / Icon-Small-50@2x.png
```

## Build & Package with Theos

1. Ensure `$THEOS` is configured and `iPhoneOS6.1.sdk` is present in `$THEOS/sdks/`.
2. Build the fat `armv7 + armv7s` `.app` bundle and Cydia `.deb` package from `2048-iOS/`:
   ```sh
   cd 2048-iOS
   make clean package
   ```
3. Install directly onto a jailbroken iOS device over SSH:
   ```sh
   THEOS_DEVICE_IP=192.168.1.50 make package install
   ```

## Compatibility

* **Architectures:** `armv7 armv7s` (iPhone 3GS, 4, 4S, 5; iPad 1/2/3/4/mini; iPod touch 3G/4G/5G)
* **SDK & Deployment Target:** `TARGET = iphone:clang:6.1:3.0` (iOS 3.0 through iOS 6.1)
* **Frameworks:** `UIKit`, `Foundation`, `CoreGraphics`, `AudioToolbox`

## Credits

* Original game engine: [EXL/2048](https://github.com/EXL/2048)
* iOS port: Farid Irwan ([@farid1991](https://github.com/farid1991))
* Build system: [Theos](https://theos.dev/)