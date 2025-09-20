# Tune2Gether Troubleshooting Guide

Comprehensive reference for common setup, build, runtime, and behavioral issues.

---
## 1. Build / Project Structure
### Issue: "duplicate @main" error
**Symptoms:** Compiler error referencing two entry points.
**Cause:** A stray auto-generated App file remains in an Xcode target.
**Fix:** Search for `@main` (Cmd+Shift+F). Only keep root-level `Tune2GetherApp.swift`.

### Issue: "No such module 'Core'" / 'Features' / 'AppSupport'
**Symptoms:** Import errors in `Tune2GetherApp.swift`.
**Causes:** Local Swift package not added to app target OR wrong workspace setup.
**Fix:** In Xcode target General > Frameworks & Libraries → add local package products `Core`, `Features`, `AppSupport`.

### Issue: SPM fetch hangs / slow
**Fix:** File > Packages > Reset Package Caches. Then Clean Build Folder (Shift+Cmd+K). Rebuild.

---
## 2. Secrets / Environment
### Issue: Orange banner persists after adding `Secrets.xcconfig`
**Symptoms:** Banner lists `SPOTIFY_CLIENT_ID` as missing.
**Causes:**
1. `Secrets.xcconfig` not assigned to the active build configuration.
2. Key spelled incorrectly / trailing spaces.
3. Scheme using a different configuration (e.g., Release while only Debug modified).
**Fix:** Project > TARGETS > Build Settings > search `xcconfig` → assign file to Debug & Release. Ensure line: `SPOTIFY_CLIENT_ID = YOUR_ID` (no quotes). Rebuild.

### Issue: Spotify auth sheet never appears
**Causes:** Missing URL scheme or invalid redirect URI mismatch in Spotify Dashboard.
**Fix:** Info > URL Types > Scheme = `tune2gether`. In Spotify Developer dashboard add `tune2gether://callback` to Redirect URIs.

### Issue: App launches but login button disabled / does nothing
**Cause:** Environment key missing; degraded mode uses EmptyAPI.
**Fix:** Provide valid client ID; rerun.

---
## 3. OAuth / Networking
### Issue: Returned to app but still unauthenticated
**Causes:** Authorization code not parsed or redirect scheme mismatch.
**Fix:** Confirm callback format intact. Check console for `AuthService` logs.

### Issue: Intermittent 429 (Rate Limited)
**Fix:** Backoff logic already present; avoid spamming login attempts. Wait 30–60 seconds before retrying.

### Issue: "Token exchange failed"
**Causes:** Expired authorization code or network hiccup.
**Fix:** Retry login once. If persistent, verify Spotify Dashboard client configuration.

---
## 4. Proximity (BLE)
### Issue: Nearby tab empty on simulator
**Explanation:** BLE advertising/scanning not active in iOS simulator.
**Fix:** Use physical devices to validate proximity features.

### Issue: Direction/bearing never appears
**Cause:** Advanced heading feature flag disabled OR CoreMotion not available.
**Fix:** Enable advanced heading flag in debug flags view (if implemented) or run on device with motion permission granted.

### Issue: Peers never disappear
**Cause:** `pruneAfter` interval still active.
**Fix:** Wait >60s or shorten interval in a test configuration.

---
## 5. Offline / Network State
### Issue: Offline banner never shows when disconnecting Wi‑Fi
**Cause:** NWPath monitor may require a brief delay; or device still on cellular.
**Fix:** Fully disable all connectivity (Wi‑Fi + cellular) in simulator/device. Wait up to 2s.

### Issue: Excessive offline/online toasts
**Cause:** Flapping network interface.
**Mitigation:** Consider debounce window (future enhancement); currently cosmetic only.

---
## 6. Data / Taste Profile
### Issue: Empty profile after login
**Causes:** Account has insufficient listening history or scope restricts data.
**Fix:** Ensure user has playback history; confirm scope includes `user-top-read`.

### Issue: Profile never updates after logout/login with another account
**Cause:** Cached taste not invalidated (should invalidate on tokens change).
**Fix:** If reproduced, clear app data (delete app) and refile issue.

---
## 7. Tests & CI
### Issue: CI fails at SwiftLint step
**Fix:** Run `swiftlint lint` locally. Adjust naming or disable a rule in `.swiftlint.yml` (sparingly).

### Issue: CI test passes locally but fails remotely
**Causes:** Time-based test flakiness or environment assumptions.
**Fix:** Check tests using `Date()` or asynchronous expectations—inject fixed timestamps.

### Issue: Missing `SPOTIFY_CLIENT_ID` in Archive pipeline
**Fix:** Set environment variable in CI secrets or pass via Xcode Cloud environment configuration. `Scripts/verify_release_env.sh` will block release otherwise.

---
## 8. Previews
### Issue: SwiftUI preview fails to render taste profile
**Cause:** Running a view that expects network results instead of using preview helper.
**Fix:** Use `ProfilePreviewWrapper` in `Preview+Mocks.swift`.

### Issue: Preview fails due to unavailable symbol
**Fix:** Ensure build configuration = Debug & that `#if DEBUG` blocks are active.

---
## 9. Performance / Memory
### Issue: CPU spikes during proximity scanning
**Cause:** Rapid RSSI updates on multiple peers.
**Mitigation:** Introduce coalescing (future) or raise pruning interval; currently bounded by small peer set.

### Issue: Memory increases over time during preview stress
**Cause:** Accumulating toasts or retained references in previews.
**Fix:** Ensure toasts drop (max queue = 3). Restart preview canvas occasionally.

---
## 10. Logging / Diagnostics
Enable console filtering by categories: `auth`, `spotify_api`, `network`, `proximity`, `matching`.
If logs missing, verify `Log` utility is not stripped (Debug build recommended).

---
## 11. Security & Privacy Safeguards
If you see raw access tokens in logs: **Report immediately**. The code intentionally avoids printing them. Search for `accessToken` usage; open an issue if leaked.

---
## 12. Upgrade / Dependency Issues
### Issue: Swift toolchain mismatch
**Fix:** Use Xcode matching `swift-tools-version` in `Package.swift` (5.10+). If on older Xcode, upgrade.

### Issue: Adding a new SPM dependency fails with transitive warnings
**Fix:** Run `swift package update`; if deterministic CI needed, commit `Package.resolved` once stable.

---
## 13. When to File an Issue
File if:
* Reproducible crash not covered above
* Data inconsistency (e.g., taste vector empty despite artists/tracks existing)
* Memory growth (>50MB incremental after idle)
* Accessibility regression (VoiceOver focus trap)

Include:
* Steps to reproduce
* Expected vs actual
* Relevant console log snippet (scrub tokens)

---
## 14. Quick Diagnostic Commands
```bash
# Required key check
swift Scripts/environment_smoke_check.swift

# Re-run tests fast
swift test --parallel

# SwiftLint local
swiftlint lint --strict
```

---
## 15. Potential Future Hardening (Not Yet Implemented)
| Area | Potential Risk | Mitigation Idea |
|------|----------------|-----------------|
| Token refresh | Race under simultaneous ensureValidAccessToken calls | Actor serialization mostly mitigates; add explicit in-flight guard |
| Network flapping | Toast spam | Debounce layer in NetworkMonitor |
| Proximity direction | Sensor noise | Kalman/EMA smoothing for heading samples |
| Taste caching TTL | Stale recommendations | Add ETag-based revalidation when backend arrives |
| Logging volume | Verbose in production | Compile-time category filtering or log level setting |

---
## 16. Support Path
1. Read QuickRun & this Troubleshooting guide.
2. Reproduce with Debug build & collect console logs.
3. File issue with minimal reproduction.

---
*Last updated: automated assistant audit.*
