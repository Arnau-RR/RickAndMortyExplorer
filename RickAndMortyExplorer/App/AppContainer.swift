//
//  AppContainer.swift
//  RickAndMortyExplorer
//
//  Created by Arnau Rivas on 02/12/2026.
//

import Foundation

struct AppContainer {

    let searchCharactersUseCase: SearchCharactersUseCase
    let getCharacterDetailUseCase: GetCharacterDetailUseCase

    init() {
        let apiClient = APIClient()
        let cache = CharacterCache()

        let repository = CharacterRepositoryImpl(
            apiClient: apiClient,
            cache: cache
        )

        self.searchCharactersUseCase = SearchCharactersUseCase(
            repository: repository
        )

        self.getCharacterDetailUseCase = GetCharacterDetailUseCase(
            repository: repository
        )
    }
}
