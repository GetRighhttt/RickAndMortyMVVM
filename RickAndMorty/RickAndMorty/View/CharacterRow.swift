import SwiftUI
import UIKit

struct CharacterRow<Portrait: View>: View {
    let character: Character
    let portrait: Portrait
    var showsChevron = true

    var body: some View {
        HStack(spacing: 13) {
            portrait

            ViewThatFits(in: .horizontal) {
                HStack {
                    identity
                        .fixedSize(horizontal: true, vertical: false)
                    Spacer(minLength: 4)
                    StatusBadge(status: character.status)
                }
                VStack(alignment: .leading, spacing: 5) {
                    identity
                    StatusBadge(status: character.status)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            if showsChevron {
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(DirectoryColors.accent)
                    .accessibilityHidden(true)
            }
        }
        .padding(.vertical, 10)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var identity: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(character.name)
                .font(.headline)
            Text("\(character.species) · \(character.gender)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
}

struct CharacterPortrait: View {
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

struct StatusBadge: View {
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

extension Character {
    var thumbnail: some View {
        CharacterPortrait(imageURL: URL(string: image), cornerRadius: 12)
            .frame(width: 64, height: 64)
    }
}
