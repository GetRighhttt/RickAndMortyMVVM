import Foundation

/// Loads character pages and treats an empty filtered search as a successful result.
///
/// - Author: Stefan Bayne
/// - Since: 2022-11-28
struct CharacterService {
    func firstPage(matching filters: CharacterFilters) async throws -> CharacterResult {
        var endpoint = URLComponents()
        endpoint.scheme = "https"
        endpoint.host = "rickandmortyapi.com"
        endpoint.path = "/api/character"
        var query: [URLQueryItem] = []
        if !filters.name.isEmpty {
            query.append(URLQueryItem(name: "name", value: filters.name))
        }
        if filters.gender != .all {
            query.append(URLQueryItem(name: "gender", value: filters.gender.rawValue))
        }
        endpoint.queryItems = query.isEmpty ? nil : query
        guard let url = endpoint.url else { throw URLError(.badURL) }
        return try await fetchPage(at: url, allowsEmptyResult: !query.isEmpty)
    }

    func fetchPage(at url: URL, allowsEmptyResult: Bool = false) async throws -> CharacterResult {
        let (data, response) = try await URLSession.shared.data(from: url)
        guard let response = response as? HTTPURLResponse else { throw URLError(.badServerResponse) }
        if allowsEmptyResult && response.statusCode == 404 {
            return CharacterResult(info: .init(next: nil), results: [])
        }
        guard response.statusCode == 200 else { throw URLError(.badServerResponse) }
        return try JSONDecoder().decode(CharacterResult.self, from: data)
    }
}
