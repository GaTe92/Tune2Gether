# Owner / Launch Tasks

This checklist lists the actions you (as project owner) must complete outside the codebase for a compliant App Store submission and sustainable operations.

## 1. Legal & Policy
- [ ] Replace placeholders in `PrivacyPolicy.md` (controller name, jurisdiction, contact email)
- [ ] Replace placeholders in `TermsOfUse.md` (entity, governing law, liability cap if different)
- [ ] Host both docs on stable HTTPS URLs (add to App Store listing + in-app links)
- [ ] Obtain legal review (privacy + liability + trademark) before public release
- [ ] Keep CHANGELOG with dates for any privacy-impacting change

## 2. Branding & Attribution
- [ ] Add Spotify attribution per brand guidelines (logo usage if desired)
- [ ] Verify no festival brand assets (logos) used without permission
- [ ] Decide on app icon final design (confirm no trademark conflicts)

## 3. Operational Emails / Support
- [ ] Set up dedicated inboxes: privacy@ / legal@ / support@
- [ ] Draft response templates (data access / deletion / general support)

## 4. App Store Configuration
- [ ] Prepare screenshots (show profile, matches, festivals, proximity)
- [ ] Write Promotional Text avoiding claims of precise distance
- [ ] Set Age Rating (>=13; no user-generated content currently)
- [ ] Provide usage descriptions in Info.plist (Bluetooth, Motion) with clear, user-friendly text

## 5. Data & Privacy Practices (Apple Form)
- [ ] Declare only data types actually collected (top artists/tracks processed locally; no tracking)
- [ ] Mark data NOT linked to user & NOT used for tracking (if accurate)

## 6. Security / Privacy Hygiene
- [ ] Confirm no secrets (client secret) are embedded (PKCE only)
- [ ] Run log review to ensure no PII or raw tokens
- [ ] Verify Keychain access groups minimal

## 7. Accessibility (Manual Audit)
- [ ] VoiceOver reading order on main tabs
- [ ] Dynamic Type large sizes (no truncation)
- [ ] Sufficient color contrast (spot check) 

## 8. Pre-Submission Functional Tests
- [ ] Spotify auth success + logout + re-login
- [ ] Taste recompute after 5+ min TTL or manual cache invalidation
- [ ] Matching accuracy sanity check (two synthetic friend profiles)
- [ ] Proximity + direction feature with two physical devices (airplane mode except Bluetooth) 
- [ ] Event recommendation relevance sanity check

## 9. Post-Launch Monitoring Plan (Optional Future)
- [ ] Decide if adding crash reporting (requires policy update)
- [ ] Plan minimal metrics (retry counts) – ensure anonymization

## 10. Roadmap Decisions
- [ ] Friend invitation backend vs. local-only stub
- [ ] Extend to multi-provider music sources?
- [ ] Playlist generation feature scope

## 11. Run Instructions (Detailed)

### Prerequisites
* macOS with latest Xcode (for iOS build) OR CI Mac runner for `swift build`/`swift test`.
* A registered Spotify Developer App (Client ID + redirect URI `tune2gether://callback`).

### With Xcode (Full Flow)
1. Clone repository.
2. Open the package (Xcode auto-creates a workspace view).
3. Create (if missing) an App target referencing the Core + Features targets.
4. In Target > Info > URL Types add:
	* Identifier: `tune2gether-callback`
	* URL Schemes: `tune2gether`
5. Create `Secrets.xcconfig` (excluded from VCS) with:
	```
	SPOTIFY_CLIENT_ID=your_client_id
	SPOTIFY_REDIRECT_URI=tune2gether://callback
	```
	Add to target Build Settings > Based on Configuration File.
6. Ensure Bluetooth capability (if needed add description strings to Info.plist):
	* `NSBluetoothAlwaysUsageDescription` = "Used for discovering nearby friends via anonymous signals."
	* `NSMotionUsageDescription` (if advanced heading) = "Used to provide optional direction estimation to nearby friends."
7. Build & Run on a physical device (proximity & heading need real hardware).
8. Authenticate with Spotify; verify profile & matches load; test group events.

### CLI (Headless) – Library & Tests
```bash
swift build
swift test
```
Notes: No executable target yet; add a small demo app or use SwiftUI Preview in Xcode for UI. Proximity BLE not exercised via tests.

### Running Without Spotify (Mock Mode – Optional Future)
Implement mock `SpotifyAPIProtocol` returning fixture artists/tracks and inject into `TasteProfileService` for offline UI demos.

### Troubleshooting
| Symptom | Action |
|---------|-------|
| OAuth redirect fails | Confirm URL scheme & redirect URI match exactly (case-sensitive). |
| Empty taste profile | Ensure scopes include `user-top-read`; retry after some listening history exists. |
| No nearby peers | Test with second device; verify Bluetooth enabled; airplane mode (except BT) acceptable. |
| Direction arrow missing | Enable feature flag `advancedHeading` / `proximityDirection` in Debug Flags view. |

### Clean Local Data
Use Legal screen > Clear Local Data (or reinstall) to reset tokens, cache, friends, flags.

---
Will expand with full step-by-step once Developer & Architecture docs are updated.
