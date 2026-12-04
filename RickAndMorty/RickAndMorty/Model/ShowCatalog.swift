import Foundation

/// Decodes an episode and derives its season from its episode code.
///
/// - Author: Stefan Bayne
/// - Since: 2026-12-04
struct ShowEpisode: Decodable, Identifiable {
    let id: Int
    let name: String
    let airDate: String
    let episode: String
    let characters: [URL]

    var season: Int { Int(episode.dropFirst().prefix(while: \.isNumber)) ?? 0 }
}

/// Decodes a location and the API references for its residents.
struct ShowLocation: Decodable, Identifiable {
    let id: Int
    let name: String
    let type: String
    let dimension: String
    let residents: [URL]
}

/// Checks the location reference format before the profile offers the location sheet.
struct LocationReference: Identifiable {
    let id: Int
    let name: String

    init?(name: String, endpoint: String) {
        guard let url = URL(string: endpoint), let id = url.catalogID(for: "location") else { return nil }
        self.id = id
        self.name = name
    }
}

extension URL {
    func catalogID(for resource: String) -> Int? {
        let parts = path.split(separator: "/")
        guard parts.count == 3, parts[0] == "api", parts[1] == resource,
              let id = Int(parts[2]), id > 0 else { return nil }
        return id
    }
}
