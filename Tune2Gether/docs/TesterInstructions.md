# Tester Instructions (Internal Beta)

Thanks for helping test Tune2Gether. Please follow these steps and note any issues.

## 1. Onboarding
1. Install via TestFlight invite.
2. Launch and tap "Continue with Spotify"; approve requested scope.
3. After profile loads (top genres visible), proceed.

## 2. Adding Friends (Temporary Flow)
Use Debug / Feature Flags screen > Manual Add Friend (if available) or provided stub UI to enter a friend name and genre hints. This is local only.
Add at least 2-3 friends with varying tastes (e.g., metal vs. electronic vs. indie) for better group recommendations.

## 3. Matching & Group Recommendations
1. Open Matches tab – confirm each friend shows a score (non-zero if overlapping genres/artists).
2. Create a group selection (2+ friends) then view Events – note which festivals rank highly.
3. Change the group (swap a friend) – verify recommendation order adapts.

## 4. Proximity (Two Devices)
1. On both devices enable Proximity from its tab.
2. Wait up to ~10 seconds; each device should list the other.
3. (Optional) Enable advanced heading flag and move while turning; report if arrow feels erratic.

## 5. Caching & Logout
1. Log out (Settings / Profile area) then log back in – profile should rebuild.
2. Use Clear Local Data (Legal screen) – app should reset to initial state on relaunch.

## 6. Accessibility Pass (If Able)
Turn on VoiceOver and ensure main tabs can be navigated and labels make sense.

## 7. Report Issues
Send: device model, iOS version, steps, expected vs. actual, and if reproducible.

## 8. Completion
When done, provide general sentiment and any feature wishes.

---
Thank you!
