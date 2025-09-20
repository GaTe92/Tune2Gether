# App Store Submission Checklist (Test Launch Prep)

## 0. Immediate Owner To‑Do (Must Complete Before First TestFlight to Friends)
- [ ] Fill real contact email & controller/entity name in `PrivacyPolicy.md` & `TermsOfUse.md` (or create `TermsOfUse.md` if only TERMS.md placeholder)
- [ ] Host Privacy Policy & Terms at stable HTTPS URLs (GitHub Pages / simple site) and update App Store record URLs
- [ ] Create `Secrets.xcconfig.example` with `SPOTIFY_CLIENT_ID=` and instructions; ensure real file ignored by VCS
- [ ] Set `EnvironmentConfig.spotifyClientID` via xcconfig (verify non-empty in beta build)
- [ ] Add URL Scheme: `tune2gether` (redirect `tune2gether://callback`) to Info.plist
- [ ] Confirm Info.plist usage strings (Bluetooth, Motion (only if advanced heading flag used)) have final user-friendly copy
- [ ] Provide production-quality app icon (no Spotify/trademarked marks)
- [ ] Run full token refresh / logout / re-login sanity (if refresh implemented; else document manual re-auth flow in Review Notes)
- [ ] Two-device proximity smoke test (IDs rotate, no crash toggling flags)
- [ ] Group recommendation flow returns non-empty events for at least one small friend set
- [ ] Manual log audit: no tokens / emails / raw JSON with PII
- [ ] Accessibility pass: VoiceOver order + largest Dynamic Type sizes (no truncation)
- [ ] Final screenshot set captured (matching list below)
- [ ] Draft internal tester instructions (how to add friends locally; mention no backend yet)

## 1. Metadata
- App Name: Tune2Gether
- Subtitle: Match Music Taste & Festivals
- Keywords: music, spotify, festivals, friends, matching, concerts
- Support URL: (Set before submission) e.g. https://example.com/support
- Marketing URL: (Optional)
- Privacy Policy URL: Link to hosted `PRIVACY_POLICY.md`

## 2. Screenshots (Needed)
1. Onboarding / Login
2. Taste Profile
3. Matches List
4. Events with Media (festival cards)
5. Group Recommendations (future) – placeholder optional
6. Nearby (Proximity)

## 3. App Privacy Questionnaire
Data Types Collected (Current Build):
- Contact Info: None
- Health & Fitness: None
- Financial: None
- Location: None (clarify no precise or coarse location stored; proximity is Bluetooth signal only)
- Sensitive Info: None
- Contacts: None
- User Content: None
- Browsing History: None
- Search History: None
- Identifiers: Pseudonymous Rolling IDs (Not collected off-device) – Not reported
- Purchases: None
- Usage Data: None (no analytics yet)
- Diagnostics: None (rely on system crash logs)

Tracking: NO (no cross‑app tracking or advertising).

## 4. Required Declarations
- Bluetooth usage description (in Info.plist of host app): "Used to discover nearby friends at events using anonymous rolling identifiers."
- NSAppTransportSecurity: Allow HTTPS only (default). No need for exceptions.
- Potential Future: NSLocationWhenInUseUsageDescription (if adding geo filtering) – not now.

## 5. Privacy Manifest (PrivacyInfo.xcprivacy)
Declare: Bluetooth, Network, No tracking.

## 6. Icon & Branding
- App Icon: 1024x1024 (PNG) – placeholder gradient + abstract audio rings.
- No Spotify logos or brand assets to avoid trademark issues.

## 7. Legal
- License: MIT (included)
- Terms of Use: Add simple TERMS.md before public release (TODO)

## 8. Pre-Submission QA (Technical)
- Build passes on Release configuration.
- No debug logging leaking tokens (audit Logger usage).
- Offline behavior: graceful empty states.
- Proximity disabled by default until user opt‑in.

## 9. Test Accounts
- Provide test Spotify client ID & redirect for reviewer if required (instructions in review notes).

## 10. Review Notes (Draft)
"App uses Spotify Web API for personal top artists/tracks to generate aggregated taste insights. No streaming or copyrighted content stored. Proximity feature uses anonymous Bluetooth identifiers (no location services)."

## 11. Post-Approval Tasks
- Enable analytics (privacy preserving) with user consent.
- Add Terms of Use.

## 12. Security & Compliance Notes (Current Build)

## 13. Optional Early Enhancements (Not Blocking Friend Beta)
- [ ] Add lightweight crash reporting (Sentry/Firebase) AFTER privacy doc update
- [ ] Integrate CI (build + `swift test`) via GitHub Actions
- [ ] Add mock Spotify API mode flag for demos without real auth
- [ ] Implement friend invite (QR / code) backend concept draft
- [ ] Static analysis (SwiftLint / swift-format) gating
- [ ] Color contrast automated snapshot tests

## 14. Friend Beta Test Script (Share with Testers)
1. Install via TestFlight invite.
2. On first launch: tap Continue with Spotify and approve scope.
3. After profile loads, open Debug > Add Friend (manual stub) to add at least 2 friends with different genre mixes.
4. Open Matches tab, verify scores appear (non-zero where overlap exists).
5. Create a group recommendation (select 2+ friends) and open Events; verify recommended festivals change when friend set changes.
6. On a second device, enable Proximity (both devices) and confirm appearance in Nearby list.
7. Toggle advanced heading flag (if Motion permission granted) and verify direction arrow updates (heuristic only).
8. Logout (Settings) then login again; confirm taste cache refresh.
9. Use Clear Local Data (Legal screen) and relaunch; verify state reset.

## 15. Exit Criteria for Wider External Beta
- ≥5 testers complete script with no crash
- No P1 accessibility blocker (navigation impossible) found
- ≤1 cosmetic UI glitch reported repeatedly
- No privacy or security concerns raised by testers
- Mean onboarding (install → profile visible) time < 2 minutes (self-reported)
- Tokens stored only in Keychain; no backend persistence.
- No token refresh yet (short sessions require re-auth once expired).
- Friend data is local JSON (user-added). No remote sync.
- Direction estimation placeholder returns nil (flagged by feature flag; safe to ship disabled).
- Rolling IDs rotate; no stable identifier broadcast. Not stored server-side.
- Instagram media integration is stubbed; no external calls.

---
Keep this checklist updated each milestone.
