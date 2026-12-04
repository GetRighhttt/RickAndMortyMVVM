import Combine
import Foundation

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

    var hasNextPage: Bool { nextPage != nil }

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
        appendFailed = false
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

    func loadMore() async {
        guard let url = nextPage, !isLoadingMore, case .loaded(let characters) = state else { return }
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
