# Tune2Gether Architecture (Current State)

This document describes the implemented architecture (supersedes initial scaffold). For hands‑on setup & contribution workflow see `DEVELOPER.md`.

## Core Principles
* Local-first & privacy-preserving: derivations (taste vector, matches) are computed on-device.
* Explicit boundaries: Core (pure domain + services) vs Feature (UI) vs App composition.
* Concurrency safety via actors; immutable value models for domain entities.
* Resilience: caching, retry/backoff, rate limiting, offline short‑circuiting.
* Observability & diagnostics without leaking personal data.

## Module Layers
| Layer | Responsibility | Examples |
|-------|----------------|----------|
| Core | Domain models, auth, taste building, matching, proximity, event recommendation, utilities | `SpotifyAuthService`, `TasteProfileService`, `MatchingService`, `GroupEventRecommendationService`, `ProximityManager`, `NetworkMonitor`, `FeatureFlagStore` |
| Features | SwiftUI screens & view models (thin logic) | Profile, Matches, Events, GroupEvents, Proximity, Friends, Debug Flags, Legal |
| AppSupport | Composition, navigation, global state (toasts, connectivity banner), DI wiring | `AppFlowView`, offline banner, feature flag injection |
| App | Entry point (`@main`), initialization of services & observation hooks | `Tune2GetherApp` |

## Key Domain Models
* `UserProfile`: id, displayName, topArtists, topTracks, genres, optional `TasteVector`.
* `TasteVector`: normalized genre -> weight mapping.
* `MatchResult`, `GroupMatchSummary`: pairwise & group aggregation artifacts.
* `Event`: festival metadata (id, name, city, date range, genres, links).
* `ProximityPeer`: ephemeral device encounter (rolling ID, confidence, distance bucket, optional bearing estimate).

## Concurrency Design
Actors encapsulate mutable state & side effects:
* `SpotifyAuthService` (tokens & refresh) 
* `SpotifyAPI` (rate limiting, retry/backoff, decoding) 
* `TasteProfileService` (cache w/ TTL + token-change invalidation) 
* `FriendStore` (local persistence) 
* `MatchingService` / `GroupMatchingService` (stateless calculations invoked inside actor) 
* `GroupEventRecommendationService` (pure scoring) 
* `ProximityManager` (BLE advertise/scan orchestration) 

UI concurrency: heavy parallel sections (friend match list) use `TaskGroup`; cancellation guards prevent duplicate loads.

## Spotify Integration (PKCE)
Flow: generate verifier/challenge → `ASWebAuthenticationSession` → token exchange → secure Keychain persistence → proactive refresh with 60s buffer. Token change broadcasts (`SpotifyAuthService.tokensDidChangeNotification`) trigger taste cache invalidation.

## Taste Profile & Caching
`TasteProfileService.buildTasteProfile()` fetches top artists & tracks concurrently (limit 25 each), derives genre frequency → normalized vector, caches tuple (artists, tracks, vector) for `cacheTTL` (default 300s). Cache invalidated on token changes or TTL expiry. Offline state yields `AppError.networkUnavailable` early.

## Matching & Group Recommendation
Compatibility scoring = (0.4 * genreOverlap + 0.4 * vectorCosine + 0.2 * artistOverlap) * 100. Group summary computes average pairwise score, shared genres (intersection), dominant genres (frequency). Events are scored by shared genre overlap + dominant genre boost (0.5 weight per dominant match) and ranked descending.

## Events Data Pipeline (Current Local Mode)
Static JSON (`festivals_de.json`) loaded at runtime (no persistence beyond memory). Updater script `Scripts/update_festivals.swift` can be run on demand to:
* Remove past-dated festivals
* Generate future editions for seeded festivals across upcoming years
* Maintain target dataset size (~60) and stable ID pattern `<baseID>-<year>`
Future: remote ingestion & freshness TTL, optional region filtering, distance calculation (CoreLocation), server-driven ranking.

## Proximity Layer
* Rolling ephemeral IDs (time-sliced) broadcast via BLE (stub abstractions); no GPS. 
* Distance bucket derived from RSSI → `DistanceBucket` (immediate / near / far / unknown) with confidence ring UI.
* Direction: experimental heuristic using simple bearing estimation (placeholder; advanced heading gated by feature flag and CoreMotion provider).
* Accessibility: arrow has descriptive label & hint; disclaimer added (non-safety use).

## Feature Flags
Static enumeration + persisted runtime store (`FeatureFlagStore`). Flags: proximity, instagramMedia, groupMatching, proximityDirection, advancedHeading. Flags can trigger recomposition (e.g. rebuild ProximityManager with advanced heading provider).

## Resilience & Error Handling
`SpotifyAPI.request` implements exponential backoff (0.4s base, 2^n, + jitter) for transient 5xx & 429; min interval throttling 0.25s between calls. Errors mapped centrally via `AppError` & `ErrorMapper` → user-friendly toasts; rate limit surfaces as specialized error.

## Observability
Structured logging wrapper `Log` with categories (auth, spotify_api, proximity, network, matching, general). Logging guidelines documented (omit tokens / raw names). Retry attempts logged with attempt index and delay.

## Offline & Network Awareness
`NetworkMonitor` (NWPathMonitor abstraction) updates shared `AppState.isOnline`; UI short-circuits heavy network flows when offline & shows banner + toast.

## Accessibility Practices
* Skeletons have accessibility labels ("Loading profile", "Loading content").
* Direction arrow announces degrees; confidence ring announces percent.
* Offline banner accessible description.

## Privacy Considerations
Local-only processing; event & taste data not uploaded. Clear data path (logout + friend purge + flag reset) via `LocalDataReset`.

## Future Evolution (Snapshot)
| Area | Near Term | Longer Term |
|------|-----------|-------------|
| Events | Add filtering UI & distance | Remote ingestion + ranking ML |
| Proximity | Improve distance calibration | UWB + sensor fusion |
| Matching | Audio feature enrichment | Embedding model (on-device) |
| Backend | None (local only) | Graph + recommendation microservices |

## Diagram (Textual)
```
SwiftUI View -> ViewModel -----------> Service Actor -> (SpotifyAPI Actor -> URLSession)
  |             |                         |           
  |             |                         -> Cache (in-memory TTL)
  |             v
  |         AppState (toast, network) <---- NetworkMonitor
  |             
  +-> FeatureFlagStore (runtime toggles) -> Affects Proximity / Heading provider

ProximityView -> ProximityManager Actor -> BLE Advertiser/Scanner -> RollingIDGenerator
```

## Non-Goals (Current Phase)
* No persistent backend sync or cloud storage.
* No push notifications.
* No user-generated content moderation pipeline yet.

---
Revision: 2025-09-15
