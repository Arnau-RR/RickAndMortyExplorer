//
//  GetCharacterDetailUseCase.swift
//  RickAndMortyExplorer
//
//  Created by Arnau Rivas on 02/12/2026.
//

struct GetCharacterDetailUseCase {

    private let repository: CharacterRepository

    init(repository: CharacterRepository) {
        self.repository = repository
    }

    func execute(id: Int) async throws -> RMCharacter {
        try await repository.getCharacter(id: id)
    }
}
