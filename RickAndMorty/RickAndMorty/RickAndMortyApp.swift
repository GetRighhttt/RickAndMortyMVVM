import SwiftUI

/// Starts the app through the launch and local profile flow.
///
/// - Author: Stefan Bayne
/// - Since: 2022-11-28
@main
struct RickAndMortyApp: App {
    var body: some Scene {
        WindowGroup {
            AppEntryView()
        }
    }
}

/// Shows the launch artwork and uses the saved profile name to choose between welcome and the directory.
private struct AppEntryView: View {
    @AppStorage("profileName") private var profileName = ""
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var showsSplash = true
    @State private var artworkEntered = false

    var body: some View {
        Group {
            if showsSplash {
                VStack(spacing: 20) {
                    AlienMortyPortrait()
                        .frame(maxWidth: 192)
                    Text("Rick & Morty")
                        .font(.largeTitle.weight(.bold))
                        .multilineTextAlignment(.center)
                        .accessibilityAddTraits(.isHeader)
                }
                .scaleEffect(reduceMotion || artworkEntered ? 1 : 0.94)
                .opacity(reduceMotion || artworkEntered ? 1 : 0.6)
                .padding(24)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if profileName.isEmpty {
                WelcomeView { profileName = $0 }
            } else {
                ContentView(
                    vm: CharacterViewModel(service: CharacterService()),
                    profileName: profileName,
                    signOut: { profileName = "" }
                )
            }
        }
        .background(DirectoryColors.background.ignoresSafeArea())
        .tint(DirectoryColors.accent)
        .task {
            guard showsSplash else { return }
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.32)) {
                artworkEntered = true
            }
            do {
                try await Task.sleep(for: .milliseconds(560))
                withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) {
                    showsSplash = false
                }
            } catch {
                return
            }
        }
    }
}

private struct WelcomeView: View {
    let continueWithName: (String) -> Void

    @State private var name = ""

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                AlienMortyPortrait()
                    .frame(maxWidth: 132)
                    .frame(maxWidth: .infinity)

                VStack(alignment: .leading, spacing: 6) {
                    Text("Rick & Morty")
                        .font(.largeTitle.bold())
                        .accessibilityAddTraits(.isHeader)
                    Text("Enter a name to start exploring characters.")
                        .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Name")
                        .font(.subheadline.weight(.semibold))
                        .accessibilityHidden(true)
                    TextField("Your name", text: $name)
                        .accessibilityLabel("Name")
                        .textContentType(.nickname)
                        .textInputAutocapitalization(.words)
                        .submitLabel(.go)
                        .padding(14)
                        .background(DirectoryColors.softAccent, in: RoundedRectangle(cornerRadius: 14))
                        .onSubmit(enter)
                }

                Button(action: enter) {
                    Label("Enter the portal", systemImage: "arrow.right")
                        .frame(maxWidth: .infinity, minHeight: 36)
                        .foregroundStyle(trimmedName.isEmpty ? Color.secondary : DirectoryColors.onAccent)
                }
                .buttonStyle(.borderedProminent)
                .disabled(trimmedName.isEmpty)
            }
            .padding(24)
            .padding(.top, 22)
            .frame(maxWidth: 460)
            .frame(maxWidth: .infinity)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    private func enter() {
        guard !trimmedName.isEmpty else { return }
        continueWithName(trimmedName)
    }
}

private struct AlienMortyPortrait: View {
    var body: some View {
        Image("AlienMortyPortrait")
            .resizable()
            .scaledToFit()
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .accessibilityHidden(true)
    }
}
