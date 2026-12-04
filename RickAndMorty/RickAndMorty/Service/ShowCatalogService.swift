import Foundation

/// Loads episodes, locations, and related characters. Older bookmarks can recover missing episode references from the API.
///
/// - Author: Stefan Bayne
/// - Since: 2026-12-04
struct ShowCatalogService {
    func episodeIDs(for character: Character) async throws -> [Int] {
        let references: [URL]
        if let episodes = character.episode {
            references = episodes
        } else {
            let updated = try await fetch(Character.self, resource: "character", ids: [character.id])
            references = updated.episode ?? []
        }
        return Set(references.compactMap { $0.catalogID(for: "episode") }).sorted()
    }

    func episodes(ids: [Int]) async throws -> [ShowEpisode] {
        try await fetchMany(ShowEpisode.self, resource: "episode", ids: ids)
            .sorted { $0.id < $1.id }
    }

    func allEpisodes() async throws -> [ShowEpisode] {
        let first = try await episodePage(1)
        var episodes = first.results
        if first.info.pages > 1 {
            for page in 2...first.info.pages {
                let next = try await episodePage(page)
                episodes.append(contentsOf: next.results)
            }
        }
        return episodes.sorted { $0.id < $1.id }
    }

    private struct EpisodePage: Decodable {
        struct Info: Decodable {
            let pages: Int
        }

        let info: Info
        let results: [ShowEpisode]
    }

    private func episodePage(_ page: Int) async throws -> EpisodePage {
        guard let url = URL(string: "https://rickandmortyapi.com/api/episode?page=\(page)") else {
            throw URLError(.badURL)
        }
        return try await fetch(EpisodePage.self, at: url)
    }

    func location(id: Int) async throws -> ShowLocation {
        try await fetch(ShowLocation.self, resource: "location", ids: [id])
    }

    func characters(ids: [Int]) async throws -> [Character] {
        try await fetchMany(Character.self, resource: "character", ids: ids)
    }

    private func fetchMany<Value: Decodable>(_ type: Value.Type, resource: String, ids: [Int]) async throws -> [Value] {
        if ids.isEmpty { return [] }
        if ids.count == 1 { return [try await fetch(type, resource: resource, ids: ids)] }
        return try await fetch([Value].self, resource: resource, ids: ids)
    }

    private func fetch<Value: Decodable>(_ type: Value.Type, resource: String, ids: [Int]) async throws -> Value {
        let path = ids.map(String.init).joined(separator: ",")
        guard let url = URL(string: "https://rickandmortyapi.com/api/\(resource)/\(path)") else {
            throw URLError(.badURL)
        }
        return try await fetch(type, at: url)
    }

    private func fetch<Value: Decodable>(_ type: Value.Type, at url: URL) async throws -> Value {
        let (data, response) = try await URLSession.shared.data(from: url)
        guard let response = response as? HTTPURLResponse, response.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return try decoder.decode(type, from: data)
    }
}
