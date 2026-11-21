# Nursaat macOS Project Handover & Context

This document is generated for the next AI assistant/agent to seamlessly resume the development and debugging of the Nursaat macOS application.

## 1. Project Overview & Architecture
* **Goal:** Transition Nursaat macOS app to **100% Native Swift/SwiftUI** with real-time settings synchronization between the main app and the SwiftUI Widget extension (`NurSaatWidgetExtension`).
* **Active Codebase Location:** `/Users/azamat/nursaat/nursaat_flutter` (Specifically, macOS native folder is `macos/`).
* **Main Targets:**
  1. `Runner` (The host macOS App written in Swift/SwiftUI, configured modularly under `macos/Runner/`).
  2. `NurSaatWidgetExtension` (The WidgetKit Widget written in SwiftUI, located in `macos/NurSaatWidget/`).

## 2. Completed Work & Successes
* **Font Registration Mismatch Fixed:**
  * PostScript name for `ReemKufi-Regular.ttf` was discovered to be `"ReemKufi"`. Both `CommonComponents.swift` and `NurSaatWidget.swift` were updated to use `"ReemKufi"`, resolving the fallback to system Serif font.
* **Xcode 16 Synchronized Root Group Alignment:**
  * Discovered that the `NurSaatWidget` directory is configured as `PBXFileSystemSynchronizedRootGroup` in `project.pbxproj` (which automatically copies all files in the directory).
  * Manual `PBXBuildFile` additions for `Handjet-Regular.ttf` and `Handjet-Bold.ttf` were removed to prevent the **"Multiple commands produce..."** build error while maintaining automatic copying of the fonts to the Widget resources.
* **App Group Code Configuration:**
  * Originally the App Group was set to `57YKX5YGQ7.group.com.nursaat.nursaatFlutter`, but follow-up signing inspection showed this was the wrong prefix for the actual local signing team.
  * Corrected the macOS App Group identifier globally in entitlements files and Swift files to:
    `65896B2437.group.com.nursaat.nursaatFlutter`.
  * Kept the default target `DEVELOPMENT_TEAM` as `65896B2437` inside `project.pbxproj`; this now matches the TeamIdentifier stamped into the signed Debug app.

## 3. Current Status & Core Problem
* **Build Status:** The project compiles and runs successfully in Debug mode.
* **Active Issue:**
  At runtime, whenever the application attempts to save settings (e.g. clicking the Tasbih button to increment counts, changing selected city, or updating fonts), the macOS Preference Daemon (`cfprefsd`) blocks the operation and prints the following console errors:
  ```
	  Couldn't write values for keys (cityName, fajr, ..., tasbihCount_0, ...) in CFPrefsPlistSource... (Domain: 57YKX5YGQ7.group.com.nursaat.nursaatFlutter, User: kCFPreferencesCurrentUser, ByHost: No, Container: (null), Contents Need Refresh: No ...): setting preferences outside an application's container requires user-preference-write or file-write-data sandbox access
  ```
  * **Cause:**
    The App Sandbox is enabled (`ENABLE_APP_SANDBOX = YES`). Because of this, the OS restricts the app from writing preferences to the shared App Group container unless both targets (`Runner` and `NurSaatWidgetExtension`) are signed with a valid entitlement for the App Group:
    `65896B2437.group.com.nursaat.nursaatFlutter`.
    Since `Container` resolved as `(null)` in the console output, the previous signed app did not have usable App Group access. Verified local evidence pointed to a team mismatch: the Debug `.app` and embedded `.appex` reported `TeamIdentifier=65896B2437`, while the old App Group identifier started with `57YKX5YGQ7`.

* **Verified Signing Evidence (2026-06-17):**
  * `sudo xcode-select -s /Users/azamat/Downloads/Xcode-beta.app/Contents/Developer` was run by the user. `xcodebuild -version` now reports Xcode 27.0 (`27A5194q`).
  * `security find-identity -p codesigning -v` displays `Apple Development: azamatperdeev44@gmail.com (57YKX5YGQ7)`, but certificate inspection shows the actual certificate subject contains `OU=65896B2437`. The OU value is the effective Apple Team Identifier used in codesigning.
  * `codesign -dvvv --entitlements :- ~/Library/Developer/Xcode/DerivedData/Runner-dlulvnrwvsozlgaajnrxgsdexxrv/Build/Products/Debug/Nursaat.app` reports:
    * `Authority=Apple Development: azamatperdeev44@gmail.com (57YKX5YGQ7)`
    * `TeamIdentifier=65896B2437`
    * Old App Group entitlement: `57YKX5YGQ7.group.com.nursaat.nursaatFlutter`
  * The embedded `NurSaatWidgetExtension.appex` reported the same mismatch before the fix.
  * After correcting the App Group prefix to `65896B2437`, `xcodebuild -workspace macos/Runner.xcworkspace -scheme Runner -configuration Debug -destination 'platform=macOS,arch=arm64' -derivedDataPath build/macos-xcode-default -quiet build` exits successfully.
  * New build artifacts at `build/macos-xcode-default/Build/Products/Debug/Nursaat.app` now report:
    * Main app `TeamIdentifier=65896B2437`
    * Main app App Group entitlement: `65896B2437.group.com.nursaat.nursaatFlutter`
    * Widget extension `TeamIdentifier=65896B2437`
    * Widget extension App Group entitlement: `65896B2437.group.com.nursaat.nursaatFlutter`
  * Automated UI click testing was partially blocked by macOS Accessibility permissions for automation tools, but `log show` did not show new `CFPrefsPlistSource`/`Couldn't write values` errors during the launch checks after the signing fix.

## 4. Guidelines for the Next Agent
Please help the user resolve the App Group signing / Sandbox mismatch locally:

### Option A: Guide the user to configure the App Group capability in Xcode (If Paid Developer Account)
Instruct the user to:
1. Open the project in Xcode (`macos/Runner.xcworkspace`).
2. Register the App Group `65896B2437.group.com.nursaat.nursaatFlutter` in their Apple Developer Portal (under **Identifiers > App Groups**), if it is not already available.
3. Associate this App Group with the App IDs for both `com.nursaat.nursaatFlutter` and `com.nursaat.nursaatFlutter.NurSaatWidget`.
4. In Xcode's **Signing & Capabilities** tab for both **Runner** and **NurSaatWidgetExtension** targets, ensure:
   * **Development Team** is set to the team whose identifier is `65896B2437`.
   * **App Groups** is checked and the group `65896B2437.group.com.nursaat.nursaatFlutter` is checked with no red warnings (click **"Repair"** or **"+"** if needed).
5. The signing TeamIdentifier and the Team-ID-prefixed App Group must match. Do not use the `57YKX5YGQ7` display suffix as the App Group prefix unless a future certificate/provisioning setup actually reports `TeamIdentifier=57YKX5YGQ7`.
6. Clean and run the app from Xcode.

### Option B: Local Bypass for Free Developer Account (Personal Team)
If the user is using a Free Developer Account, Xcode does not support App Group capabilities:
1. Guide the user to disable the App Sandbox temporarily for local testing of widget settings synchronization. In Xcode, set **App Sandbox** to **No** (or modify `project.pbxproj` to set `ENABLE_APP_SANDBOX = NO`) for both targets.
2. If Sandbox is disabled, you can write settings to a custom shared local folder like `~/Library/Application Support/Nursaat/settings.json` and read it from both the App and the Widget directly using file reads/writes, completely bypassing `UserDefaults(suiteName:)` sandbox limits.
