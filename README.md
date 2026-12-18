# DonQuixote-R: clear com.apple.quarantine and re-sign app bundle

![Platform](https://img.shields.io/badge/macOS-15.0%2B-orange.svg)
![Architecture](https://img.shields.io/badge/Apple%20Silicon-arm64-lightgrey.svg)
![Swift](https://img.shields.io/badge/Swift-5%2B-F05138.svg)
![Xcode](https://img.shields.io/badge/Xcode-15%2B-blue.svg)
![Downloads](https://img.shields.io/github/downloads/ITGower/DonQuixote_R/total?style=flat&label=Downloads)

**DonQuixote-R** is a lightweight SwiftUI application for macOS that removes the `com.apple.quarantine` extended attribute from files downloaded from the Internet. Works by accepting files via drag and drop onto the app window.

| Main Window |
|:----|
| ![Main Window](Images/Main-window.png) |

## Installation

1. Download the latest `.dmg` (`universal`, `arm64`, or `x86_64`) from the [Releases](https://github.com/ITGower/DonQuixote_R/releases) page.
2. Open the `.dmg` image and drag **DonQuixote-R** into the **Applications** folder.

| DMG Installer |
|:----|
| ![DMG Installer](Images/DMG-installer.png) |

### Quarantine attribute removal

Instead of displaying and manually editing extended attributes via Terminal, **DonQuixote-R** performs a single task: quickly removes `com.apple.quarantine` from files downloaded from the Internet so that they can be opened in macOS without Gatekeeper issues.

### Digital re-sign (optional)

You can also optionally digitally self-sign *ad-hoc* an app (and the Sparkle framework) by replacing its certificate.
This is especially useful if, when trying to run an app for the first time even after removing the `com.apple.quarantine` attribute, the app crashes with a Sparkle-related error.
This option is equivalent to running these commands:

```bash
codesign --force --deep --sign - \
  <App-name>.app/Contents/Frameworks/Sparkle.framework

codesign --force --deep --sign - \
  <App-name>.app
```

**Note**: This is not necessary or recommended for apps digitally signed with an Apple Developer ID.

### ![Architecture](https://img.shields.io/badge/macOS-Universal%20(arm64%20%7C%20x86__64)-lightgrey.svg)


If the file dragged onto the window is an `.app`, a macOS executable, or a library, **DonQuixote-R** runs `lipo -archs` on the binary. The architecture result (e.g., `Intel (x86_64) and Silicon (arm64)`, `Only Intel`, or `Only Silicon`) is shown in the success alert message. For multiple-file drops, no architecture info is shown. Non-binary files (plain documents, scripts, etc.) silently return nothing.

| Screenshots |
|:----|
| ![Success Alert](Images/Success-alert.png) |
| ![Language Selector](Images/Language-selector.png) |

## Features

- Drop files onto the app window to instantly remove the `com.apple.quarantine` attribute
- Optional checkbox (`Re-sign app and Sparkle`) to ad-hoc re-sign app bundles after removing quarantine
- Automatic architecture detection (`Intel (x86_64)` / `Silicon (arm64)`) for macOS binary files
- Built natively with Swift and SwiftUI
- Proper error handling (whether the quarantine attribute exists or not)
- Supports all file types including `.app` bundles, executables, and libraries
- Built-in localization (`Localizable.xcstrings`) with **6 languages**: English, Français, Deutsch, Italiano, **Русский**, and Español
- Quick language selector: `Language` > `Select language` in the menubar or `⌘ + L` keyboard shortcut

## Usage

1. Launch **DonQuixote-R** to open the main window.
2. Drag and drop files downloaded from the Internet onto the app window.
3. The quarantine attribute (if it exists) will be automatically removed.
4. *(Optional)* Enable the **Re-sign app and Sparkle** checkbox before dropping files to run ad-hoc `codesign` on `Sparkle.framework` and the app bundle.
5. View the confirmation alert with processing details.
6. The app automatically quits 5 seconds after displaying a success alert.

## Building from Source

1. Clone or download this repository.
2. Open `DonQuixote-R.xcodeproj` in Xcode.
3. Build and run the project (`⌘ + R`).

## Requirements

- macOS 15.0 or later
- Apple Silicon (arm64) or Intel (x86_64)
- Xcode 15.0 or later (for building from source)

## First Run Note

Since **DonQuixote-R** is ad-hoc signed (*Sign to Run Locally*), macOS Gatekeeper may show a warning on the very first launch if downloaded from the Internet. To allow it to run:

1. Open **Terminal**.
2. Type `sudo xattr -cr ` (with a trailing space).
3. Drag and drop `DonQuixote-R.app` into the Terminal window and press **Enter**.

*(This step is not required if you compile the app yourself using Xcode).*

## Credits

Created by **opusiT** based on [Xattr-remove](https://github.com) by perez987 and related open-source projects:

