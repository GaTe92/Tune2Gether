# Tune2Gether – First Time Xcode Run Guide

This guide walks you (a first‑time Xcode user) through running the iOS app in the simulator.

---

## 1. Prerequisites
- macOS with the latest Xcode (App Store or Apple Developer download).
- A Spotify Developer account (to obtain a Client ID).
- This repository cloned locally.

Command (if you haven’t cloned yet):
```
git clone <YOUR_REPO_URL> Tune2Gether
cd Tune2Gether
```

---

## 2. Fix Package.swift (Important)
Ensure `Package.swift` matches the provided version (three library products: Core, Features, AppSupport, with iOS 17 / macOS 13 platforms).

Optional sanity:
```
swift package describe
```
Should list the three targets without errors.

---

## 3. Create / Open a Workspace (Recommended)
A workspace lets Xcode manage both:
- The Swift Package (libraries).
- The iOS App target (executable).

Steps:
1. Open Xcode.
2. File > New > Workspace… Name it: `Tune2Gether`.
3. Save at the repository root (same folder containing Package.swift).
4. In Project Navigator: Right‑click workspace name > “Add Files to ‘Tune2Gether’…”
5. Select the repository folder (so `Package.swift` appears).

---

## 4. Create the iOS App Target
1. File > New > Project…
2. iOS tab > App > Next.
3. Product Name: `Tune2GetherApp` (or similar).
4. Interface: SwiftUI. Language: Swift.
5. Uncheck “Include Tests” (optional).
6. Save inside the workspace folder.
7. Project > Targets > General:
   - iOS Deployment Target: 17.0.
8. Delete default `ContentView.swift` and the default `@main` App file.

---

## 5. Add the Swift Package Libraries to the App Target
1. Select the App target > General.
2. Frameworks, Libraries, and Embedded Content > “+” > “Add Package…”
3. “Add Local…” → select repo root.
4. Add `Core`, `Features`, `AppSupport`.

---

## 6. App Entry Point (@main)
The repository already includes a top‑level `Tune2GetherApp.swift` (at repo root) that serves as the **only** `@main` entry. It:
- Configures dependencies (auth, taste profile, network monitor)
- Validates required environment keys (currently `SPOTIFY_CLIENT_ID`)
- Shows an orange banner if secrets are missing
- Presents `AppFlowView` (which handles onboarding + main tabs)

Actions:
1. Make sure the file `Tune2GetherApp.swift` is added to your App target (select the file → File Inspector → Target Membership: only the iOS App target checked).
2. Do NOT create another `@main` file. If Xcode auto‑generated one when you created the project, delete that duplicate.

If you ever need to recreate it, its structure (simplified) looks like:
```swift
@main
struct Tune2GetherApp: App {
    var body: some Scene {
        WindowGroup { /* AppFlowView with overlays */ }
    }
}
```

You will also notice an orange banner at the top on first launch if `SPOTIFY_CLIENT_ID` is not configured – this is intentional developer feedback.

---

## 7. Internal Package Views (FYI)
The package exposes reusable feature views, but the top‑level app directly hosts `AppFlowView` (onboarding + main tabs). You usually do **not** need to modify internal views for a first run.

---

## 8. Configure URL Scheme (Spotify Redirect)
1. Select the App target > Info tab.
2. URL Types > “+”.
3. Identifier: Tune2GetherURL
4. URL Schemes: tune2gether
5. Save.

Your Spotify redirect URI must be:
```
tune2gether://callback
```
Add it in your Spotify Dashboard (App settings) under Redirect URIs.

---

## 9. Add Info.plist Usage Descriptions
Still in Info tab (or open Info.plist as source):
Add:
- NSBluetoothAlwaysUsageDescription = "Used to discover nearby friends at events."
- NSMotionUsageDescription = "Used to refine direction toward nearby friends."
(Do NOT add tracking description unless you add tracking.)

---

## 10. Secrets (Spotify Client ID) & Environment Banner
At repo root you have a `Secrets.xcconfig.example`. Copy it:
```
cp Secrets.xcconfig.example Secrets.xcconfig
```
Edit `Secrets.xcconfig`:
```
SPOTIFY_CLIENT_ID = YOUR_REAL_CLIENT_ID
SPOTIFY_REDIRECT_URI = tune2gether://callback
```
In Xcode:
- Select the App project > Build Settings.
- Find “Configurations” or search for “xcconfig”.
- Assign `Secrets.xcconfig` to Debug & Release (or just Debug first).

Run once *before* adding secrets: you should see an orange banner listing `SPOTIFY_CLIENT_ID` as missing. After configuring `Secrets.xcconfig`, rebuild and the banner should disappear.

---

## 11. Clean & Resolve Packages
In Xcode:
- File > Packages > Reset Package Caches
- Product > Clean Build Folder (Shift + Cmd + K)

---

## 12. (Optional) Environment Smoke Script
Before first run you can verify required environment keys on the command line:
```
swift Scripts/environment_smoke_check.swift
```
If it prints "OK" you’re good. If it errors, fix the listed keys.

## 13. Select Scheme & Run
1. Scheme dropdown (toolbar) → pick “Tune2GetherApp” (NOT “My Mac”).
2. Device → pick an iPhone simulator (e.g., iPhone 15).
3. Press Run (Cmd + R).
4. First launch: tap Spotify login, complete OAuth, return to app.

---

## 14. Basic Validation
- Profile loads (top artists/tracks appear after a moment).
- Events list displays.
- Add a second dummy friend (if UI present) or proceed with proximity.
- Proximity: enable the feature toggle (if present) on two simulators/devices (note: Bluetooth scanning won’t work between two simulators—requires at least one real device).

---

## 15. Common Issues & Fixes
Issue: “No such module Core”
- Cause: Package not added to target.
- Fix: Re-add local package; confirm product libraries linked.

Issue: “duplicate @main”
- Cause: Another @main still inside package sources.
- Fix: Search for “@main” (Cmd+Shift+F). Only the app target file should appear.

Issue: Spotify redirect fails
- Cause: URL scheme mismatch or not added in Spotify dashboard.
- Fix: Double-check scheme (tune2gether), re-add in Spotify console.

Issue: Bluetooth permission alert missing
- Cause: Usage description not in Info.plist.
- Fix: Re-add NSBluetoothAlwaysUsageDescription.

---

## 16. Optional: Run Unit Tests
Tests focus on logic (Core / Features).  
Select a test scheme or just run:
Product > Test (Cmd + U)

---

## 17. Updating Festivals Dataset
To refresh (if the script exists):
```
swift Scripts/update_festivals.swift
```
Commit the updated JSON.

---

## 18. Logging / Debug Flags
If you have a debug flags view:
- Look for “Debug / Feature Flags” screen in the app (often via a hidden gesture or tab in debug builds).

---

## 19. Clean Rebuild If Stuck
Exit Xcode, remove DerivedData:
```
rm -rf ~/Library/Developer/Xcode/DerivedData
```
Reopen workspace, clean, build again.

---

## 20. Summary Quick Checklist
[x] Fixed Package.swift  
[x] Created iOS App target & root `Tune2GetherApp.swift` present  
[x] Only one `@main` (root-level)  
[ ] URL scheme tune2gether + Spotify redirect configured  
[ ] Secrets.xcconfig with Client ID (banner disappears)  
[ ] Info.plist usage descriptions (Bluetooth, Motion)  
[ ] (Optional) Environment smoke script passes  
[ ] Scheme = Tune2GetherApp (iOS)  
[ ] Build & run on simulator (login works)  

You’re ready. Reach out if you want a short “troubleshooting-only” version later.