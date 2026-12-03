//
//  DetailViewModel.swift
//  RickAndMortyExplorer
//
//  Created by Arnau Rivas on 02/12/2026.
//


import Foundation
import Combine

@MainActor
final class DetailViewModel: ObservableObject {

    @Published private(set) var character: RMCharacter?
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?

    private let getCharacterDetailUseCase: GetCharacterDetailUseCase
    private let characterID: Int

    private var loadTask: Task<Void, Never>?

    init(
        characterID: Int,
        getCharacterDetailUseCase: GetCharacterDetailUseCase
    ) {
        self.characterID = characterID
        self.getCharacterDetailUseCase = getCharacterDetailUseCase
    }

    func loadCharacter() {
        // Avoid duplicate requests
        guard character == nil, loadTask == nil else {
            return
        }

        isLoading = true
        errorMessage = nil

        loadTask = Task {
            defer {
                isLoading = false
                loadTask = nil
            }

            do {
                character = try await getCharacterDetailUseCase.execute(
                    id: characterID
                )
            } catch is CancellationError {
                return
            } catch {
                errorMessage = String(localized: "error.character_loading")
            }
        }
    }
}

