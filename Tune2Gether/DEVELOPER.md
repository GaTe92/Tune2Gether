# Tune2Gether Developer Guide

## Overview
Tune2Gether is a modular SwiftUI iOS app organized as a Swift Package. Domain logic (auth, taste profiling, matching, proximity, events) lives in Core; UI features consume Core via lightweight ViewModels. Emphasis: privacy-first local computation, resilience (retry/backoff), and accessibility.

## Architecture
- Pattern: MVVM + Coordinators (flow handled by `AppFlowView` currently; can be promoted to dedicated coordinators per feature)
- Layers:
  - Core: Models, Networking, Auth, Services, Persistence, Utilities
  - Features: UI + ViewModels (Onboarding, Profile, Matches, Events, Recommendations)
  - AppSupport: Dependency injection container, flow composition
  - App: `@main` entry integrating DI and root view

### Dependency Graph
UI -> ViewModel -> Services (Core) -> Networking / Auth -> External APIs (Spotify)

## Module Responsibilities
| Module | Responsibility |
| ------ | -------------- |
| Core | Pure domain logic, models, service algorithms, data access abstractions |
| Features | SwiftUI screens + state management (ViewModels) |
| AppSupport | DI wiring, navigation flow scaffolding |
| App | Entry point only |

## Services (Core)
| Service | Responsibility | Notes |
|---------|----------------|-------|
| `SpotifyAuthService` | PKCE auth, token refresh, notification broadcast | Actor; posts `tokensDidChangeNotification` |
| `SpotifyAPI` | Fetch top artists/tracks with rate limit + retry | Backoff on 429 / 5xx, min interval 0.25s |
| `TasteProfileService` | Concurrent fetch + genre vector build + TTL cache | Default `cacheTTL=300s`, invalidates on token change |
| `MatchingService` | Pairwise compatibility scoring | Combines genre overlap + cosine vector + artist overlap |
| `GroupMatchingService` | Aggregate group stats | Average pairwise; shared & dominant genres |
| `GroupEventRecommendationService` | Rank events for group | Score = shared overlap + dominant boost |
| `FriendStore` | Local friend list persistence (JSON) | Actor; simple file persistence |
| `ProximityManager` | BLE advertise/scan orchestration | Direction optional (feature flag) |
| `NetworkMonitor` | Reachability state → `AppState` | Offline short-circuits network flows |
| `FeatureFlagStore` | Runtime flag persistence | Influences proximity & heading providers |
| `InstagramMediaProvider (Stub)` | Placeholder media fetch | Replace with backend proxy later |

## Spotify Integration
Create a Spotify application at https://developer.spotify.com/dashboard
Configure redirect URI: `tune2gether://callback`
Scopes used initially: `user-top-read user-read-email user-read-private`
Store client id securely (avoid committing). Prefer runtime injection via environment or Secrets.xcconfig

Example xcconfig (NOT committed):
```
SPOTIFY_CLIENT_ID=your_client_id_here
SPOTIFY_REDIRECT_URI=tune2gether://callback
```
Inject into scheme's Environment Variables or use build script to export.

## PKCE Flow Summary
1. Generate verifier & challenge (see `PKCE.generate()`).
2. Launch `ASWebAuthenticationSession` to Spotify authorize endpoint.
3. Exchange code → access + refresh token (expiry buffered by 30s).
4. On every call `ensureValidAccessToken()` triggers refresh when <60s left.
5. Token changes broadcast → downstream cache invalidation.

## Adding Real Spotify API Layer
Implement `SpotifyAPIProtocol` in a new file under `Core/Networking/SpotifyAPI.swift`:
- Endpoints: `/me/top/artists`, `/me/top/tracks`
- Add rate limiting (simple token bucket or delay) to respect guidelines.
- Use access token from `SpotifyAuthService`.

## Events / Recommendations
Current: static JSON `festivals_de.json` (auto-maintained via script) loaded into memory. Group recommendations call `GroupEventRecommendationService.recommendEvents` using group summary (shared/dominant genres).

### Festival Dataset Updater
Script: `Scripts/update_festivals.swift`
Functions:
* Prunes past festivals (removes entries whose `endDate` < today)
* Generates future editions for seeded festivals (pattern `<baseID>-<year>`) across upcoming years (currently 2026–2027 seeds) until target count (~60) is reached
* Ensures deterministic approximate dates (first Friday of typical month, adds length)
* Keeps existing future entries (no overwrite) and preserves stable IDs for recommendation history

Run manually when you want to refresh future events:
```bash
swift Scripts/update_festivals.swift
```
Then review and commit `Sources/Core/Resources/events/festivals_de.json` changes.
Extending seeds: add new `Seed` entries (genres diversified) inside the script; adjust `yearsToGenerate` or `targetCount` for horizon/size.

## Testing
Current test focus (expand as features grow):
* Token refresh & auth error mapping
* Taste profile caching & single-call guarantee
* Network monitor state transitions (mock path monitor)
* Direction / distance estimators logic
* Error mapper message mapping

Run:
```bash
swift test
```
Add tests for any new caching, retry, or scoring logic.

## Roadmap (Snapshot)
| Horizon | Items |
|---------|-------|
| Short | Advanced proximity calibration, event filtering UI, playlist prototype |
| Medium | Backend friend graph, remote events ingestion, audio feature enrichment |
| Long | Multi-provider abstraction, ML embeddings, UWB precision, cross-platform (KMP) |

## Compliance & Legal
- GDPR: Provide future data export (JSON) + deletion endpoint when backend present.
- Spotify: Respect rate limits, user consent, and do not cache restricted data beyond allowed scopes.
- App Store: Avoid private APIs, declare required permissions (network, maybe location if events filtering by proximity), supply privacy nutrition labels.
- Copyright: No distribution of full tracks/lyrics. Only display metadata and externally hosted images/preview URLs.
 - Instagram: Only display media from public event accounts; consider using a backend to transform and cache images; provide attribution and handle removal requests.
 - Proximity: Ephemeral identifiers, user opt-out, no continuous background tracking claim.

## Proximity Layer Details
Components:
* `RollingIDGenerator`: time-slot based rotating IDs.
* `BLEAdvertiser` / `BLEScanner`: abstraction (injectable for testing stubs).
* `DistanceEstimator`: RSSI → bucket (immediate / near / far) + confidence.
* `SimpleDirectionEstimator` (placeholder) / optional CoreMotion heading provider (flagged).
* `ProximityManager`: orchestrates, prunes stale peers (>60s), publishes current peer list.

Enhancement Backlog: authenticated tags (ECDH), adaptive scan duty cycle, UWB integration, sensor fusion, ML regression distance model.

## Security
* Keychain for tokens (no client secret shipped; PKCE only)
* Ephemeral rolling IDs; no GPS usage
* Logging guidelines in `Docs/LoggingGuidelines.md`
* Token refresh path avoids exposing raw responses beyond decoding stage

## Contribution Workflow
1. Branch naming: `feature/<name>`, `fix/<issue>`
2. PR with description + screenshots for UI changes
3. Ensure `swift test` passes
4. Update docs if architecture changes

## Coding Guidelines
- Prefer `actor` for stateful async services.
- Keep ViewModels lightweight, delegate heavy logic to services.
- Use protocols for external boundaries (API, secure storage).

## Build & Run
### With Xcode
1. Open workspace / package.
2. Add an App target if not present; set bundle ID & signing.
3. Configure URL Scheme matching redirect URI (e.g. `tune2gether://callback`).
4. Supply `SPOTIFY_CLIENT_ID` via xcconfig or scheme environment.
5. Build & run on a physical device for proximity tests.

### CLI (macOS)
```bash
swift build
swift test
```
To run an ad-hoc sample (if executable target added later), integrate a small runner; current package is library + tests.

## Logging
Use `Log.debug/info/error` with category. Avoid PII per `Docs/LoggingGuidelines.md`. Sensitive values (tokens, full artist lists) are prohibited.

## Internationalization
Default English; future: German localization. Add `.strings` files and set `defaultLocalization` in `Package.swift` (already set to `en`).

## Known TODOs
* Advanced direction estimation (sensor fusion)
* Event filtering UI & distance ranking
* Playlist / recommendation richness
* Backend friend graph + invite flow (QR / link)
* ML taste embeddings prototype
* Dark mode palette fine-tune & full accessibility audit

## License
MIT (see root `LICENSE`). Ensure third-party assets comply with their licenses.
