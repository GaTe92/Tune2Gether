# Logging Guidelines

Purpose: Provide consistent, privacy-conscious diagnostic logging.

## Principles
1. No personal identifiers (user display name, email) in logs.
2. No raw Spotify access or refresh tokens.
3. Avoid logging full artist or track name lists; prefer counts (e.g., "topArtists=25").
4. Aggregate / categorical data only (status codes, attempt numbers, cache hits/misses).
5. Use appropriate level: `info` (high-level lifecycle), `debug` (transient dev detail), `error` (recoverable failure), `fault` (unexpected severe condition).

## Allowed Examples
```
Log.info("Token refreshed; expiresIn=3300", category: .auth)
Log.debug("SpotifyAPI request path=/me/top/artists limit=25", category: .spotifyAPI)
Log.error("Taste build failed error=network_unavailable", category: .matching)
```

## Disallowed Examples
```
// Raw token
Log.debug("Access token=ABC...")
// Full list of artist names
Log.debug("Artists: Metallica, ...")
// User email/display name
Log.info("User John Smith logged in")
```

## Redaction Strategy
If a value could include user content, emit derived metadata (count, hash fragment) instead.

## Review
Before release, scan for `Log.` calls adding new dynamic string interpolation that could break rules.

---
Version: 1.0 (Initial)