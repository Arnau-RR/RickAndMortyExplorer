//
//  SearchCharactersUseCase.swift
//  RickAndMortyExplorer
//
//  Created by Arnau Rivas on 02/12/2026.
//

import Foundation

struct SearchCharactersUseCase {

    private let repository: CharacterRepository

    init(repository: CharacterRepository) {
        self.repository = repository
    }

    func execute(name: String) async throws -> [RMCharacter] {

        let normalizedName = name.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !normalizedName.isEmpty else {
            return []
        }

        return try await repository.searchCharacters(name: normalizedName)
    }
}
