import SwiftUI

struct SavedCharactersView: View {
    @ObservedObject var viewModel: SavedCharactersViewModel
    @State private var confirmsRemoveAll = false

    var body: some View {
        Group {
            if viewModel.characters.isEmpty {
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
