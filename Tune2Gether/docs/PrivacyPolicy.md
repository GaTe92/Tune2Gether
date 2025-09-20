# Privacy Policy (Draft)

Last Updated: 2025-09-15

This draft policy describes how Tune2Gether ("we", "our", "the App") processes limited Spotify account data and device signals to provide music taste profiling, friend compatibility, event recommendations, and optional proximity discovery.

> NOTE: Replace placeholder company/legal entity and contact email before production launch.

## 1. Data Controller
Name: [Your Legal Entity / Individual Name]
Contact Email (Data Requests): privacy@example.com
Jurisdiction: [Country]

## 2. Summary
We minimize data. All processing currently happens on-device. We do not operate a backend for user profiles at this stage. Revoking Spotify access or deleting the app removes data.

## 3. Data Categories & Purposes
| Category | Examples | Source | Purpose | Stored? | Retention |
|----------|----------|--------|---------|---------|-----------|
| Spotify Basic Profile | Display name (if requested), country (optional) | Spotify API | Personalization (future) | No (transient in memory) | Session only |
| Top Artists | IDs, names, genres | Spotify API | Build taste vector + show list | Cached (limited) | 5 min TTL cache |
| Top Tracks | IDs, names, artist names, preview URL (not always) | Spotify API | Display list, taste aggregation | Cached (limited) | 5 min TTL cache |
| Taste Vector | Normalized genre weights | Derived locally | Matching & recommendations | Cached | 5 min TTL cache |
| Proximity Identifiers | Rolling ephemeral IDs (BLE) | Generated on device | Nearby friend discovery | Memory only | Ephemeral |
| Device Heading (optional) | Compass/attitude readings | CoreMotion (if flag enabled) | Direction estimation | Memory only | Ephemeral |
| Logs (non-PII) | Error categories, retry events | App internal | Diagnostics | Local (system logs) | Until OS purges |

## 4. Legal Bases (GDPR)
| Processing | Legal Basis |
|-----------|-------------|
| Spotify linking & taste profile | Art. 6(1)(b) performance of a contract |
| Matching & recommendations | Art. 6(1)(b) performance of a contract |
| Proximity feature (user-enabled) | Art. 6(1)(b) + user action; legitimate interest (Art. 6(1)(f)) in providing optional social discovery |
| Logging (non-PII resilience) | Legitimate interest (service reliability) |
| Advanced heading sensor data | Legitimate interest; user toggled feature |

## 5. No Sale / No Third-Party Sharing
We do not sell or share personal data with advertisers. We do not transfer data to third-party processors at this prototype stage.

## 6. Your Rights (EU / UK / Similar)
You may request: access, correction, deletion, restriction, objection. Since data is local-only, deletion = remove the app or use the in-app Clear Data control (when implemented). For formal requests, email privacy@example.com.

## 7. Revoking Spotify Access
You can revoke authorization from your Spotify Account > Apps. The App will lose access on next token refresh; cached taste data invalidates automatically.

## 8. Children
Not directed to children under 13. If your jurisdiction defines higher digital consent age (e.g., 16 in some EU states), you must meet that requirement before using the App.

## 9. Security
- OAuth tokens stored in iOS Keychain.
- No plaintext tokens in logs.
- Ephemeral proximity IDs rotate; no GPS tracking.

## 10. International Transfers
None at this stage (no backend). If a backend is introduced later, this section will be updated (e.g., hosting region, safeguards).

## 11. Changes
Material changes will update this date and appear in the repository CHANGELOG.

## 12. Contact
privacy@example.com

---
Draft status: Replace placeholders and obtain legal counsel review before production release.
