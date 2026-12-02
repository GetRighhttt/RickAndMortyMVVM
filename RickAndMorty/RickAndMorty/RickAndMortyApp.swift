import SwiftUI

@main
struct RickAndMortyApp: App {
    var body: some Scene {
        WindowGroup {
            AppEntryView()
        }
    }
}

private struct AppEntryView: View {
    @AppStorage("profileName") private var profileName = ""
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var showsSplash = true

    var body: some View {
        Group {
            if showsSplash {
                VStack(spacing: 16) {
                    PortalArtwork()
                    Text("Rick & Morty")
                        .font(.largeTitle.bold())
                }
                .padding(24)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityElement(children: .combine)
                .task {
                    do {
                        try await Task.sleep(for: .milliseconds(700))
                        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.22)) {
                            showsSplash = false
                        }
                    } catch is CancellationError {
                        return
                    } catch {
                        showsSplash = false
                    }
                }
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
                PortalArtwork()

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
                        .background(DirectoryColors.softBlue, in: RoundedRectangle(cornerRadius: 14))
                        .onSubmit(enter)
                }

                Button(action: enter) {
                    Label("Enter the portal", systemImage: "arrow.right")
                        .frame(maxWidth: .infinity, minHeight: 36)
                }
                .buttonStyle(.borderedProminent)
                .disabled(trimmedName.isEmpty)
            }
            .padding(24)
            .padding(.top, 32)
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

private struct PortalArtwork: View {
    var body: some View {
        Image("PortalArtwork")
            .resizable()
            .scaledToFit()
            .frame(maxWidth: 360)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .accessibilityHidden(true)
    }
}
