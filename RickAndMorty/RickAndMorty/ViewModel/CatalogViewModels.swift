import Combine
import Foundation

/// Tracks one catalog request and keeps a successful result for the lifetime of the screen.
///
/// - Author: Stefan Bayne
/// - Since: 2026-12-04
@MainActor
final class CatalogContentViewModel<Value>: ObservableObject {
    enum State {
        case loading
        case loaded(Value)
        case failed
    }

    @Published private(set) var state: State = .loading

    func load(_ request: () async throws -> Value) async {
        if case .loaded = state { return }
        state = .loading
        do {
            let value = try await request()
            try Task.checkCancellation()
            state = .loaded(value)
        } catch {
            if !Task.isCancelled { state = .failed }
        }
    }
}

/// Loads referenced characters in batches and presents them in the order of the source list.
@MainActor
final class RelatedCharactersViewModel: ObservableObject {
    @Published private(set) var characters: [Character] = []
    @Published private(set) var isLoading = false
    @Published private(set) var loadFailed = false

    private let ids: [Int]
    private let service: ShowCatalogService
    private var offset = 0

    var hasMore: Bool { offset < ids.count }

    init(references: [URL], service: ShowCatalogService = ShowCatalogService()) {
        var seen: Set<Int> = []
        ids = references.compactMap { $0.catalogID(for: "character") }
            .filter { seen.insert($0).inserted }
        self.service = service
    }

    func loadMore() async {
        guard hasMore, !isLoading else { return }
        isLoading = true
        loadFailed = false
        defer { isLoading = false }
        let page = Array(ids.dropFirst(offset).prefix(20))

        do {
            let result = try await service.characters(ids: page)
            try Task.checkCancellation()
            let lookup = Dictionary(result.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
            characters.append(contentsOf: page.compactMap { lookup[$0] })
            offset += page.count
        } catch {
            if !Task.isCancelled { loadFailed = true }
        }
    }
}
