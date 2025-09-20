# Tune2Gether – Quick Run Guide

Fast path for collaborators who just cloned the repo.

## 1. Requirements
- Xcode (latest stable)
- Spotify Developer App (Client ID + redirect URI)

## 2. Secrets
Copy example and fill in your Client ID:
```
cp Secrets.xcconfig.example Secrets.xcconfig
open Secrets.xcconfig
```
Set:
```
SPOTIFY_CLIENT_ID = YOUR_REAL_CLIENT_ID
SPOTIFY_REDIRECT_URI = tune2gether://callback
```
Assign `Secrets.xcconfig` to the App target build configurations (Debug at minimum).

## 3. URL Scheme
In the App target Info > URL Types:
- URL Schemes: tune2gether
Redirect in Spotify Dashboard: `tune2gether://callback`

## 4. Run Environment Smoke Check (optional)
```
swift Scripts/environment_smoke_check.swift
```
Should show: `Environment smoke check: OK ...`

## 5. Build & Run
Select scheme `Tune2GetherApp` → iPhone simulator → Run (Cmd+R).
If you see an orange banner, secrets are missing or empty.

## 6. Login
Tap Spotify login → complete OAuth → should land on main tabs.
Re-run: session reused (silent token refresh).

## 7. Proximity (iOS device recommended)
Simulator can’t fully exercise BLE; use a physical device to test Nearby tab.

## 8. Update Festival Dataset (optional)
```
swift Scripts/update_festivals.swift
```
Commit resulting JSON if changed.

## 9. Release Build Guard (CI / Archive)
Add a Run Script Phase (before Archive) in Xcode:
```
${SRCROOT}/Scripts/verify_release_env.sh
```
Fails if required keys missing.

## 10. Tests
```
swift test
```
Includes rolling ID rotation tests + core logic.

## Troubleshooting
- Duplicate @main: Ensure only root-level `Tune2GetherApp.swift` exists.
- Missing Spotify callback: Re-check URL scheme + Spotify dashboard entry.
- Banner persists: Confirm `Secrets.xcconfig` is assigned to the correct configuration.

That’s it. For deeper details see `RunInXcodeGuide.md` or `DEVELOPER.md`.
