# Tune2Gether Project Context Summary

Revision: 2025-09-15
Purpose: Single-file transfer of project knowledge + decision history for another AI assistant or contributor.

## 1. Vision & Core Value
Connect a user’s Spotify account, derive a privacy‑preserving taste profile, match with friends & groups, and recommend German festivals/events. Add a local-only proximity feature (BLE) to help groups find each other on-site. Emphasis: on-device computation, minimal data retention, readiness for early TestFlight feedback.

## 2. Feature Set (Current)
- Spotify OAuth (PKCE) login; scopes: user-top-read (email/private optional later)
- Taste profile: top artists/tracks → genre frequency → normalized taste vector
- Friend list (local only) + pairwise compatibility scoring (genre overlap + cosine + artist overlap)
- Group aggregation & event recommendation (shared + dominant genre scoring)
- Static (now auto-maintained) German festival dataset (`festivals_de.json`), updated with script
- Proximity discovery: BLE rolling ephemeral IDs, distance buckets, experimental direction heuristic (flagged)
- Feature flags (runtime persistent) controlling experimental features
- Legal & privacy docs in-app with clear data reset (logout + local purge)
- Logging & resilience (retry, rate-limit, offline short-circuit)
- Accessibility improvements (labels, skeleton loaders)

## 3. Architecture Overview
Layered modular Swift Package:
| Layer | Description |
|-------|-------------|
| Core | Actors & domain services: Auth, Spotify API, TasteProfile, Matching, GroupMatching, GroupEventRecommendation, Proximity, NetworkMonitor, FeatureFlagStore, utilities |
| Features | SwiftUI screens + ViewModels (profile, matches, events, proximity, debug, legal) |
| AppSupport | Dependency injection, flow composition, app state (toasts, network banner) |
| App | `@main` entry (`Tune2GetherApp`) wires DI & root view |

Concurrency: Actors isolate mutable state; `TaskGroup` for parallel match computations. Caching (taste) with TTL + invalidation on token change. Resilience: exponential backoff + jitter, min interval rate limiting, offline detection.

## 4. Key Services & Responsibilities
| Service | Responsibility |
|---------|---------------|
| SpotifyAuthService (Actor) | PKCE auth, token refresh, token change broadcast |
| SpotifyAPI (Actor) | Rate-limited top artists/tracks retrieval with retry/backoff |
| TasteProfileService (Actor) | Concurrent fetch + genre vector build + TTL cache (300s) |
| MatchingService (Actor) | Pairwise match scoring (weighted composite) |
| GroupMatchingService (Actor/stateless) | Group match summary statistics |
| GroupEventRecommendationService | Event ranking (shared + dominant genre weights) |
| FriendStore (Actor) | Local JSON persistence of friend entries |
| ProximityManager (Actor) | BLE advertise/scan orchestration + pruning |
| NetworkMonitor (Actor) | Reachability & online state updates |
| FeatureFlagStore | Persistent runtime flags |
| LocalDataReset | Clear tokens, friends, cache & flags |

## 5. Domain Models (Essentials)
- UserProfile: id, displayName, topArtists, topTracks, genres, taste vector
- TasteVector: [genre: weight]
- MatchResult: friend pair score & breakdown
- GroupMatchSummary: aggregate stats, shared/dominant genres
- Event: festival metadata (id, dates, genres)
- ProximityPeer: ephemeral ID, distance bucket, optional bearing

## 6. Scoring & Recommendation Logic
Pairwise compatibility score = (0.4 * genreOverlap + 0.4 * tasteVectorCosine + 0.2 * artistOverlap) * 100.
Group event recommendation: shared genre overlap + per-dominant genre boost (0.5 each) → sorted descending.
Taste vector: sum genre counts from top artists & tracks, normalize to weights.

## 7. Proximity Subsystem
Components: RollingIDGenerator → BLEAdvertiser / BLEScanner abstraction → DistanceEstimator (RSSI buckets) → optional heading estimator (feature flag). IDs rotate (time-sliced), no GPS used. Stale peers removed >60s. Direction is heuristic (not safety-critical) with added disclaimer.

## 8. Dataset Management
`festivals_de.json` previously static; replaced by on-demand maintenance using `Scripts/update_festivals.swift`:
- Prunes past festivals
- Generates future editions (baseID-year) with deterministic approximate dates (first Friday of month)
- Targets ~60 festivals horizon (adds 2026+ as needed)

## 9. Legal, Privacy & Compliance
- PrivacyPolicy.md & TermsOfUse.md placeholders to fill (controller name, contact)
- Data kept local: aggregated genres, top artists/tracks minimal; no raw history
- Ephemeral proximity IDs; no location services currently
- Clear Data / Reset flow available
- Logging excludes tokens, PII, full raw responses

## 10. Accessibility & UX Quality
- Skeleton loaders with accessibility labels
- VoiceOver labels for proximity direction arrow, offline banner
- Dynamic Type considerations (manual pass)
- Error mapping central (AppError → user friendly messages)

## 11. Feature Flags
Flags: proximity, instagramMedia, groupMatching, proximityDirection, advancedHeading. Runtime toggles persist via UserDefaults; used for safe experimentation (e.g., direction estimation enhancement).

## 12. Resilience & Networking
- Spotify requests: exponential backoff with jitter on 429/5xx
- Min interval throttle (avoid burst calls)
- Offline detection short-circuits network flows
- Cache TTL defined in TasteProfileService (300s) + token-change invalidation

## 13. Documentation Assets
- `DEVELOPER.md`: setup, architecture synopsis, testing, proximity detail
- `ARCHITECTURE_NOTES.md`: deeper design rationale & diagrams
- `OwnerTasks.md`: external/legal App Store prep actions
- `APP_STORE_CHECKLIST.md`: submission metadata + immediate to-dos
- `MonetizationStrategy.md`: phased revenue plan
- `TesterInstructions.md`: internal beta script
- `LoggingGuidelines.md`: safe logging rules

## 14. Monetization Strategy (Snapshot)
Freemium core → premium (unlimited groups, extended horizon, playlist generation, exports). Future: affiliate ticket/travel links (clearly labeled), optional supporter badge, aggregated opt-in insights for promoters. Low operational footprint initially (no backend). Pricing hypothesis: €2.49 monthly / €14.99 annual; validate after engagement metrics.

## 15. Development Timeline (Conversation Highlights)
1. Core Foundation: Spotify auth, taste profile, friend matching, group recommendations
2. Proximity & Direction: BLE rolling IDs, distance buckets, direction heuristic (flagged)
3. Resilience / Quality: Retry/backoff, rate limiting, offline detection, structured logging, accessibility labels
4. Legal & Docs: Privacy & Terms drafts, OwnerTasks, Architecture & Developer guide overhaul
5. Dataset Expansion: Added many festivals; later introduced automated dataset updater script
6. Safety & Privacy: Disclaimers (proximity), logging guidelines, clear data reset
7. Monetization Planning: Added comprehensive `MonetizationStrategy.md`

## 16. Current Gaps / Future Work
- Real friend invite backend & sync (currently local only)
- Advanced direction (sensor fusion / UWB)
- Remote events ingestion & ML ranking
- Playlist generation & export (planned premium features)
- CI pipeline & automated accessibility/color contrast tests
- Analytics (opt-in) for conversion metrics

## 17. Risks & Mitigations (Active)
| Risk | Status | Mitigation |
|------|--------|-----------|
| Dataset staleness | Script in place | Periodic run; consider remote feed later |
| Limited social graph | No backend yet | Document limitation; plan invite flow |
| Direction accuracy perception | Heuristic only | Feature flag + disclaimer |
| Legal placeholders | Pending finalization | Owner checklist enforcement |

## 18. How to Run (Essentials)
1. Provide `SPOTIFY_CLIENT_ID` & redirect in Secrets.xcconfig (example provided)
2. Add URL scheme `tune2gether` -> `tune2gether://callback`
3. Run on device for BLE proximity
4. Toggle experimental flags in Debug view
5. Run tests: `swift test`

## 19. Data Update Procedure
Run dataset updater: `swift Scripts/update_festivals.swift` → review diff → commit.

## 20. Paywall / Monetization Placeholder (Not Implemented)
No StoreKit entitlements yet. Monetization strategy outlines gating triggers & metrics required before coding paywall.

## 21. File Index (Selected)
| Path | Purpose |
|------|---------|
| `Sources/Core/` | Domain services & utilities |
| `Sources/Features/` | SwiftUI feature modules |
| `Sources/AppSupport/` | DI & flow composition |
| `Sources/App/` | Entry point `Tune2GetherApp.swift` |
| `Sources/Core/Resources/events/festivals_de.json` | Festival dataset (generated) |
| `Scripts/update_festivals.swift` | Dataset maintenance script |
| `docs/MonetizationStrategy.md` | Monetization plan |
| `APP_STORE_CHECKLIST.md` | Submission readiness |
| `docs/OwnerTasks.md` | External owner responsibilities |

## 22. Quick Glossary
- TTL: Time To Live for cache (300s taste profile)
- Dominant Genres: Top frequency genres in group aggregate
- Shared Genres: Intersection across all selected friends
- Rolling ID: Ephemeral randomized proximity identifier

## 23. Transfer Checklist (For New AI / Contributor)
- Read `DEVELOPER.md` & `ARCHITECTURE_NOTES.md`
- Inspect `TasteProfileService` for caching & token invalidation
- Review `MatchingService` scoring weights before modifications
- Understand feature flags (`FeatureFlagStore`) before enabling advanced heading
- Use updater script before adjusting event recommendation logic
- Validate legal placeholders filled before public release

## 24. License & Compliance Snapshot
License: MIT. Spotify API Terms respected (limited scope, no excessive caching). Proximity non-safety-critical; disclaimers present. No tracking/analytics active yet.

---
End of Project Context Summary.
