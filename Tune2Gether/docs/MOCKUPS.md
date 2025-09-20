# Tune2Gether UI Mockups (Textual)

This file simulates intended early UI layouts. Use as guidance until design assets and real screenshots are produced in Xcode. Colors reference iOS system colors for accessibility.

## Color & Style Tokens
| Token | Value (Light) | Value (Dark) | Notes |
| ----- | ------------- | ------------ | ----- |
| BackgroundPrimary | systemBackground | systemBackground | Adaptive |
| BackgroundSecondary | secondarySystemBackground | secondarySystemBackground | Cards / sections |
| Accent | systemGreen | systemGreen | Music / confirmation accent |
| AccentAlt | systemIndigo | systemIndigo | Secondary emphasis |
| TextPrimary | label | label | |
| TextSecondary | secondaryLabel | secondaryLabel | |

Typography: SF Rounded for headings (optional), default SF Pro for body. 

## 1. Onboarding / Auth
```
 -------------------------------------------------
|  🎵  Tune2Gether                                   |
|                                                   |
|  [Illustration Placeholder: abstract crowd]       |
|                                                   |
|  Your music taste, shared.                       |
|  Discover friends & festivals you'll love.       |
|                                                   |
|   • Analyze top artists & genres                 |
|   • Match with friends                           |
|   • Get festival recommendations                 |
|                                                   |
|        [ Continue with Spotify ] (Accent filled) |
|                                                   |
|  By continuing you agree to the Terms & Privacy. |
 -------------------------------------------------
```

## 2. Main Tab Bar
```
 -------------------------------------------------
| Profile | Matches | Events | For You            |
 -------------------------------------------------
| (Content of selected tab)                        |
 -------------------------------------------------
|  Ⓟ Profile | ♥ Matches | ♫ Events | ✨ For You    |
 -------------------------------------------------
```
Tab icons (SF Symbols): person, heart, music.note.list, sparkles.

## 3. Profile Screen
```
 -------------------------------------------------
| <Profile>                                        |
| ------------------------------------------------ |
|  [Avatar Circle 64px]  Display Name              |
|  Country: DE                                     |
|                                                  |
|  Taste Summary                                   |
|  ------------------------------------------------|
|  Top Genres: rock, indie, alt, electronic        |
|  Top Artists: Artist A, Artist B, Artist C       |
|                                                  |
|  [ View Detailed Taste Breakdown ] (Secondary)   |
 -------------------------------------------------
```
Future detail sheet: radial genre distribution chart + timeline.

## 4. Matches Screen
```
 -------------------------------------------------
| <Matches>                                       🔄|
| ------------------------------------------------ |
|  FriendUsername1    Score 87%                    |
|   Genres: rock, indie                            |
|   Shared Artists: Artist A, Artist C             |
| ------------------------------------------------ |
|  FriendUsername2    Score 73%                    |
|   Genres: electronic, techno                     |
|   Shared Artists: DJ X                           |
| ------------------------------------------------ |
|  Empty State (no matches yet):                  |
|   "Connect with friends to see compatibility."  |
 -------------------------------------------------
```
Potential accent for high score (>=80%) pill background.

## 5. Events Screen
```
 -------------------------------------------------
| <Events>                    [Filter ⌄]           |
| ------------------------------------------------ |
| Rock am Ring  •  Nürburg  •  06–08 Jun 2025      |
|  Genres: rock, metal, alternative                |
|  [Media ▸▸▸]  (horizontal thumbnails from IG)    |
|  [Open Website]                                  |
| ------------------------------------------------ |
| Fusion Festival • Lärz • 25–29 Jun 2025          |
|  Genres: electronic, techno, house               |
|  [Media ▸▸▸]                                     |
| ------------------------------------------------ |
|  Empty: "No events match your genres"           |
 -------------------------------------------------
```
Filter: Genre multi-select, Date range, Distance (future geolocation).

## 6. Recommendations (For You)
```
 -------------------------------------------------
| <For You>                                       |
| ------------------------------------------------ |
|  Festival Your Group May Love                   |
|   Based on 4 members' shared techno interest    |
|  ------------------------------------------------|
|  Group Collaboration Suggestion                 |
|   Top overlap: 3 rock / 2 indie across 4 people |
|  ------------------------------------------------|
|  Playlist Idea                                  |
|   12 tracks bridging your genre gap (rock→elec) |
 -------------------------------------------------
```
Recommendation cards: soft rounded rectangles, subtle shadow (elevated).

## 7. Dark Mode Preview (Excerpt - Matches Row)
```
| FriendUsername1    Score 87%                    |
| Genres: rock, indie                             |
```
Background: near black (#000000 true black optional) or system grouped background.
High-score pill: green tint background with 20% opacity.

## 8. Empty / Loading States
| Screen | Loading | Empty |
| ------ | ------- | ----- |
| Profile | Spinner + "Loading profile" | "No profile loaded" + Retry | 
| Matches | Skeleton rows (3) | CTA to invite friends | 
| Events | Spinner centered | Genre-based encouragement line | 
| For You | Shimmer placeholder cards | "No recommendations yet" | 

## 9. Accessibility Notes
- Minimum tap targets 44pt.
- Dynamic Type: Use `.font(.title2)`, `.body`, `.caption` (no fixed sizes).
- Provide `accessibilityLabel` for score: "Compatibility 87 percent".

## 10. Asset Placeholders
- Illustration: abstract gradient wave (avoid Spotify trademark until approved).
- Avatar: system placeholder person.crop.circle if no image.

## 11. Animation Hints
- Onboarding button press: subtle scale 0.96 -> 1.0 spring.
- Tab switch: default fade or matched geometry for header.
- Match score appearance: slide + fade.

## 12. Future Visual Enhancements
- Genre chip cloud with interactive filtering.
- Radial chord diagram for shared artists (later, with Swift Charts).
- Festival map cluster view (MapKit) with gradient arcs.

## 13. Nearby Screen (Proximity)
```
 -------------------------------------------------
| <Nearby>                                        |
| ------------------------------------------------|
| Friend A          Immediate (<2m)        92%    |
| Friend B          Near (2-6m)            68%    |
| Unknown 3f7a      Far (>6m)              41%    |
| ------------------------------------------------|
|  Searching for nearby users... (empty state)    |
 -------------------------------------------------
Legend: Confidence ring = quality of estimate.     
```

---
This textual mock acts as a contract for initial implementation. Update once real design assets or Figma frames exist.
