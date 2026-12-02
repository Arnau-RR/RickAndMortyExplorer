//
//  CharacterMapper.swift
//  RickAndMortyExplorer
//
//  Created by Arnau Rivas on 02/12/2026.
//

import Foundation

struct CharacterMapper {

    static func map(from dto: CharacterDTO) -> RMCharacter {

        RMCharacter(
            id: dto.id,
            name: dto.name,
            status: dto.status,
            species: dto.species,
            gender: dto.gender,
            origin: dto.origin.name,
            location: dto.location.name,
            imageURL: URL(string: dto.image)
        )
    }
}
