//
//  SearchViewModelTests.swift
//  RickAndMortyExplorer
//
//  Created by Arnau Rivas on 02/12/2026.
//

import XCTest
@testable import RickAndMortyExplorer

@MainActor
final class SearchViewModelTests: XCTestCase {

    // MARK: - Mock Repository

    private final class MockCharacterRepository: CharacterRepository {
        private var characters: [RMCharacter] = []
        private var searchError: SearchError?
        private var calls = 0
        private var lastQuery: String?

        func setCharacters(_ characters: [RMCharacter]) {
            self.characters = characters
        }

        func setError(_ error: SearchError?) {
            searchError = error
        }

        func searchCharacters(name: String) async throws -> [RMCharacter] {
            calls += 1
            lastQuery = name

            if let searchError {
                throw searchError
            }

            return characters
        }

        func getCharacter(id: Int) async throws -> RMCharacter {
            throw SearchError.unexpected
        }

        func searchCallCount() -> Int {
            calls
        }

        func receivedQuery() -> String? {
            lastQuery
        }
    }
    
    
    private final class ControlledCharacterRepository: CharacterRepository {

        private var pendingSearches: [String: CheckedContinuation<[RMCharacter], Error>] = [:]

        func searchCharacters(name: String) async throws -> [RMCharacter] {
            try await withCheckedThrowingContinuation { continuation in
                pendingSearches[name] = continuation
            }
        }

        func getCharacter(id: Int) async throws -> RMCharacter {
            throw SearchError.unexpected
        }

        func hasPendingSearch(for query: String) -> Bool {
            pendingSearches[query] != nil
        }

        func completeSearch(for query: String,with characters: [RMCharacter]) {
            pendingSearches.removeValue(forKey: query)?
                .resume(returning: characters)
        }
    }


    // MARK: - Helpers

    private func makeCharacter() -> RMCharacter {
        RMCharacter(
            id: 1,
            name: "Rick Sanchez",
            status: "Alive",
            species: "Human",
            gender: "Male",
            origin: "Earth",
            location: "Earth",
            imageURL: nil
        )
    }

    private func makeViewModel(
        repository: MockCharacterRepository) -> SearchViewModel {

        let searchUseCase = SearchCharactersUseCase(
            repository: repository
        )

        let detailUseCase = GetCharacterDetailUseCase(
            repository: repository
        )

        return SearchViewModel(
            searchCharactersUseCase: searchUseCase,
            getCharacterDetailUseCase: detailUseCase
        )
    }

    private func waitForSearchToFinish(_ viewModel: SearchViewModel) async {
        
        for _ in 0..<200 {
            if !viewModel.isLoading {
                return
            }

            try? await Task.sleep(for: .milliseconds(10))
        }
    }

    // MARK: - Tests

    func testSearchReturnsCharacters() async {
        // Given
        let repository = MockCharacterRepository()
        repository.setCharacters([makeCharacter()])

        let viewModel = makeViewModel(repository: repository)
        viewModel.query = "Rick"

        // When
        viewModel.search()
        await waitForSearchToFinish(viewModel)

        // Then
        let characters = viewModel.characters
        let characterName = characters.first?.name

        XCTAssertEqual(characters.count, 1)
        XCTAssertEqual(characterName, "Rick Sanchez")
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNil(viewModel.errorMessage)
    }

    func testSearchWithEmptyQueryDoesNotCallUseCase() async {
        // Given
        let repository = MockCharacterRepository()
        let viewModel = makeViewModel(repository: repository)

        viewModel.query = "   "

        // When
        viewModel.search()

        // Then
        let callCount = repository.searchCallCount()

        XCTAssertEqual(callCount, 0)
        XCTAssertTrue(viewModel.characters.isEmpty)
        XCTAssertFalse(viewModel.isLoading)
    }

    func testSearchTrimsWhitespace() async {
        // Given
        let repository = MockCharacterRepository()
        repository.setCharacters([makeCharacter()])

        let viewModel = makeViewModel(repository: repository)
        viewModel.query = "  Rick  "

        // When
        viewModel.search()
        await waitForSearchToFinish(viewModel)

        // Then
        let receivedQuery = repository.receivedQuery()

        XCTAssertEqual(receivedQuery, "Rick")
    }

    func testSearchNetworkErrorShowsMessage() async {
        // Given
        let repository = MockCharacterRepository()
        repository.setError(.network)

        let viewModel = makeViewModel(repository: repository)
        viewModel.query = "Rick"

        // When
        viewModel.search()
        await waitForSearchToFinish(viewModel)

        // Then
        let message = viewModel.errorMessage

        XCTAssertEqual(
            message,
            "No hay conexión. Comprueba tu conexión a Internet."
        )

        XCTAssertFalse(viewModel.isLoading)
    }

    func testCancelSearchStopsLoading() async {
        // Given
        let repository = MockCharacterRepository()
        let viewModel = makeViewModel(repository: repository)

        viewModel.query = "Rick"

        // When
        viewModel.search()
        viewModel.cancelSearch()

        // Then
        XCTAssertFalse(viewModel.isLoading)
    }
    
    
    func testSearchServerErrorShowsMessage() async {
        // Given
        let repository = MockCharacterRepository()
        repository.setError(.server)

        let viewModel = makeViewModel(repository: repository)
        viewModel.query = "Rick"

        // When
        viewModel.search()
        await waitForSearchToFinish(viewModel)

        // Then
        XCTAssertEqual(
            viewModel.errorMessage,
            "El servidor no está disponible. Inténtalo más tarde."
        )
    }

    func testSearchUnexpectedErrorShowsMessage() async {
        // Given
        let repository = MockCharacterRepository()
        repository.setError(.unexpected)

        let viewModel = makeViewModel(repository: repository)
        viewModel.query = "Rick"

        // When
        viewModel.search()
        await waitForSearchToFinish(viewModel)

        // Then
        XCTAssertEqual(
            viewModel.errorMessage,
            "Ha ocurrido un error inesperado."
        )
    }

    func testClearResultsResetsState() async {
        // Given
        let repository = MockCharacterRepository()
        repository.setCharacters([makeCharacter()])

        let viewModel = makeViewModel(repository: repository)
        viewModel.query = "Rick"

        viewModel.search()
        await waitForSearchToFinish(viewModel)

        // When
        viewModel.clearResults()

        // Then
        XCTAssertTrue(viewModel.characters.isEmpty)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertFalse(viewModel.hasSearched)
        XCTAssertFalse(viewModel.isLoading)
    }

    func testPreviousSearchDoesNotOverwriteNewResults() async {
        // Given
        let repository = ControlledCharacterRepository()

        let viewModel = SearchViewModel(
            searchCharactersUseCase: SearchCharactersUseCase(
                repository: repository
            ),
            getCharacterDetailUseCase: GetCharacterDetailUseCase(
                repository: repository
            )
        )

        let rick = RMCharacter(
            id: 1,
            name: "Rick Sanchez",
            status: "Alive",
            species: "Human",
            gender: "Male",
            origin: "Earth",
            location: "Earth",
            imageURL: nil
        )

        let morty = RMCharacter(
            id: 2,
            name: "Morty Smith",
            status: "Alive",
            species: "Human",
            gender: "Male",
            origin: "Earth",
            location: "Earth",
            imageURL: nil
        )

        // When: iniciamos Rick
        viewModel.query = "Rick"
        viewModel.search()

        for _ in 0..<100 {
            if repository.hasPendingSearch(for: "Rick") {
                break
            }
            try? await Task.sleep(for: .milliseconds(10))
        }

        // Iniciamos Morty antes de que Rick responda
        viewModel.query = "Morty"
        viewModel.search()

        for _ in 0..<100 {
            if repository.hasPendingSearch(for: "Morty") {
                break
            }
            try? await Task.sleep(for: .milliseconds(10))
        }

        // Morty responde primero
        repository.completeSearch(for: "Morty", with: [morty])

        await waitForSearchToFinish(viewModel)

        // Rick responde después, aunque su tarea fue cancelada
        repository.completeSearch(for: "Rick", with: [rick])

        // Damos tiempo a que la tarea antigua procese su respuesta
        try? await Task.sleep(for: .milliseconds(50))

        // Then
        XCTAssertEqual(viewModel.characters.map(\.name), ["Morty Smith"])
    }

}
