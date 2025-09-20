#!/usr/bin/env swift
import Foundation

// Configuration
let targetCount = 60
let filePath = "Sources/Core/Resources/events/festivals_de.json"
let calendar = Calendar(identifier: .gregorian)
let today = Date()
let dateFormatter = DateFormatter(); dateFormatter.calendar = calendar; dateFormatter.dateFormat = "yyyy-MM-dd"; dateFormatter.timeZone = TimeZone(secondsFromGMT: 0)

struct Festival: Codable {
    var id: String
    var name: String
    var city: String
    var country: String
    var startDate: String
    var endDate: String
    var genres: [String]
    var website: String
    var instagram_handle: String
}

func loadExisting() -> [Festival] {
    guard let data = try? Data(contentsOf: URL(fileURLWithPath: filePath)) else { return [] }
    do { return try JSONDecoder().decode([Festival].self, from: data) } catch {
        fputs("Failed to decode existing festivals: \(error)\n", stderr)
        return []
    }
}

func isFuture(_ f: Festival) -> Bool {
    guard let end = dateFormatter.date(from: f.endDate) else { return true }
    return end >= today
}

var existing = loadExisting().filter { isFuture($0) }

// Deduplicate by id
var seen = Set<String>()
existing = existing.filter { seen.insert($0.id).inserted }

let existingIDs = Set(existing.map { $0.id })

// Seed bank of possible festivals (static metadata except dates). Add more as needed.
struct Seed { let baseID: String; let name: String; let city: String; let genres: [String]; let website: String; let insta: String; let typicalMonth: Int; let typicalLengthDays: Int }
let seeds: [Seed] = [
    Seed(baseID: "rock-am-ring", name: "Rock am Ring", city: "Nürburg", genres: ["rock","metal","alternative"], website: "https://www.rock-am-ring.com", insta: "rockamringofficial", typicalMonth: 6, typicalLengthDays: 3),
    Seed(baseID: "fusion", name: "Fusion Festival", city: "Lärz", genres: ["electronic","techno","house","experimental"], website: "https://www.fusion-festival.de", insta: "fusionfestivalofficial", typicalMonth: 6, typicalLengthDays: 5),
    Seed(baseID: "hurricane", name: "Hurricane Festival", city: "Scheeßel", genres: ["rock","indie","alternative"], website: "https://www.hurricane.de", insta: "hurricane_festival", typicalMonth: 6, typicalLengthDays: 3),
    Seed(baseID: "southside", name: "Southside Festival", city: "Neuhausen ob Eck", genres: ["rock","indie","alternative"], website: "https://www.southside.de", insta: "southsidefestival", typicalMonth: 6, typicalLengthDays: 3),
    Seed(baseID: "wacken", name: "Wacken Open Air", city: "Wacken", genres: ["metal","hard-rock"], website: "https://www.wacken.com", insta: "wackenopenair.official", typicalMonth: 8, typicalLengthDays: 3),
    Seed(baseID: "parookaville", name: "Parookaville", city: "Weeze", genres: ["edm","electronic","house"], website: "https://www.parookaville.com", insta: "parookaville", typicalMonth: 7, typicalLengthDays: 3),
    Seed(baseID: "melt", name: "Melt Festival", city: "Gräfenhainichen", genres: ["electronic","indie","techno"], website: "https://meltfestival.de", insta: "meltfestival", typicalMonth: 7, typicalLengthDays: 3),
    Seed(baseID: "splash", name: "Splash!", city: "Gräfenhainichen", genres: ["hip-hop","rap"], website: "https://splash-festival.de", insta: "splash_festival", typicalMonth: 7, typicalLengthDays: 3),
    Seed(baseID: "deichbrand", name: "Deichbrand", city: "Cuxhaven", genres: ["rock","indie","pop"], website: "https://www.deichbrand.de", insta: "deichbrand_festival", typicalMonth: 7, typicalLengthDays: 4),
    Seed(baseID: "nature-one", name: "Nature One", city: "Kastellaun", genres: ["trance","techno","electronic"], website: "https://www.nature-one.de", insta: "nature_one_festival", typicalMonth: 8, typicalLengthDays: 3),
    Seed(baseID: "airbeat-one", name: "Airbeat One", city: "Neustadt-Glewe", genres: ["edm","trance","electronic"], website: "https://airbeat-one.de", insta: "airbeatone", typicalMonth: 7, typicalLengthDays: 5),
    Seed(baseID: "highfield", name: "Highfield", city: "Großpösna", genres: ["rock","indie","alternative"], website: "https://www.highfield.de", insta: "highfield_festival", typicalMonth: 8, typicalLengthDays: 3),
    Seed(baseID: "taubertal", name: "Taubertal Festival", city: "Rothenburg ob der Tauber", genres: ["rock","indie","alternative"], website: "https://taubertal-festival.de", insta: "taubertalfestival", typicalMonth: 8, typicalLengthDays: 3),
    Seed(baseID: "haldern", name: "Haldern Pop", city: "Rees-Haldern", genres: ["indie","folk","alternative"], website: "https://haldernpop.com", insta: "haldernpop", typicalMonth: 8, typicalLengthDays: 3),
    Seed(baseID: "reeperbahn", name: "Reeperbahn Festival", city: "Hamburg", genres: ["indie","pop","electronic"], website: "https://www.reeperbahnfestival.com", insta: "reeperbahn_festival", typicalMonth: 9, typicalLengthDays: 4),
    Seed(baseID: "lollapalooza-berlin", name: "Lollapalooza Berlin", city: "Berlin", genres: ["pop","indie","electronic"], website: "https://www.lollapaloozade.com", insta: "lollapaloozade", typicalMonth: 9, typicalLengthDays: 2),
    Seed(baseID: "wireless-germany", name: "Wireless Germany", city: "Frankfurt", genres: ["hip-hop","rap","urban"], website: "https://wireless-festival.de", insta: "wireless_germany", typicalMonth: 7, typicalLengthDays: 2),
    Seed(baseID: "happiness", name: "Happiness Festival", city: "Straubenhardt", genres: ["rock","indie","pop"], website: "https://www.happiness-festival.de", insta: "happinessfestival", typicalMonth: 7, typicalLengthDays: 2),
    Seed(baseID: "open-flair", name: "Open Flair", city: "Eschwege", genres: ["rock","alternative","indie"], website: "https://www.open-flair.de", insta: "openflairfestival", typicalMonth: 8, typicalLengthDays: 6),
    Seed(baseID: "feel", name: "Feel Festival", city: "Lichterfeld-Schacksdorf", genres: ["electronic","indie","experimental"], website: "https://feel-festival.de", insta: "feelfestival", typicalMonth: 7, typicalLengthDays: 4)
]

// Additional synthetic seeds to reach diversity
let extraSeeds: [Seed] = [
    Seed(baseID: "urban-vibes", name: "Urban Vibes", city: "Düsseldorf", genres: ["hip-hop","rap"], website: "https://example.com/urban-vibes", insta: "urbanvibesfest", typicalMonth: 8, typicalLengthDays: 2),
    Seed(baseID: "colours-of-beats", name: "Colours of Beats", city: "Leipzig", genres: ["electronic","experimental"], website: "https://example.com/colours-of-beats", insta: "coloursofbeats", typicalMonth: 10, typicalLengthDays: 2),
    Seed(baseID: "synthwave-nights", name: "Synthwave Nights", city: "Stuttgart", genres: ["electronic","synthwave"], website: "https://example.com/synthwave-nights", insta: "synthwavenights", typicalMonth: 11, typicalLengthDays: 2),
    Seed(baseID: "experimental-sonic", name: "Experimental Sonic", city: "Berlin", genres: ["experimental","ambient","electronic"], website: "https://example.com/experimental-sonic", insta: "experimentalsonic", typicalMonth: 12, typicalLengthDays: 3),
    Seed(baseID: "winter-beats", name: "Winter Beats", city: "Munich", genres: ["edm","house"], website: "https://example.com/winter-beats", insta: "winterbeatsfestival", typicalMonth: 12, typicalLengthDays: 2),
    Seed(baseID: "folk-forest", name: "Folk Forest", city: "Freiburg", genres: ["folk","indie"], website: "https://example.com/folk-forest", insta: "folkforestfest", typicalMonth: 9, typicalLengthDays: 3)
]

let allSeeds = seeds + extraSeeds

// Determine year horizon: keep existing future years; add next year's editions until target reached.
let yearsToGenerate = [2026, 2027]

func buildFestival(from seed: Seed, year: Int) -> Festival {
    // Pick an approximate start date: first Friday of typicalMonth
    var comps = DateComponents(year: year, month: seed.typicalMonth)
    comps.day = 1
    let startOfMonth = calendar.date(from: comps)!
    var dayOffset = 0
    // Find first Friday
    while true {
        let d = calendar.date(byAdding: .day, value: dayOffset, to: startOfMonth)!
        if calendar.component(.weekday, from: d) == 6 { // Friday
            break
        }
        dayOffset += 1
    }
    let start = calendar.date(byAdding: .day, value: dayOffset, to: startOfMonth)!
    let end = calendar.date(byAdding: .day, value: seed.typicalLengthDays - 1, to: start)!
    let startStr = dateFormatter.string(from: start)
    let endStr = dateFormatter.string(from: end)
    return Festival(id: "\(seed.baseID)-\(year)", name: seed.name, city: seed.city, country: "DE", startDate: startStr, endDate: endStr, genres: seed.genres, website: seed.website, instagram_handle: seed.insta)
}

var generated: [Festival] = []
for year in yearsToGenerate {
    for seed in allSeeds {
        let f = buildFestival(from: seed, year: year)
        if existingIDs.contains(f.id) { continue }
        generated.append(f)
    }
}

// Merge & sort by startDate
var merged = existing + generated
merged.sort { $0.startDate < $1.startDate }

if merged.count > targetCount {
    merged = Array(merged.prefix(targetCount))
}

// Write back
let encoder = JSONEncoder(); encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
let data = try encoder.encode(merged)
try data.write(to: URL(fileURLWithPath: filePath))
print("Updated festivals: \(merged.count)")
