import Foundation

/// Persists bookmarked character records in UserDefaults.
///
/// - Author: Stefan Bayne
/// - Since: 2026-12-04
struct SavedCharacterStore {
    private let defaults: UserDefaults
    private let key = "savedCharacters"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load() -> [Character] {
        guard let data = defaults.data(forKey: key) else { return [] }
        return (try? JSONDecoder().decode([Character].self, from: data)) ?? []
    }

    func save(_ characters: [Character]) throws {
        defaults.set(try JSONEncoder().encode(characters), forKey: key)
    }
}
