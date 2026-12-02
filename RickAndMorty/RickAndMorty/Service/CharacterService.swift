import Foundation

struct CharacterService {
    func firstPage(named name: String) async throws -> CharacterResult {
        var endpoint = URLComponents()
        endpoint.scheme = "https"
        endpoint.host = "rickandmortyapi.com"
        endpoint.path = "/api/character"
        if !name.isEmpty {
            endpoint.queryItems = [URLQueryItem(name: "name", value: name)]
        }
        guard let url = endpoint.url else { throw URLError(.badURL) }
        return try await fetchPage(at: url, allowsEmptyResult: !name.isEmpty)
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
