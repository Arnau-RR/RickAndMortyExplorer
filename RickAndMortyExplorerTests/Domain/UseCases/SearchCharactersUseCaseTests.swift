//
//  SearchCharactersUseCaseTests.swift
//  RickAndMortyExplorer
//
//  Created by Arnau Rivas on 02/12/2026.
//

import XCTest
@testable import RickAndMortyExplorer

@MainActor
final class SearchCharactersUseCaseTests: XCTestCase {

    // MARK: - Mock

    final class MockCharacterRepository: CharacterRepository {

        var searchCallCount = 0
        var receivedName: String?

        var charactersToReturn: [RMCharacter] = []
        var errorToThrow: Error?

        func searchCharacters(name: String) async throws -> [RMCharacter] {
            searchCallCount += 1
            receivedName = name

            if let errorToThrow {
                throw errorToThrow
            }

            return charactersToReturn
        }

        func getCharacter(id: Int) async throws -> RMCharacter {
            fatalError("Not needed in these tests")
        }
    }

    // MARK: - Tests

    func testSearchCharactersReturnsCharacters() async throws {
        // Given
        let repository = MockCharacterRepository()

        repository.charactersToReturn = [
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
        ]

        let sut = SearchCharactersUseCase(repository: repository)

        // When
        let result = try await sut.execute(name: "Rick")

        // Then
        XCTAssertEqual(result.count, 1)
        XCTAssertEqual(result.first?.name, "Rick Sanchez")
        XCTAssertEqual(repository.searchCallCount, 1)
    }

    func testSearchCharactersTrimsWhitespace() async throws {
        // Given
        let repository = MockCharacterRepository()
        let sut = SearchCharactersUseCase(repository: repository)

        // When
        _ = try await sut.execute(name: "  Rick  ")

        // Then
        XCTAssertEqual(repository.receivedName, "Rick")
    }

    func testSearchCharactersWithEmptyNameReturnsEmptyArray() async throws {
        // Given
        let repository = MockCharacterRepository()
        let sut = SearchCharactersUseCase(repository: repository)

        // When
        let result = try await sut.execute(name: "   ")

        // Then
        XCTAssertTrue(result.isEmpty)
        XCTAssertEqual(repository.searchCallCount, 0)
    }

    func testSearchCharactersPropagatesRepositoryError() async {
        // Given
        enum TestError: Error {
            case expected
        }

        let repository = MockCharacterRepository()
        repository.errorToThrow = TestError.expected

        let sut = SearchCharactersUseCase(repository: repository)

        // When / Then
        do {
            _ = try await sut.execute(name: "Rick")
            XCTFail("Expected an error to be thrown")
        } catch {
            XCTAssertTrue(error is TestError)
        }
    }
}
