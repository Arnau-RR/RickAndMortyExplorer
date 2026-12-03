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

        func completeSearch(for query: String, with characters: [RMCharacter]) {
            pendingSearches.removeValue(forKey: query)?
                .resume(returning: characters)
        }
    }

    // MARK: - Helpers

    private func makeViewModel(
        repository: CharacterRepository
    ) -> SearchViewModel {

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

    private func waitForPendingSearch(
        in repository: ControlledCharacterRepository,
        query: String
    ) async {
        for _ in 0..<100 {
            if repository.hasPendingSearch(for: query) {
                return
            }

            try? await Task.sleep(for: .milliseconds(10))
        }
    }

    // MARK: - Tests

    func testSearchReturnsCharacters() async {
        // Given
        let repository = MockCharacterRepository()
        repository.setCharacters([TestFixtures.character()])

        let viewModel = makeViewModel(repository: repository)
        viewModel.query = "Rick"

        // When
        viewModel.search()
        await waitForSearchToFinish(viewModel)

        // Then
        let characters = viewModel.characters

        XCTAssertEqual(characters.count, 1)
        XCTAssertEqual(characters.first?.name, "Rick Sanchez")
        XCTAssertTrue(viewModel.hasSearched)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNil(viewModel.errorMessage)
    }

    /// Verifica el guard propio del ViewModel: con query vacía no se debe
    /// llamar al repositorio ni activar el estado de carga.
    func testSearchWithEmptyQueryDoesNotCallUseCase() async {
        // Given
        let repository = MockCharacterRepository()
        let viewModel = makeViewModel(repository: repository)

        viewModel.query = "   "

        // When
        viewModel.search()

        // Then
        XCTAssertEqual(repository.searchCallCount(), 0)
        XCTAssertTrue(viewModel.characters.isEmpty)
        XCTAssertFalse(viewModel.isLoading)
    }

    /// Un único test para el mapeo error -> mensaje de usuario.
    func testSearchErrorsShowExpectedMessages() async {
        let cases: [(error: SearchError, message: String)] = [
            (.network, "No hay conexión. Comprueba tu conexión a Internet."),
            (.server, "El servidor no está disponible. Inténtalo más tarde."),
            (.unexpected, "Ha ocurrido un error inesperado.")
        ]

        for testCase in cases {
            // Given
            let repository = MockCharacterRepository()
            repository.setError(testCase.error)

            let viewModel = makeViewModel(repository: repository)
            viewModel.query = "Rick"

            // When
            viewModel.search()
            await waitForSearchToFinish(viewModel)

            // Then
            XCTAssertEqual(
                viewModel.errorMessage,
                testCase.message,
                "Mensaje incorrecto para \(testCase.error)"
            )
            XCTAssertFalse(viewModel.isLoading)
        }
    }

    func testCancelSearchStopsLoadingAndIgnoresLateResponse() async {
        // Given
        let repository = ControlledCharacterRepository()
        let viewModel = makeViewModel(repository: repository)

        viewModel.query = "Rick"
        viewModel.search()
        await waitForPendingSearch(in: repository, query: "Rick")

        XCTAssertTrue(viewModel.isLoading)

        // When
        viewModel.cancelSearch()

        // Then
        XCTAssertFalse(viewModel.isLoading)

        // La respuesta llega tarde: no debe aplicarse ni dejar la
        // continuación sin reanudar.
        repository.completeSearch(for: "Rick", with: [TestFixtures.character()])
        try? await Task.sleep(for: .milliseconds(50))

        XCTAssertTrue(viewModel.characters.isEmpty)
        XCTAssertFalse(viewModel.isLoading)
    }

    func testClearResultsResetsState() async {
        // Given
        let repository = MockCharacterRepository()
        repository.setCharacters([TestFixtures.character()])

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
        let viewModel = makeViewModel(repository: repository)

        let rick = TestFixtures.character(id: 1, name: "Rick Sanchez")
        let morty = TestFixtures.character(id: 2, name: "Morty Smith")

        // When: iniciamos Rick
        viewModel.query = "Rick"
        viewModel.search()
        await waitForPendingSearch(in: repository, query: "Rick")

        // Iniciamos Morty antes de que Rick responda
        viewModel.query = "Morty"
        viewModel.search()
        await waitForPendingSearch(in: repository, query: "Morty")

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
