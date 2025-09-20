# Tune2Gether Privacy Policy (Test Launch Draft)

Effective Date: 2025-09-15

## Summary
Tune2Gether processes minimal personal data to provide music taste matching, event suggestions, and (optional) nearby friend discovery. We avoid collecting raw listening history or unnecessary personal identifiers.

## Data We Access (Through Spotify)
| Category | Purpose | Stored? | Retention |
| -------- | ------- | ------- | --------- |
| Top Artists / Tracks (aggregated) | Build taste profile | Locally only | Until user deletes app / profile reset |
| Display Name, Country, Avatar URL | Personalize profile | Locally only | Same as above |
| Access & Refresh Tokens | API requests | Secure Keychain | Rotated / removed on logout |

## Proximity (Optional)
- Uses rolling ephemeral Bluetooth identifiers (not real names) to estimate coarse distance categories.
- No GPS used for proximity.
- No proximity history is transmitted off-device.

## Event Media (Instagram)
- Currently placeholder images only; no Instagram user data fetched.
- Future integration will strictly embed public event media with proper attribution.

## Data Sharing
We do not share personal or taste data with third parties at this test stage.

## User Controls
- Revoke Spotify access: via in-app logout (future) or your Spotify account dashboard.
- Delete Data: uninstall app (local only). Backend deletion endpoint will be added when remote storage is introduced.

## Security
- Tokens stored in Keychain (iOS secure storage).
- Ephemeral proximity IDs rotate periodically to limit tracking risk.

## Children
Not directed to children under 13. Do not use if under local minimum digital consent age.

## Changes
Material updates will be versioned in this file with date stamps.

## Contact
Email (placeholder): privacy@tune2gether.example

---
This draft is for an internal / TestFlight validation phase and will be refined before public App Store release.
