import Foundation

// Minimal CLI diagnostic to be run via `swift Scripts/environment_smoke_check.swift`
// Verifies that required environment variables are present for a functional auth flow.

let required = ["SPOTIFY_CLIENT_ID"]
var missing: [String] = []
for key in required {
    let val = ProcessInfo.processInfo.environment[key] ?? ""
    if val.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { missing.append(key) }
}
if missing.isEmpty {
    print("Environment smoke check: OK (all required keys present)")
    exit(0)
} else {
    fputs("Missing required keys: \(missing.joined(separator: ", "))\n", stderr)
    exit(1)
}
