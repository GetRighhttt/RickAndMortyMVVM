import SwiftUI
import UIKit

/// Displays a character in saved, cast, and residents lists.
///
/// - Author: Stefan Bayne
/// - Since: 2026-12-04
struct CharacterRow<Portrait: View>: View {
    let character: Character
    let portrait: Portrait
    var showsChevron = true

    var body: some View {
        HStack(spacing: 13) {
            portrait

            VStack(alignment: .leading, spacing: 5) {
                identity
                StatusBadge(status: character.status)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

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

/// Loads a portrait and supplies loading and unavailable states within the same crop.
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
            .background(DirectoryColors.softAccent)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        }
        .accessibilityHidden(true)
    }
}

struct StatusBadge: View {
    let status: String

    var body: some View {
        HStack(spacing: 5) {
            Circle()
                .fill(indicator)
                .frame(width: 7, height: 7)
            Text(status.capitalized)
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
        }
    }

    private var indicator: Color {
        switch status.lowercased() {
        case "alive": DirectoryColors.accent
        case "dead": .red
        default: .gray
        }
    }
}

struct DirectoryMessage: View {
    let title: String
    let detail: String
    let symbol: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: symbol)
                .font(.title2)
                .foregroundStyle(DirectoryColors.accent)
                .accessibilityHidden(true)
            Text(title).font(.headline)
            Text(detail).foregroundStyle(.secondary)
        }
        .multilineTextAlignment(.center)
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

enum DirectoryColors {
    static let surface = adaptive(light: 0xFFFFFF, dark: 0x1B262B)
    static let background = adaptive(light: 0xF1F4F4, dark: 0x0D1417)
    static let accent = adaptive(light: 0x006B5D, dark: 0x68E5C2)
    static let onAccent = adaptive(light: 0xFFFFFF, dark: 0x072B24)
    static let softAccent = adaptive(light: 0xD5EFE9, dark: 0x203D39)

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
