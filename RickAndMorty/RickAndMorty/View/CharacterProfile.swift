import SwiftUI

/// Shows a character's identity, bookmark action, locations, and episode appearances.
///
/// - Author: Stefan Bayne
/// - Since: 2026-12-04
struct CharacterProfile: View {
    let character: Character
    @ObservedObject var saved: SavedCharactersViewModel
    @State private var selectedLocation: LocationReference?
    @State private var residentsLocation: ShowLocation?
    @State private var showsResidents = false

    @Environment(\.dynamicTypeSize) private var typeSize
    private let catalog = ShowCatalogService()

    private var isSaved: Bool { saved.contains(character) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                identity

                group("Locations") {
                    location("Origin", name: character.origin.name, endpoint: character.origin.url)
                    Divider().padding(.leading, 52)
                    location("Last known location", name: character.location.name, endpoint: character.location.url)
                }

                group("Appearances") { appearances }
            }
            .padding(18)
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity, alignment: .top)
        }
        .background(DirectoryColors.background)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $selectedLocation, onDismiss: {
            if residentsLocation != nil { showsResidents = true }
        }) { reference in
            LocationSheet(reference: reference) { residentsLocation = $0 }
        }
        .navigationDestination(isPresented: $showsResidents) {
            if let residentsLocation {
                LocationResidentsView(location: residentsLocation, saved: saved)
            }
        }
        .onChange(of: showsResidents) { isPresented in
            if !isPresented { residentsLocation = nil }
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    saved.toggle(character)
                } label: {
                    Label(
                        isSaved ? "Remove from saved" : "Save character",
                        systemImage: isSaved ? "bookmark.fill" : "bookmark"
                    )
                }
            }
        }
    }

    private var identity: some View {
        let layout = typeSize >= .xxxLarge
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 16))
            : AnyLayout(HStackLayout(spacing: 18))

        return layout {
            CharacterPortrait(imageURL: URL(string: character.image), cornerRadius: 24)
                .frame(width: 132, height: 132)
            VStack(alignment: .leading, spacing: 7) {
                StatusBadge(status: character.status)
                Text(character.name)
                    .font(.title.bold())
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text("\(character.species) · \(character.gender)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.bottom, 8)
    }

    private func group<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(.title3.bold()).accessibilityAddTraits(.isHeader)
            VStack(alignment: .leading, spacing: 0, content: content)
                .padding(.horizontal, 16)
                .padding(.vertical, 6)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(DirectoryColors.surface, in: RoundedRectangle(cornerRadius: 20))
        }
    }

    private var appearances: some View {
        CatalogContent(description: "appearances") {
            let ids = try await catalog.episodeIDs(for: character)
            let first = try await catalog.episodes(ids: Array(ids.prefix(1))).first
            return (ids, first)
        } content: { ids, first in
            if let first {
                VStack(alignment: .leading, spacing: 8) {
                    NavigationLink {
                        EpisodeView(episode: first, saved: saved)
                    } label: {
                        detailRow("First appearance · \(first.episode)", first.name, symbol: "tv")
                    }
                    .buttonStyle(.plain)
                    if ids.count > 1 {
                        Divider()
                        NavigationLink {
                            AppearancesView(episodeIDs: ids, saved: saved)
                        } label: {
                            Text("View all \(ids.count) appearances")
                                .font(.subheadline.weight(.semibold))
                                .accessibilityLabel("View all appearances")
                                .frame(minHeight: 44, alignment: .leading)
                        }
                    }
                }
            } else {
                Text("No appearances listed").foregroundStyle(.secondary)
            }
        }
    }

    private func location(_ label: String, name: String, endpoint: String) -> some View {
        let symbol = label == "Origin" ? "globe.americas" : "mappin.and.ellipse"
        return Group {
            if let reference = LocationReference(name: name, endpoint: endpoint) {
                Button {
                    selectedLocation = reference
                } label: {
                    detailRow(label, name, symbol: symbol)
                }
                .buttonStyle(.plain)
            } else {
                detailRow(label, name.capitalizedIfUnknown, symbol: symbol, actionable: false)
            }
        }
    }

    private func detailRow(_ label: String, _ value: String, symbol: String, actionable: Bool = true) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(DirectoryColors.accent)
                .frame(width: 40, height: 40)
                .background(DirectoryColors.softAccent, in: Circle())
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                Text(label).font(.caption).foregroundStyle(.secondary)
                Text(value).font(.headline)
            }
            Spacer(minLength: 0)
            if actionable {
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(DirectoryColors.accent)
                    .accessibilityHidden(true)
            }
        }
        .padding(.vertical, 14)
        .frame(minHeight: 44)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
