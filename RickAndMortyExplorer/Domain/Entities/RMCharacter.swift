//
//  RMCharacter.swift
//  RickAndMortyExplorer
//
//  Created by Arnau Rivas on 02/12/2026.
//

import Foundation

struct RMCharacter: Identifiable, Equatable, Sendable {

    let id: Int
    let name: String
    let status: String
    let species: String
    let gender: String
    let origin: String
    let location: String
    let imageURL: URL?
}

