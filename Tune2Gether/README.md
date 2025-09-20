# Tune2Gether

Connect your Spotify profile, discover shared music taste with friends, manage local friend lists, and get personalized German festival & concert recommendations.

## Key Features
* Secure Spotify login (OAuth 2.0 PKCE)
* Taste profile from your top artists, tracks, and genres
* Local Friend Management (add/remove; profiles cached locally only)
* Match score with friends (shared genres & artists, similarity vector)
* Group compatibility (aggregate shared & dominant genres)
* Group Event Recommendations (select friends → recommended festivals)
* Curated German festivals & events (sample data now, dynamic later)
* Event cards enriched with (optional) Instagram media previews
* Offline Nearby Discovery (BLE-based rolling IDs for friend proximity)
* Direction Estimation (basic heuristic + optional advanced heading via CoreMotion flag)
* Network Reachability Monitoring (offline banner + auto toasts)
* Centralized Error Mapping (uniform user messages & toast integration)
* Skeleton Loaders (profile, matches, events) for smoother perceived performance
* Proximity Education Modal (privacy-first explanatory sheet on first enable)
* Runtime Feature Flags (debug toggles persist across launches)
* Privacy-first: stores only minimal aggregated taste info locally

## Future (Planned) Enhancements
* Real-time friend graph & secure invite / QR linking
* Collaborative playlist generation
* Festival maps, ticket links, travel suggestions
* Advanced recommendation engine (audio features, clustering)
* Multi-provider support (Apple Music, Deezer) if licensing permits
* Instagram media caching & moderation pipeline
* True direction estimation (sensor fusion / UWB when available)
* (Implemented) Token refresh flow & logout UI
* (Implemented) Network monitor & offline UX
* (Implemented) Error mapper + skeleton loaders
* (Implemented) Proximity education & advanced heading flag
* Future: richer analytics & observability hooks

## User Guide
1. Open the app and tap "Continue with Spotify".
2. Grant permissions (scopes kept minimal: user-top-read, user-read-email optionally, user-read-private).
3. View your taste profile (top genres & artists summary).
4. Add / connect friends (future backend) to see compatibility scores.
5. Browse recommended events and festivals (with media when available).

## Privacy & Data Handling
We only process your top tracks & artists to compute aggregated genre counts and similarity vectors. We do NOT store full listening history or playback data. Tokens are stored securely (Keychain). You may revoke access anytime from your Spotify account settings.

### Nearby / Proximity Privacy
- Uses ephemeral rolling identifiers (not stable personal identifiers).
- No GPS required; coarse distance inferred from Bluetooth signal strength.
- Data never leaves the device (future optional opt-in sync will be explicit).
 - Optional heading data only when advanced heading flag enabled (uses CoreMotion / CLLocation heading; not persisted).

## Removal of Data
Currently all data is local; deleting the app removes it. When a backend is introduced, an in-app "Delete My Data" action will be added (GDPR Art. 17 compliance).

## Compliance Notes
- Spotify branding used under their Developer Terms; no logos embedded yet.
- Instagram content: Only embed public posts via allowed endpoints or backend proxy respecting Instagram Platform Policy (current build uses placeholder URLs).
- Proximity: Bluetooth usage disclosed; not for safety-critical location.
- No copyrighted audio stored or redistributed; preview URLs (if used) stream directly from Spotify.
- Event dataset is curated metadata only (names, dates, public info).

## Accessibility
- Dynamic Type friendly (SwiftUI baseline)
- VoiceOver labels & hints added for: skeleton loaders, proximity direction arrow, searching state, offline banner.
- High contrast color considerations (initial pass; full audit pending).
- Skeletons avoid rapid flicker; offline banner has sufficient contrast.

## Architecture (High-Level)
Modular Swift Package structure for separation of concerns and testability:
* Core: Domain models, services (Auth, SpotifyAPI, TasteProfile, Matching, Proximity, Events), utilities (Logging, Feature Flags, NetworkMonitor, Error mapping)
* Features: SwiftUI feature modules (Profile, Matches, Events, Proximity, Debug, Common components like Skeletons)
* AppSupport: Composition & navigation flow (DI container wiring, root views, banners)
* App: Entry point, app lifecycle, feature flag bootstrapping

Concurrency: Primarily actors (SpotifyAuthService, SpotifyAPI, TasteProfileService, FriendStore, ProximityManager) + TaskGroup for parallel match calculations. Caching with TTL + token-change invalidation. Retry/backoff with jitter for transient Spotify errors & 429.

Tooling add-ons: GitHub Actions CI (build/test/lint), SwiftLint config, environment smoke + release guard scripts, preview mocks.

Feature Flags: Compile-time + runtime (persisted) toggles controlling proximity, Instagram media, group matching, direction enhancements, advanced heading provider.

## Tooling & CI
| Component | Location | Purpose |
|-----------|----------|---------|
| CI Workflow | `.github/workflows/ci.yml` | Build, test, lint, env smoke check |
| SwiftLint config | `.swiftlint.yml` | Base lint (non-blocking initially) |
| Env smoke script | `Scripts/environment_smoke_check.swift` | Local quick required-key validation |
| Release env gate | `Scripts/verify_release_env.sh` | Fail Archive / CI if secrets absent |
| Mock Spotify API | `Sources/Core/Networking/MockSpotifyAPI.swift` | Deterministic test/preview data |
| Preview helpers | `Sources/Features/Common/Preview+Mocks.swift` | SwiftUI previews with canned data |
| Accessibility instantiation test | `Tests/CoreTests/AccessibilityInstantiationTests.swift` | Surface crashes early |
| Rolling ID tests | `Tests/CoreTests/RollingIDGeneratorTests.swift` | Time-slot ID rotation correctness |

Planned: adopt `swift-format` or SPM plugin (placeholder to be added when enforced).

## Quick Run (TL;DR)
For a fast start see `docs/QuickRun.md`. Essentials:
1. Copy `Secrets.xcconfig.example` → `Secrets.xcconfig` and add `SPOTIFY_CLIENT_ID`.
2. Add URL scheme `tune2gether` (redirect `tune2gether://callback`).
3. (Optional) Run: `swift Scripts/environment_smoke_check.swift`.
4. Build & run the `Tune2GetherApp` scheme (orange banner appears if secrets missing).
5. Log in with Spotify → main tabs load.

To enforce secrets during CI / Archive use: `Scripts/verify_release_env.sh` in a Run Script Phase.

## Quality Gates
These gates define the minimum bar before merging / releasing a test build.

### 1. Build & Tooling
* Build must succeed in Xcode (latest stable) & via command line: `swift build` / `xcodebuild -scheme Tune2Gether -configuration Debug`.
* CI pipeline runs on pushes & PRs to main/develop (macOS 14).
* No new build warnings (warnings-as-errors toggle planned).

### 2. Tests
* Run: `swift test` (all test targets must pass).
* Current coverage focus areas:
	- Token refresh flow
	- Taste profile caching (single API call per TTL window; invalidation on token change)
	- Error mapping (network / auth / domain)
	- Direction & proximity estimators (basic logic)
	- Network monitor (online/offline transitions)
	- Rolling ID rotation & distance bucket classification
	- Accessibility instantiation (basic smoke)
* Add a test for every new resilience or caching rule.

### 3. Resilience & Networking
* SpotifyAPI requests use exponential backoff (cap + jitter) for 429 & transient 5xx.
* Rate limiting guard (min interval) to avoid rapid successive identical calls.
* Offline early-fail: Taste building and other network-dependent flows short‑circuit when NetworkMonitor reports offline.
* All network errors funneled through `AppError` → user-friendly toast / message.

### 4. Caching & Invalidation
* Taste profile cached with TTL (document current default in code comment).
* Automatic invalidation when auth token changes (posted notification).
* No stale taste data across account switch / logout.

### 5. Accessibility
* New UI surfaces must include accessibility labels & hints where semantic meaning isn't auto-inferred.
* Dynamic type must not clip or overflow critical text (manual spot checks on Largest Content Size).
* Color contrast for foreground text vs background meets WCAG AA (manual verify until automated audit added).

### 6. Observability & Logging
* Use structured logging wrapper (Log.category) instead of print.
* Log categories: auth, spotify_api, network, proximity, matching, general.
* Retry attempts log attempt index + error category (without sensitive data).

### 7. Feature Flags Governance
* Any experimental sensor / network heavy feature requires a flag (runtime if end-user toggling helpful).
* Flags documented in `FeatureFlags.swift`; removal only after stabilization & audit.

### 8. Performance & UX
* Skeletons for any network-backed primary screen (profile, matches, events) – required before showing empty placeholders.
* Avoid redundant identical concurrent loads (guard / cancellation pattern in view models).
* Parallelize independent heavy computations (e.g., friend match scoring) with TaskGroup.

### 9. Privacy & Security
* No raw Spotify user data persisted beyond: top artists/tracks (summarized), genre aggregates, match vectors.
* Tokens stored in Keychain; revoke path via Spotify account documented.
* Proximity IDs are ephemeral; no GPS collected.

### 10. Failure UX
* User-facing errors always mapped (never show raw HTTP or decoding errors).
* Offline banner appears within 2s of connectivity loss; toast indicates transitions.

### 11. Readiness Checklist (Before TestFlight Upload)
* [ ] All tests green
* [ ] Manual offline mode smoke test
* [ ] Token refresh after forced expiration (manually tweak expiry) validated
* [ ] Accessibility VoiceOver pass on main tabs
* [ ] Logs show no unexpected error spam after a 5 min exploratory session
* [ ] No sensitive data in logs

### 12. Future Quality Improvements (Not Yet Implemented)
* Enforce swift-format consistently (formatter gate in CI)
* Automated accessibility snapshot / color contrast tests
* Metrics export hook (anonymized) for retry counts & cache hit ratio
* Test coverage reporting (LLVM profdata + badge)

## How to Run (Local Dev Quickstart)
1. Open the workspace in Xcode (or swift package) and configure a Spotify application (redirect URI matches the one registered in code—update if needed).
2. Provide client ID via build configuration or as a constant placeholder (never commit secrets).
3. Run on device (for BLE & CoreMotion). Simulator limited for proximity & heading.
4. Use Debug Feature Flags view to toggle experimental features.

## Support
Issues / feedback: create a GitHub issue (once repository public) or contact the maintainer.

### Debug / Developer Notes
Enable debug feature flags to experiment with proximity direction & advanced heading. Flags persist via UserDefaults and can be reset by deleting the app data.

## License
MIT (see `LICENSE`). Ensure continued compliance with Spotify terms (avoid caching beyond permitted scope and never redistribute raw API data).

## Owner / Launch Tasks
Operational, legal, and publication checklist lives in `docs/OwnerTasks.md` (includes privacy, TestFlight prep, policy links, and external follow-ups). Review it before any public TestFlight or App Store submission.

## Festival Dataset Updater
An automated script (`Scripts/update_festivals.swift`) maintains `festivals_de.json`:
* Filters out past festivals (endDate before today)
* Generates future editions (currently seeds 2026–2027) until target count (~60) is reached
* Ensures stable IDs pattern: `<baseID>-<year>`

Run (from repo root):
```bash
swift Scripts/update_festivals.swift
```
Commit the updated JSON after reviewing changes. Adjust seed list or years inside the script to expand coverage.
