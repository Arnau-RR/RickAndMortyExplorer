//
//  GetCharacterDetailUseCaseTests.swift
//  RickAndMortyExplorer
//
//  Created by Arnau Rivas on 02/12/2026.
//

import XCTest
@testable import RickAndMortyExplorer

@MainActor
final class GetCharacterDetailUseCaseTests: XCTestCase {

    // MARK: - Mock

    private final class MockCharacterRepository: CharacterRepository {

        var receivedID: Int?
        var characterToReturn: RMCharacter = TestFixtures.character()
        var errorToThrow: Error?

        func searchCharacters(name: String) async throws -> [RMCharacter] {
            fatalError("Not needed in these tests")
        }

        func getCharacter(id: Int) async throws -> RMCharacter {
            receivedID = id

            if let errorToThrow {
                throw errorToThrow
            }

            return characterToReturn
        }
    }

    // MARK: - Tests

    func testExecuteReturnsCharacterFromRepository() async throws {
        // Given
        let repository = MockCharacterRepository()
        repository.characterToReturn = TestFixtures.character(id: 7, name: "Summer Smith")

        let sut = GetCharacterDetailUseCase(repository: repository)

        // When
        let result = try await sut.execute(id: 7)

        // Then
        XCTAssertEqual(result.name, "Summer Smith")
        XCTAssertEqual(repository.receivedID, 7)
    }

    func testExecutePropagatesRepositoryError() async {
        // Given
        let repository = MockCharacterRepository()
        repository.errorToThrow = SearchError.network

        let sut = GetCharacterDetailUseCase(repository: repository)

        // When / Then
        do {
            _ = try await sut.execute(id: 1)
            XCTFail("Expected an error to be thrown")
        } catch let error as SearchError {
            if case .network = error {
                // Correct error
            } else {
                XCTFail("Expected SearchError.network")
            }
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }
}
