import SwiftUI

struct ContentView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var portraits
    @StateObject private var viewModel: CharacterViewModel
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
        NavigationStack {
            Group {
                switch viewModel.state {
                case .idle, .loading:
                    ProgressView("Loading characters")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                case .loaded(let characters) where characters.isEmpty:
                    VStack(spacing: 8) {
                        Image(systemName: "magnifyingglass")
                        Text("No matching characters").font(.headline)
                        Text("Try another name or change the gender filter.")
                            .foregroundStyle(.secondary)
                    }
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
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
            .safeAreaInset(edge: .top, spacing: 0) { directoryControls }
            .background(DirectoryColors.background)
            .searchable(text: $filters.name, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search characters")
            .navigationTitle("Characters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    NavigationLink {
                        SavedCharactersView(viewModel: saved)
                    } label: {
                        Label("Saved characters", systemImage: "bookmark")
                    }
                    Menu {
                        Section {
                            if let website = URL(string: "https://www.adultswim.com/videos/rick-and-morty") {
                                Link(destination: website) { Label("Adult Swim", systemImage: "safari") }
                            }
                            if let videos = URL(string: "https://www.youtube.com/results?search_query=rick+and+morty") {
                                Link(destination: videos) { Label("YouTube", systemImage: "play.rectangle") }
                            }
                            if let project = URL(string: "https://github.com/GetRighhttt/RickAndMortyMVVM") {
                                ShareLink(item: project) { Label("Share app", systemImage: "square.and.arrow.up") }
                            }
                        }
                        Section(profileName) {
                            Button("Sign out", systemImage: "rectangle.portrait.and.arrow.right", action: signOut)
                        }
                    } label: {
                        Label("Profile", systemImage: "person.crop.circle")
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

    private var directoryControls: some View {
        HStack {
            genderFilter
            Spacer()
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
        .padding(.vertical, 6)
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
                .padding(.horizontal, 13)
                .frame(minHeight: 44)
                .background(DirectoryColors.softBlue, in: Capsule())
        }
        .accessibilityLabel("Gender filter")
        .accessibilityValue(filters.gender.label)
    }

    private func directory(_ characters: [Character]) -> some View {
        ScrollView {
            LazyVStack(spacing: 0) {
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
                characterRows(characters)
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
    }

    private func characterRows(_ characters: [Character]) -> some View {
        ForEach(characters) { character in
            NavigationLink {
                profile(for: character)
            } label: {
                CharacterRow(character: character, portrait: portrait(for: character))
            }
            .buttonStyle(.plain)
            if character.id != characters.last?.id {
                Divider()
            }
        }
    }

    @ViewBuilder
    private func portrait(for character: Character) -> some View {
        let portrait = character.thumbnail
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
