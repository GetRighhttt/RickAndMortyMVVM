import SwiftUI

struct CharacterProfile: View {
    let character: Character
    @ObservedObject var saved: SavedCharactersViewModel

    private var isSaved: Bool { saved.contains(character) }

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
