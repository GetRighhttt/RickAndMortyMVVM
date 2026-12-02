//
//  CharacterModel.swift
//  RickAndMorty
//
//  Created by Stefan Bayne on 11/28/22.
//

import Foundation

struct CharacterResult: Codable {
    struct PageInfo: Codable {
        let next: URL?
    }

    let info: PageInfo
    let results: [Character]
}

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
}

struct Origin: Codable {
    let name: String
    let url: String
}

struct Location: Codable {
    let name: String
    let url: String
}
