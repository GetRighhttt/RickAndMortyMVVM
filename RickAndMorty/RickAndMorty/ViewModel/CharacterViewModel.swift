import Combine
import Foundation

/// Owns character search, refresh, and pagination for the directory.
///
/// - Author: Stefan Bayne
/// - Since: 2022-11-28
@MainActor
final class CharacterViewModel: ObservableObject {
    enum State {
        case idle
        case loading
        case loaded([Character])
        case failed
    }

    @Published private(set) var state: State = .idle
    @Published private var nextPage: URL?
    @Published private(set) var isLoadingMore = false
    @Published private(set) var appendFailed = false
    @Published private(set) var refreshFailed = false
    @Published private(set) var isRefreshing = false

    var hasNextPage: Bool { nextPage != nil }
    var canRefresh: Bool {
        if case .loaded = state { return !isRefreshing }
        return false
    }

    private var searchID = UUID()
    private let service: CharacterService

    init(service: CharacterService) {
        self.service = service
    }

    func loadCharacters(matching selection: CharacterFilters) async {
        let id = UUID()
        searchID = id
        nextPage = nil
        isLoadingMore = false
        isRefreshing = false
        appendFailed = false
        refreshFailed = false
        state = .loading
        do {
            var filters = selection
            filters.name = filters.name.trimmingCharacters(in: .whitespacesAndNewlines)
            if !filters.name.isEmpty {
                try await Task.sleep(for: .milliseconds(300))
            }
            let page = try await service.firstPage(matching: filters)
            guard searchID == id, !Task.isCancelled else { return }
            nextPage = page.info.next
            state = .loaded(page.results)
        } catch {
            guard searchID == id, !Task.isCancelled else { return }
            state = .failed
        }
    }

    func refresh(matching selection: CharacterFilters) async {
        guard canRefresh else { return }
        let id = UUID()
        searchID = id
        isRefreshing = true
        isLoadingMore = false
        refreshFailed = false
        defer {
            if searchID == id { isRefreshing = false }
        }
        do {
            var filters = selection
            filters.name = filters.name.trimmingCharacters(in: .whitespacesAndNewlines)
            let page = try await service.firstPage(matching: filters)
            guard searchID == id, !Task.isCancelled else { return }
            nextPage = page.info.next
            appendFailed = false
            state = .loaded(page.results)
        } catch {
            guard searchID == id, !Task.isCancelled else { return }
            refreshFailed = true
        }
    }

    func loadMore() async {
        guard let url = nextPage, !isRefreshing, !isLoadingMore,
              case .loaded(let characters) = state else { return }
        let id = searchID
        isLoadingMore = true
        appendFailed = false
        defer {
            if searchID == id { isLoadingMore = false }
        }
        do {
            let page = try await service.fetchPage(at: url)
            guard searchID == id else { return }
            var seen = Set(characters.map(\.id))
            let additions = page.results.filter { seen.insert($0.id).inserted }
            nextPage = page.info.next == url ? nil : page.info.next
            state = .loaded(characters + additions)
        } catch {
            if searchID == id { appendFailed = true }
        }
    }
}
