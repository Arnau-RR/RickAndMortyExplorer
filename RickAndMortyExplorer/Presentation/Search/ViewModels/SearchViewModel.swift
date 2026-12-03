//
//  SearchViewModel.swift
//  RickAndMortyExplorer
//
//  Created by Arnau Rivas on 02/12/2026.
//

import Foundation
import Combine

@MainActor
final class SearchViewModel: ObservableObject {
    
    @Published var query = ""
    @Published private(set) var characters: [RMCharacter] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var hasSearched = false
    
    private let searchCharactersUseCase: SearchCharactersUseCase
    private let getCharacterDetailUseCase: GetCharacterDetailUseCase

    private var searchTask: Task<Void, Never>?
    private var currentSearchID = UUID()
    
    init(searchCharactersUseCase: SearchCharactersUseCase, getCharacterDetailUseCase: GetCharacterDetailUseCase) {
        self.searchCharactersUseCase = searchCharactersUseCase
        self.getCharacterDetailUseCase = getCharacterDetailUseCase
    }
    
    // MARK: - Search
    
    func search() {
        // Cancel Old Search
        searchTask?.cancel()
        
        // Create UUID For The Search
        let searchID = UUID()
        currentSearchID = searchID
        
        let searchQuery = query.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
        
        guard !searchQuery.isEmpty else {
            characters = []
            errorMessage = nil
            hasSearched = false
            isLoading = false
            return
        }
        
        isLoading = true
        errorMessage = nil
        hasSearched = true
        
        searchTask = Task {
            defer {
                if currentSearchID == searchID {
                    isLoading = false
                }
            }
            
            do {
                let results = try await searchCharactersUseCase.execute(
                    name: searchQuery
                )
                
                try Task.checkCancellation()
                
                // Not Publish Old Results
                guard currentSearchID == searchID else { return }
                
                characters = results
                
            } catch is CancellationError {
                return

            } catch SearchError.network {
                guard currentSearchID == searchID else { return }
                errorMessage = "No hay conexión. Comprueba tu conexión a Internet."

            } catch SearchError.server {
                guard currentSearchID == searchID else { return }
                errorMessage = "El servidor no está disponible. Inténtalo más tarde."

            } catch SearchError.unexpected {
                guard currentSearchID == searchID else { return }
                errorMessage = "Ha ocurrido un error inesperado."

            } catch {
                guard currentSearchID == searchID else { return }
                errorMessage = "No se han podido cargar los personajes."
            }

        }
    }
    
    func clearResults() {
        characters = []
        errorMessage = nil
        isLoading = false
        hasSearched = false
    }
    
    func cancelSearch() {
        currentSearchID = UUID()
        searchTask?.cancel()
        searchTask = nil
        isLoading = false
    }
    
    func makeDetailViewModel(for character: RMCharacter) -> DetailViewModel {
        DetailViewModel(
            characterID: character.id,
            getCharacterDetailUseCase: getCharacterDetailUseCase
        )
    }
}
