//
//  RickAndMortyExplorerApp.swift
//  RickAndMortyExplorer
//
//  Created by Arnau Rivas on 02/12/2026.
//

import SwiftUI

@main
struct RickAndMortyExplorerApp: App {

    private let container = AppContainer()

    var body: some Scene {
        WindowGroup {
            SearchView(
                viewModel: SearchViewModel(
                    searchCharactersUseCase: container.searchCharactersUseCase,
                    getCharacterDetailUseCase: container.getCharacterDetailUseCase
                )
            )
        }
    }
}

