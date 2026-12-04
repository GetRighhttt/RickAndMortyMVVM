import SwiftUI

/// Shows bookmarked characters with swipe removal, undo, and a confirmed clear action.
///
/// - Author: Stefan Bayne
/// - Since: 2026-12-04
struct SavedCharactersView: View {
    @ObservedObject var viewModel: SavedCharactersViewModel
    @State private var confirmsRemoveAll = false

    var body: some View {
        Group {
            if viewModel.characters.isEmpty {
                DirectoryMessage(
                    title: "No saved characters",
                    detail: "Use the bookmark on a character’s profile to save it.",
                    symbol: "bookmark"
                )
            } else {
                List(viewModel.characters) { character in
                    NavigationLink {
                        CharacterProfile(character: character, saved: viewModel)
                    } label: {
                        CharacterRow(character: character, portrait: character.thumbnail, showsChevron: false)
                    }
                    .listRowBackground(DirectoryColors.background)
                    .swipeActions {
                        Button("Remove", systemImage: "trash", role: .destructive) {
                            viewModel.remove(character)
                        }
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
        }
        .safeAreaInset(edge: .bottom) {
            if let name = viewModel.removedCharacterName {
                HStack {
                    Text("Removed \(name)")
                    Spacer()
                    Button("Undo", action: viewModel.undoRemoval)
                        .buttonStyle(.bordered)
                }
                .font(.subheadline)
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
                .background(.regularMaterial)
            }
        }
        .background(DirectoryColors.background)
        .navigationTitle("Saved")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if !viewModel.characters.isEmpty {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button("Remove all", systemImage: "trash", role: .destructive) {
                            confirmsRemoveAll = true
                        }
                    } label: {
                        Label("Saved options", systemImage: "ellipsis.circle")
                    }
                }
            }
        }
        .alert("Remove all saved characters?", isPresented: $confirmsRemoveAll) {
            Button("Cancel", role: .cancel) {}
            Button("Remove all", role: .destructive, action: viewModel.removeAll)
        }
    }
}
