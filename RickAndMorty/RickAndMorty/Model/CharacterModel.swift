//
//  CharacterModel.swift
//  RickAndMorty
//
//  Created by Stefan Bayne on 11/28/22.
//

import Foundation

/// Keeps the name and gender filters together for reload and refresh.
///
/// - Author: Stefan Bayne
/// - Since: 2022-11-28
struct CharacterFilters: Hashable {
    var name = ""
    var gender = Gender.all

    enum Gender: String, CaseIterable, Identifiable {
        case all, female, male, genderless, unknown

        var id: Self { self }
        var label: String { self == .all ? "All genders" : rawValue.capitalized }
    }
}

/// Decodes directory results and the URL for the next page.
struct CharacterResult: Codable {
    struct PageInfo: Codable {
        let next: URL?
    }

    let info: PageInfo
    let results: [Character]
}

/// Stores a character record for both the directory and local bookmarks. Episode URLs are optional for older bookmarks.
struct Character: Codable, Identifiable {
    let id: Int
    let name: String
    let status: String
    let species: String
    let type: String
    let gender: String
    let origin: Origin
    let location: Location
    let image: String
    let url: String
    let created: String
    var episode: [URL]? = nil
}

struct Origin: Codable {
    let name: String
    let url: String
}

struct Location: Codable {
    let name: String
    let url: String
}
