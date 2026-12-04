import SwiftUI

/// Shows loading and retry states around a catalog request.
///
/// - Author: Stefan Bayne
/// - Since: 2026-12-04
struct CatalogContent<Value, Content: View>: View {
    let description: String
    let load: () async throws -> Value
    @ViewBuilder let content: (Value) -> Content

    @StateObject private var viewModel = CatalogContentViewModel<Value>()
    @State private var attempt = 0

    var body: some View {
        Group {
            switch viewModel.state {
            case .loading:
                ProgressView("Loading \(description)")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 20)
            case .failed:
                VStack(alignment: .leading, spacing: 8) {
                    Text("Couldn’t load \(description).").foregroundStyle(.secondary)
                    Button("Try again") { attempt += 1 }
                        .buttonStyle(.bordered)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 12)
            case .loaded(let value):
                content(value)
            }
        }
        .task(id: attempt) { await viewModel.load(load) }
    }
}

/// Groups a character's episode appearances by season.
struct AppearancesView: View {
    let episodeIDs: [Int]
    @ObservedObject var saved: SavedCharactersViewModel
    private let service = ShowCatalogService()

    var body: some View {
        CatalogContent(description: "appearances") {
            try await service.episodes(ids: episodeIDs)
        } content: { episodes in
            EpisodeList(episodes: episodes, saved: saved, groupsBySeason: true)
        }
        .background(DirectoryColors.background)
        .navigationTitle("Appearances")
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Lets users browse seasons or go straight to the complete episode list.
struct ShowDirectoryView: View {
    enum Mode {
        case seasons
        case episodes

        var title: String {
            switch self {
            case .seasons: "Seasons"
            case .episodes: "Episodes"
            }
        }
    }

    let mode: Mode
    @ObservedObject var saved: SavedCharactersViewModel
    private let service = ShowCatalogService()

    var body: some View {
        CatalogContent(description: mode.title.lowercased()) {
            try await service.allEpisodes()
        } content: { episodes in
            if episodes.isEmpty {
                DirectoryMessage(title: "No episodes listed", detail: "The catalog has no episodes to browse.", symbol: "tv")
            } else if mode == .seasons {
                seasonList(episodes)
            } else {
                EpisodeList(episodes: episodes, saved: saved, groupsBySeason: true)
            }
        }
        .background(DirectoryColors.background)
        .navigationTitle(mode.title)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func seasonList(_ episodes: [ShowEpisode]) -> some View {
        let seasons = Dictionary(grouping: episodes, by: \.season)

        return List(seasons.keys.sorted(), id: \.self) { season in
            let entries = seasons[season] ?? []
            let title = season > 0 ? "Season \(season)" : "Other episodes"
            NavigationLink {
                EpisodeList(episodes: entries, saved: saved, groupsBySeason: false)
                    .navigationTitle(title)
            } label: {
                Label {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(title).font(.headline)
                        Text("\(entries.count) episodes").font(.subheadline).foregroundStyle(.secondary)
                    }
                } icon: {
                    Image(systemName: "rectangle.stack")
                        .foregroundStyle(DirectoryColors.accent)
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
    }
}

private struct EpisodeList: View {
    let episodes: [ShowEpisode]
    @ObservedObject var saved: SavedCharactersViewModel
    let groupsBySeason: Bool

    var body: some View {
        List {
            if groupsBySeason {
                let seasons = Dictionary(grouping: episodes, by: \.season)
                ForEach(seasons.keys.sorted(), id: \.self) { season in
                    Section(season > 0 ? "Season \(season)" : "Other episodes") {
                        rows(seasons[season] ?? [])
                    }
                }
            } else {
                rows(episodes)
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(DirectoryColors.background)
    }

    private func rows(_ episodes: [ShowEpisode]) -> some View {
        ForEach(episodes) { episode in
            NavigationLink {
                EpisodeView(episode: episode, saved: saved)
            } label: {
                VStack(alignment: .leading, spacing: 3) {
                    Text(episode.name).font(.headline)
                    Text(episode.episode).font(.caption.monospaced()).foregroundStyle(.secondary)
                }
            }
        }
    }
}

/// Shows episode details and links cast members to their character profiles.
struct EpisodeView: View {
    let episode: ShowEpisode
    @ObservedObject var saved: SavedCharactersViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(episode.episode)
                        .font(.subheadline.monospaced().weight(.semibold))
                        .foregroundStyle(DirectoryColors.accent)
                    Text(episode.name)
                        .font(.largeTitle.bold())
                        .accessibilityAddTraits(.isHeader)
                    Text(episode.airDate).foregroundStyle(.secondary)
                }
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(DirectoryColors.softAccent, in: RoundedRectangle(cornerRadius: 22))
                RelatedCharactersView(title: "Cast", references: episode.characters, saved: saved)
            }
            .padding(20)
            .frame(maxWidth: 580)
            .frame(maxWidth: .infinity, alignment: .top)
        }
        .background(DirectoryColors.background)
        .navigationTitle("Episode")
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Shows location details and hands off to the separate residents page.
struct LocationSheet: View {
    let reference: LocationReference
    let browseResidents: (ShowLocation) -> Void

    @Environment(\.dismiss) private var dismiss
    private let service = ShowCatalogService()

    var body: some View {
        NavigationStack {
            ScrollView {
                CatalogContent(description: "location") {
                    try await service.location(id: reference.id)
                } content: { location in
                    VStack(alignment: .leading, spacing: 12) {
                        if !location.type.isEmpty {
                            LabeledContent("Type") {
                                Text(location.type).foregroundStyle(.primary)
                            }
                        }
                        if !location.dimension.isEmpty {
                            LabeledContent("Dimension") {
                                Text(location.dimension.capitalizedIfUnknown).foregroundStyle(.primary)
                            }
                        }
                        if location.residents.isEmpty {
                            Text("No residents listed").foregroundStyle(.secondary)
                        } else {
                            Button {
                                browseResidents(location)
                                dismiss()
                            } label: {
                                Label("Browse residents", systemImage: "person.2")
                                    .frame(maxWidth: .infinity, minHeight: 40)
                                    .foregroundStyle(DirectoryColors.onAccent)
                            }
                            .buttonStyle(.borderedProminent)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(24)
            }
            .background(DirectoryColors.background)
            .navigationTitle(reference.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
}

/// Pages through the characters listed as residents of a location.
struct LocationResidentsView: View {
    let location: ShowLocation
    @ObservedObject var saved: SavedCharactersViewModel

    var body: some View {
        ScrollView {
            RelatedCharactersView(title: "Residents", references: location.residents, saved: saved)
                .padding(20)
                .frame(maxWidth: 580)
                .frame(maxWidth: .infinity, alignment: .top)
        }
        .background(DirectoryColors.background)
        .navigationTitle(location.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct RelatedCharactersView: View {
    let title: String
    @ObservedObject var saved: SavedCharactersViewModel
    @StateObject private var viewModel: RelatedCharactersViewModel

    init(title: String, references: [URL], saved: SavedCharactersViewModel) {
        self.title = title
        self.saved = saved
        _viewModel = StateObject(wrappedValue: RelatedCharactersViewModel(references: references))
    }

    var body: some View {
        LazyVStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(.title2.bold())
                .accessibilityAddTraits(.isHeader)
                .padding(.bottom, 8)

            ForEach(viewModel.characters) { character in
                NavigationLink {
                    CharacterProfile(character: character, saved: saved)
                } label: {
                    CharacterRow(character: character, portrait: character.thumbnail)
                }
                .buttonStyle(.plain)
                Divider()
            }

            if viewModel.isLoading {
                ProgressView("Loading characters").padding(.vertical, 14)
            } else if viewModel.hasMore {
                VStack(alignment: .leading, spacing: 8) {
                    if viewModel.loadFailed {
                        Text("Couldn’t load characters.").foregroundStyle(.secondary)
                    }
                    Button(viewModel.loadFailed ? "Try again" : "Load more characters") {
                        Task { await viewModel.loadMore() }
                    }
                    .buttonStyle(.bordered)
                }
                .padding(.vertical, 14)
            } else if viewModel.characters.isEmpty {
                Text("No characters listed").foregroundStyle(.secondary)
            }
        }
        .task {
            if viewModel.characters.isEmpty { await viewModel.loadMore() }
        }
    }
}

extension String {
    var capitalizedIfUnknown: String { lowercased() == "unknown" ? "Unknown" : self }
}
