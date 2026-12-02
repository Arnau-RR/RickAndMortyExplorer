//
//  CharacterDTO.swift
//  RickAndMortyExplorer
//
//  Created by Arnau Rivas on 02/12/2026.
//

struct CharacterDTO: Decodable {

    let id: Int
    let name: String
    let status: String
    let species: String
    let gender: String
    let origin: LocationAndOriginDTO
    let location: LocationAndOriginDTO
    let image: String

    struct LocationAndOriginDTO: Decodable {
        let name: String
    }
}
