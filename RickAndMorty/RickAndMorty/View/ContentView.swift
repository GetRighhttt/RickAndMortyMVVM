import SwiftUI
import UIKit

struct ContentView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var portraits
    @StateObject private var viewModel: CharacterViewModel
    @State private var filters = CharacterFilters()
    @AppStorage("savedCharacters") private var savedData = Data()

    private var savedCharacters: Binding<[Character]> {
        Binding {
            (try? JSONDecoder().decode([Character].self, from: savedData)) ?? []
        } set: { characters in
            if let data = try? JSONEncoder().encode(characters) {
                savedData = data
            }
        }
    }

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
            .safeAreaInset(edge: .top, spacing: 0) { genderFilter }
            .background(DirectoryColors.background)
            .searchable(text: $filters.name, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search characters")
            .navigationTitle("Characters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    NavigationLink {
                        savedDirectory
                    } label: {
                        Label("Saved characters", systemImage: "bookmark")
                    }
                    Menu {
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
        .task(id: filters) { await viewModel.loadCharacters(matching: filters) }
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
        .padding(.horizontal, 18)
        .padding(.vertical, 6)
        .frame(maxWidth: 640, alignment: .leading)
        .frame(maxWidth: .infinity)
        .background(DirectoryColors.background)
    }

    private func directory(_ characters: [Character]) -> some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                characterRows(characters, zoom: true)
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

    private var savedDirectory: some View {
        let characters = savedCharacters.wrappedValue

        return Group {
            if characters.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "bookmark")
                        .font(.title2)
                        .foregroundStyle(DirectoryColors.accent)
                        .accessibilityHidden(true)
                    Text("No saved characters").font(.headline)
                    Text("Use the bookmark on a character’s profile to save it.")
                        .foregroundStyle(.secondary)
                }
                .multilineTextAlignment(.center)
                .padding(24)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        characterRows(characters, zoom: false)
                    }
                    .padding(.horizontal, 18)
                    .frame(maxWidth: 640)
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .background(DirectoryColors.background)
        .navigationTitle("Saved")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func characterRows(_ characters: [Character], zoom: Bool) -> some View {
        ForEach(characters) { character in
            NavigationLink {
                profile(for: character, zoom: zoom)
            } label: {
                row(for: character, zoom: zoom)
            }
            .buttonStyle(.plain)
            if character.id != characters.last?.id {
                Divider()
            }
        }
    }

    private func row(for character: Character, zoom: Bool) -> some View {
        HStack(spacing: 13) {
            portrait(for: character, zoom: zoom)

            ViewThatFits(in: .horizontal) {
                HStack {
                    identity(for: character)
                        .fixedSize(horizontal: true, vertical: false)
                    Spacer(minLength: 4)
                    StatusBadge(status: character.status)
                }
                VStack(alignment: .leading, spacing: 5) {
                    identity(for: character)
                    StatusBadge(status: character.status)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(DirectoryColors.accent)
                .accessibilityHidden(true)
        }
        .padding(.vertical, 10)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private func identity(for character: Character) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(character.name)
                .font(.headline)
            Text("\(character.species) · \(character.gender)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    @ViewBuilder
    private func portrait(for character: Character, zoom: Bool) -> some View {
        let portrait = CharacterPortrait(imageURL: URL(string: character.image), cornerRadius: 12)
            .frame(width: 64, height: 64)
        if #available(iOS 18, *), zoom, !reduceMotion {
            portrait.matchedTransitionSource(id: character.id, in: portraits)
        } else {
            portrait
        }
    }

    @ViewBuilder
    private func profile(for character: Character, zoom: Bool) -> some View {
        let profile = CharacterProfile(character: character, savedCharacters: savedCharacters)
        if #available(iOS 18, *), zoom, !reduceMotion {
            profile.navigationTransition(.zoom(sourceID: character.id, in: portraits))
        } else {
            profile
        }
    }
}

private struct CharacterProfile: View {
    let character: Character
    @Binding var savedCharacters: [Character]

    private var isSaved: Bool {
        savedCharacters.contains { $0.id == character.id }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                CharacterPortrait(imageURL: URL(string: character.image), cornerRadius: 20)
                    .frame(height: 250)

                VStack(alignment: .leading, spacing: 7) {
                    Text(character.name)
                        .font(.largeTitle.weight(.bold))
                        .accessibilityAddTraits(.isHeader)
                    Text("\(character.species) · \(character.gender)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    StatusBadge(status: character.status)
                }

                VStack(spacing: 0) {
                    fact("Origin", character.origin.name)
                    fact("Last known location", character.location.name)
                }
            }
            .padding(18)
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity, alignment: .top)
        }
        .background(DirectoryColors.background)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    if isSaved {
                        savedCharacters.removeAll { $0.id == character.id }
                    } else {
                        savedCharacters.append(character)
                    }
                } label: {
                    Label(
                        isSaved ? "Remove from saved" : "Save character",
                        systemImage: isSaved ? "bookmark.fill" : "bookmark"
                    )
                }
            }
        }
    }

    private func fact(_ label: String, _ value: String) -> some View {
        VStack(spacing: 0) {
            Divider()
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text(label)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: true, vertical: false)
                    Spacer(minLength: 0)
                    Text(value)
                        .fontWeight(.semibold)
                        .fixedSize(horizontal: true, vertical: false)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(label).foregroundStyle(.secondary)
                    Text(value).fontWeight(.semibold)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 12)
            .accessibilityElement(children: .combine)
        }
    }
}

private struct CharacterPortrait: View {
    let imageURL: URL?
    let cornerRadius: CGFloat

    var body: some View {
        GeometryReader { bounds in
            AsyncImage(url: imageURL) { phase in
                switch phase {
                case .success(let image):
                    image.resizable().scaledToFill()
                case .empty where imageURL != nil:
                    ProgressView()
                default:
                    Image(systemName: "person.crop.square")
                        .font(.title2)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: bounds.size.width, height: bounds.size.height)
            .background(DirectoryColors.softBlue)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        }
        .accessibilityHidden(true)
    }
}

private struct StatusBadge: View {
    let status: String

    var body: some View {
        Text(status.capitalized)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .foregroundStyle(DirectoryColors.accent)
            .background(DirectoryColors.softBlue, in: Capsule())
            .fixedSize(horizontal: true, vertical: false)
    }
}

enum DirectoryColors {
    static let background = adaptive(light: 0xF6F6F2, dark: 0x181A26)
    static let accent = adaptive(light: 0x314E98, dark: 0xB9CAFF)
    static let softBlue = adaptive(light: 0xE1E8FF, dark: 0x303D64)

    private static func adaptive(light: UInt32, dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let rgb = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(
                red: CGFloat((rgb >> 16) & 0xFF) / 255,
                green: CGFloat((rgb >> 8) & 0xFF) / 255,
                blue: CGFloat(rgb & 0xFF) / 255,
                alpha: 1
            )
        })
    }
}
