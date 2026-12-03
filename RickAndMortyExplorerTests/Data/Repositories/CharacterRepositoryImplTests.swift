//
//  CharacterRepositoryImplTests.swift
//  RickAndMortyExplorer
//
//  Created by Arnau Rivas on 03/12/2026.
//

import XCTest
import Foundation
@testable import RickAndMortyExplorer

@MainActor
final class CharacterRepositoryImplTests: XCTestCase {

    // MARK: - Helpers

    private func makeRepository(
        cache: CharacterCache = CharacterCache()
    ) -> CharacterRepositoryImpl {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [MockURLProtocol.self]

        let session = URLSession(configuration: configuration)
        let apiClient = APIClient(session: session)

        return CharacterRepositoryImpl(
            apiClient: apiClient,
            cache: cache
        )
    }

    private func makeHTTPResponse(
        request: URLRequest,
        statusCode: Int
    ) -> HTTPURLResponse {
        HTTPURLResponse(
            url: request.url!,
            statusCode: statusCode,
            httpVersion: nil,
            headerFields: nil
        )!
    }

    private let validJSON = """
    {
        "results": [
            {
                "id": 1,
                "name": "Rick Sanchez",
                "status": "Alive",
                "species": "Human",
                "gender": "Male",
                "origin": {
                    "name": "Earth"
                },
                "location": {
                    "name": "Earth"
                },
                "image": "https://example.com/rick.png"
            }
        ]
    }
    """

    /// Respuesta de `/character/{id}`: un único objeto, sin "results".
    private let validDetailJSON = """
    {
        "id": 1,
        "name": "Rick Sanchez",
        "status": "Alive",
        "species": "Human",
        "gender": "Male",
        "origin": {
            "name": "Earth"
        },
        "location": {
            "name": "Earth"
        },
        "image": "https://example.com/rick.png"
    }
    """

    override func tearDown() {
        MockURLProtocol.reset()
        super.tearDown()
    }

    // MARK: - Search Tests

    func testSearchCharactersReturnsMappedCharacters() async throws {
        // Given
        MockURLProtocol.setHandler { request in
            let response = self.makeHTTPResponse(
                request: request,
                statusCode: 200
            )

            return (response, Data(self.validJSON.utf8))
        }

        let repository = makeRepository()

        // When
        let characters = try await repository.searchCharacters(name: "Rick")

        // Then
        XCTAssertEqual(characters.count, 1)
        XCTAssertEqual(characters.first?.name, "Rick Sanchez")
        XCTAssertEqual(characters.first?.species, "Human")
        XCTAssertEqual(characters.first?.origin, "Earth")
    }

    func testSearchCharactersReturnsEmptyArrayOn404() async throws {
        // Given
        MockURLProtocol.setHandler { request in
            let response = self.makeHTTPResponse(
                request: request,
                statusCode: 404
            )

            return (response, Data())
        }

        let repository = makeRepository()

        // When
        let characters = try await repository.searchCharacters(
            name: "UnknownCharacter"
        )

        // Then
        XCTAssertTrue(characters.isEmpty)
    }

    func testSearchCharactersThrowsNetworkError() async {
        // Given
        MockURLProtocol.setHandler { _ in
            throw URLError(.notConnectedToInternet)
        }

        let repository = makeRepository()

        // When / Then
        do {
            _ = try await repository.searchCharacters(name: "Rick")
            XCTFail("Expected a network error")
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

    func testSearchCharactersThrowsServerErrorOn500() async {
        // Given
        MockURLProtocol.setHandler { request in
            let response = self.makeHTTPResponse(
                request: request,
                statusCode: 500
            )

            return (response, Data())
        }

        let repository = makeRepository()

        // When / Then
        do {
            _ = try await repository.searchCharacters(name: "Rick")
            XCTFail("Expected a server error")
        } catch let error as SearchError {
            if case .server = error {
                // Correct error
            } else {
                XCTFail("Expected SearchError.server")
            }
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func testSearchCharactersThrowsUnexpectedErrorOnMalformedJSON() async {
        // Given
        MockURLProtocol.setHandler { request in
            let response = self.makeHTTPResponse(
                request: request,
                statusCode: 200
            )

            return (response, Data("{ not valid json".utf8))
        }

        let repository = makeRepository()

        // When / Then
        do {
            _ = try await repository.searchCharacters(name: "Rick")
            XCTFail("Expected an unexpected error")
        } catch let error as SearchError {
            if case .unexpected = error {
                // Correct error
            } else {
                XCTFail("Expected SearchError.unexpected, got: \(error)")
            }
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    // MARK: - Cache Tests

    func testSearchCharactersUsesCacheOnSecondSearch() async throws {
        // Given
        let counter = RequestCounter()

        MockURLProtocol.setHandler { request in
            counter.increment()

            let response = self.makeHTTPResponse(
                request: request,
                statusCode: 200
            )

            return (response, Data(self.validJSON.utf8))
        }

        let repository = makeRepository()

        // When
        let firstResult = try await repository.searchCharacters(name: "Rick")
        let secondResult = try await repository.searchCharacters(name: "rick")

        // Then
        XCTAssertEqual(firstResult.count, 1)
        XCTAssertEqual(secondResult.count, 1)
        XCTAssertEqual(counter.value, 1)
    }

    func testSearchCharactersCachesEmptyResultsAfter404() async throws {
        // Given
        let counter = RequestCounter()

        MockURLProtocol.setHandler { request in
            counter.increment()

            let response = self.makeHTTPResponse(
                request: request,
                statusCode: 404
            )

            return (response, Data())
        }

        let repository = makeRepository()

        // When
        let firstResult = try await repository.searchCharacters(
            name: "UnknownCharacter"
        )

        let secondResult = try await repository.searchCharacters(
            name: "UnknownCharacter"
        )

        // Then
        XCTAssertTrue(firstResult.isEmpty)
        XCTAssertTrue(secondResult.isEmpty)
        XCTAssertEqual(counter.value, 1)
    }

    func testSearchCharactersFetchesFromAPIWhenCacheExpires() async throws {
        // Given
        let clock = TestClock()

        let cache = CharacterCache(
            ttl: 180,
            now: { clock.now }
        )

        let counter = RequestCounter()

        let updatedJSON = validJSON.replacingOccurrences(
            of: "Rick Sanchez",
            with: "Morty Smith"
        )

        MockURLProtocol.setHandler { request in
            counter.increment()

            let response = self.makeHTTPResponse(
                request: request,
                statusCode: 200
            )

            let json = counter.value == 1
                ? self.validJSON
                : updatedJSON

            return (response, Data(json.utf8))
        }

        let repository = makeRepository(cache: cache)

        // When
        let firstResult = try await repository.searchCharacters(name: "Rick")

        clock.advance(by: 181)

        let secondResult = try await repository.searchCharacters(name: "Rick")

        // Then
        XCTAssertEqual(firstResult.first?.name, "Rick Sanchez")
        XCTAssertEqual(secondResult.first?.name, "Morty Smith")
        XCTAssertEqual(counter.value, 2)
    }

    // MARK: - Cancellation Tests

    func testSearchPropagatesCancellationFromURLSession() async {
        // Given
        MockURLProtocol.setHandler { _ in
            throw URLError(.cancelled)
        }

        let repository = makeRepository()

        // When / Then
        do {
            _ = try await repository.searchCharacters(name: "Rick")
            XCTFail("Expected a cancellation error")
        } catch is CancellationError {
            // Correct error
        } catch {
            XCTFail("Expected CancellationError, got: \(error)")
        }
    }

    // MARK: - Detail Tests

    func testGetCharacterReturnsMappedCharacter() async throws {
        // Given
        MockURLProtocol.setHandler { request in
            let response = self.makeHTTPResponse(
                request: request,
                statusCode: 200
            )

            return (response, Data(self.validDetailJSON.utf8))
        }

        let repository = makeRepository()

        // When
        let character = try await repository.getCharacter(id: 1)

        // Then
        XCTAssertEqual(character.id, 1)
        XCTAssertEqual(character.name, "Rick Sanchez")
        XCTAssertEqual(character.origin, "Earth")
    }
}

// MARK: - Mock URLProtocol

private final class MockURLProtocol: URLProtocol {

    typealias Handler = (URLRequest) throws -> (HTTPURLResponse, Data)

    private static let storage = HandlerStorage()

    static func setHandler(_ handler: @escaping Handler) {
        storage.handler = handler
    }

    static func reset() {
        storage.handler = nil
    }

    override class func canInit(with request: URLRequest) -> Bool {
        true
    }

    override class func canonicalRequest(
        for request: URLRequest
    ) -> URLRequest {
        request
    }

    override func startLoading() {
        guard let handler = Self.storage.handler else {
            client?.urlProtocol(
                self,
                didFailWithError: URLError(.badServerResponse)
            )
            return
        }

        do {
            let (response, data) = try handler(request)

            client?.urlProtocol(
                self,
                didReceive: response,
                cacheStoragePolicy: .notAllowed
            )

            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)

        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}

    private final class HandlerStorage: @unchecked Sendable {
        private let lock = NSLock()
        private var storedHandler: Handler?

        var handler: Handler? {
            get {
                lock.lock()
                defer { lock.unlock() }
                return storedHandler
            }
            set {
                lock.lock()
                defer { lock.unlock() }
                storedHandler = newValue
            }
        }
    }
}

// MARK: - Request Counter

private final class RequestCounter: @unchecked Sendable {
    private let lock = NSLock()
    private var count = 0

    var value: Int {
        lock.lock()
        defer { lock.unlock() }
        return count
    }

    func increment() {
        lock.lock()
        defer { lock.unlock() }
        count += 1
    }
}
