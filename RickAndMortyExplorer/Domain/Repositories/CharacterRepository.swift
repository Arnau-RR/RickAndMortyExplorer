//
//  CharacterRepository.swift
//  RickAndMortyExplorer
//
//  Created by Arnau Rivas on 02/12/2026.
//


protocol CharacterRepository {

    func searchCharacters(name: String) async throws -> [RMCharacter]

    func getCharacter(id: Int) async throws -> RMCharacter
}
