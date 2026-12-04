import SwiftUI

/// Hosts the searchable character grid, directory menu, and Saved shortcut.
///
/// - Author: Stefan Bayne
/// - Since: 2022-11-28
struct ContentView: View {
    private enum DirectoryDestination: Hashable {
        case seasons
        case episodes
    }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @FocusState private var searching: Bool
    @Namespace private var portraits
    @StateObject private var viewModel: CharacterViewModel
    @State private var path = NavigationPath()
    @State private var filters = CharacterFilters()
    @StateObject private var saved = SavedCharactersViewModel()

    let profileName: String
    let signOut: () -> Void

    init(vm: CharacterViewModel, profileName: String, signOut: @escaping () -> Void) {
        _viewModel = StateObject(wrappedValue: vm)
        self.profileName = profileName
        self.signOut = signOut
    }

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                switch viewModel.state {
                case .idle, .loading:
                    ProgressView("Loading characters")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                case .loaded(let characters) where characters.isEmpty:
                    DirectoryMessage(
                        title: "No matching characters",
                        detail: "Try another name or change the gender filter.",
                        symbol: "magnifyingglass"
                    )
                case .loaded(let characters):
                    directory(characters)
                case .failed:
                    VStack(spacing: 12) {
                        Text("Couldn’t load characters")
                            .font(.headline)
                        Button("Try again") {
                            Task { await viewModel.loadCharacters(matching: filters) }
                        }
                        .buttonStyle(.bordered)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .safeAreaInset(edge: .top, spacing: 0) {
                VStack(spacing: 0) {
                    directoryControls
                    if filters.gender != CharacterFilters().gender {
                        Button { filters.gender = CharacterFilters().gender } label: {
                            Label(filters.gender.label, systemImage: "xmark.circle.fill")
                                .font(.subheadline)
                                .frame(minHeight: 44)
                        }
                        .accessibilityHint("Clear gender filter")
                    }
                }
                .background(DirectoryColors.background)
            }
            .safeAreaInset(edge: .bottom, spacing: 0) { if !searching && !typeSize.isAccessibilitySize { showLinks } }
            .background(DirectoryColors.background)
            .navigationTitle("Characters")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: DirectoryDestination.self) { destination in
                switch destination {
                case .seasons:
                    ShowDirectoryView(mode: .seasons, saved: saved)
                case .episodes:
                    ShowDirectoryView(mode: .episodes, saved: saved)
                }
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    directoryMenu
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink {
                        SavedCharactersView(viewModel: saved)
                    } label: {
                        Label("Saved characters", systemImage: "bookmark")
                    }
                }
            }
        }
        .tint(DirectoryColors.accent)
        .alert("Couldn’t update saved characters", isPresented: $saved.saveFailed) {
            Button("OK", role: .cancel) {}
        }
        .task(id: filters) { await viewModel.loadCharacters(matching: filters) }
    }

    private var directoryMenu: some View {
        Menu {
            Section {
                Button("Seasons", systemImage: "rectangle.stack") { open(.seasons) }
                Button("Episodes", systemImage: "play.rectangle") { open(.episodes) }
            }
            if typeSize.isAccessibilitySize {
                Section { resourceLinks }
            }
            Section(profileName) {
                if let project = URL(string: "https://github.com/GetRighhttt/RickAndMortyMVVM") {
                    ShareLink(item: project) { Label("Share app", systemImage: "square.and.arrow.up") }
                }
                Button("Sign out", systemImage: "rectangle.portrait.and.arrow.right", action: signOut)
            }
        } label: {
            Label("Directory", systemImage: "list.bullet")
        }
    }

    private func open(_ destination: DirectoryDestination) {
        searching = false
        path.append(destination)
    }

    private var showLinks: some View {
        HStack(spacing: 10) { resourceLinks }
            .font(.caption.weight(.medium))
            .frame(maxWidth: .infinity)
            .background(.regularMaterial)
    }

    @ViewBuilder
    private var resourceLinks: some View {
        if let videos = URL(string: "https://www.youtube.com/results?search_query=rick+and+morty") {
            Link("YouTube", destination: videos)
                .frame(minHeight: 44)
        }
        if !typeSize.isAccessibilitySize { footerSeparator }
        if let website = URL(string: "https://www.adultswim.com/rick-and-morty") {
            Link("Website", destination: website)
                .frame(minHeight: 44)
        }
        if !typeSize.isAccessibilitySize { footerSeparator }
        if let adultSwim = URL(string: "https://www.adultswim.com/videos/rick-and-morty") {
            Link("Adult Swim", destination: adultSwim)
                .frame(minHeight: 44)
        }
    }

    private var footerSeparator: some View {
        Text("·")
            .foregroundStyle(.secondary)
            .accessibilityHidden(true)
    }

    private var directoryControls: some View {
        HStack {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                TextField("Search characters", text: $filters.name)
                    .focused($searching)
                    .autocorrectionDisabled()
                    .submitLabel(.search)
                if !filters.name.isEmpty {
                    Button { filters.name = "" } label: {
                        Image(systemName: "xmark.circle.fill")
                    }
                    .accessibilityLabel("Clear search")
                }
            }
            .padding(.horizontal, 14)
            .frame(minHeight: 44)
            .background(DirectoryColors.surface, in: Capsule())
            genderFilter
            Button {
                Task { await viewModel.refresh(matching: filters) }
            } label: {
                Group {
                    if viewModel.isRefreshing {
                        ProgressView()
                    } else {
                        Image(systemName: "arrow.clockwise")
                    }
                }
                .frame(width: 44, height: 44)
            }
            .accessibilityLabel(viewModel.isRefreshing ? "Refreshing characters" : "Refresh characters")
            .disabled(!viewModel.canRefresh)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .frame(maxWidth: 640)
        .frame(maxWidth: .infinity)
        .background(DirectoryColors.background)
    }

    private var genderFilter: some View {
        Menu {
            Picker("Gender", selection: $filters.gender) {
                ForEach(CharacterFilters.Gender.allCases) { gender in
                    Text(gender.label).tag(gender)
                }
            }
        } label: {
            Label(filters.gender.label, systemImage: "line.3.horizontal.decrease.circle")
                .font(.subheadline.weight(.medium))
                .labelStyle(.iconOnly)
                .frame(width: 44)
                .frame(minHeight: 44)
                .background(DirectoryColors.softAccent, in: Circle())
        }
        .accessibilityLabel("Gender filter")
        .accessibilityValue(filters.gender.label)
    }

    private func directory(_ characters: [Character]) -> some View {
        ScrollView {
            VStack(spacing: 0) {
                if viewModel.refreshFailed {
                    VStack(spacing: 8) {
                        Text("Couldn’t refresh characters.")
                        Button("Retry refresh") {
                            Task { await viewModel.refresh(matching: filters) }
                        }
                        .buttonStyle(.bordered)
                    }
                    .padding(.vertical, 12)
                    .frame(maxWidth: .infinity)
                }
                characterGrid(characters)
                if viewModel.hasNextPage {
                    if viewModel.isLoadingMore {
                        ProgressView("Loading more characters").padding()
                    } else {
                        VStack(spacing: 6) {
                            if viewModel.appendFailed {
                                Text("Couldn’t load the next page.")
                                    .foregroundStyle(.secondary)
                            }
                            Button(viewModel.appendFailed ? "Retry next page" : "Load more characters") {
                                Task { await viewModel.loadMore() }
                            }
                            .buttonStyle(.bordered)
                        }
                        .padding()
                    }
                }
            }
            .padding(.horizontal, 18)
            .frame(maxWidth: 640)
            .frame(maxWidth: .infinity)
        }
        .scrollDismissesKeyboard(.immediately)
    }

    private func characterGrid(_ characters: [Character]) -> some View {
        let columns = typeSize.isAccessibilitySize
            ? [GridItem(.flexible())]
            : [GridItem(.adaptive(minimum: 136), spacing: 12, alignment: .top)]

        return LazyVGrid(columns: columns, spacing: 14) {
            ForEach(characters) { character in
                NavigationLink {
                    profile(for: character)
                } label: {
                    VStack(alignment: .leading, spacing: 0) {
                        portrait(for: character)
                        VStack(alignment: .leading, spacing: 5) {
                            StatusBadge(status: character.status)
                            Text(character.name)
                                .font(.headline)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(character.species)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .padding(13)
                    }
                    .frame(maxHeight: .infinity, alignment: .top)
                    .background(DirectoryColors.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .accessibilityElement(children: .combine)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.bottom, 14)
    }

    @ViewBuilder
    private func portrait(for character: Character) -> some View {
        let portrait = CharacterPortrait(imageURL: URL(string: character.image), cornerRadius: 0)
            .aspectRatio(1, contentMode: .fit)
        if #available(iOS 18, *), !reduceMotion {
            portrait.matchedTransitionSource(id: character.id, in: portraits)
        } else {
            portrait
        }
    }

    @ViewBuilder
    private func profile(for character: Character) -> some View {
        let profile = CharacterProfile(character: character, saved: saved)
        if #available(iOS 18, *), !reduceMotion {
            profile.navigationTransition(.zoom(sourceID: character.id, in: portraits))
        } else {
            profile
        }
    }
}
