import Combine
import Foundation

/// Updates bookmark state through the store and tracks the most recent removal for undo.
///
/// - Author: Stefan Bayne
/// - Since: 2026-12-04
@MainActor
final class SavedCharactersViewModel: ObservableObject {
    private struct Removal {
        let character: Character
        let index: Int
    }

    @Published private(set) var characters: [Character]
    @Published private var lastRemoval: Removal?
    @Published var saveFailed = false

    private let store: SavedCharacterStore

    init(store: SavedCharacterStore = SavedCharacterStore()) {
        self.store = store
        characters = store.load()
    }

    var removedCharacterName: String? { lastRemoval?.character.name }

    func contains(_ character: Character) -> Bool {
        characters.contains { $0.id == character.id }
    }

    func toggle(_ character: Character) {
        if contains(character) {
            _ = update(characters.filter { $0.id != character.id })
        } else if update(characters + [character]), lastRemoval?.character.id == character.id {
            lastRemoval = nil
        }
    }

    func remove(_ character: Character) {
        guard let index = characters.firstIndex(where: { $0.id == character.id }) else { return }
        var updated = characters
        updated.remove(at: index)
        if update(updated) {
            lastRemoval = Removal(character: character, index: index)
        }
    }

    func undoRemoval() {
        guard let removal = lastRemoval else { return }
        var updated = characters
        updated.insert(removal.character, at: min(removal.index, updated.count))
        if update(updated) { lastRemoval = nil }
    }

    func removeAll() {
        if update([]) { lastRemoval = nil }
    }

    private func update(_ updated: [Character]) -> Bool {
        do {
            try store.save(updated)
            characters = updated
            return true
        } catch {
            saveFailed = true
            return false
        }
    }
}
