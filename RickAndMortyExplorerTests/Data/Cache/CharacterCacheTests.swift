//
//  CharacterCacheTests.swift
//  RickAndMortyExplorer
//
//  Created by Arnau Rivas on 02/12/2026.
//

import XCTest
@testable import RickAndMortyExplorer

final class CharacterCacheTests: XCTestCase {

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

    // MARK: - Tests

    func testCacheReturnsNilWhenEntryDoesNotExist() async {
        // Given
        let cache = CharacterCache()

        // When
        let result = await cache.value(for: "rick")

        // Then
        XCTAssertNil(result)
    }

    func testCacheStoresAndReturnsCharacters() async {
        // Given
        let character = makeCharacter()
        let cache = CharacterCache()

        // When
        await cache.insert([character], for: "rick")
        let result = await cache.value(for: "rick")

        // Then
        XCTAssertEqual(result, [character])
    }

    func testCacheReturnsNilWhenEntryExpires() async {
        // Given
        let clock = TestClock()

        let cache = CharacterCache(
            ttl: 180,
            now: { clock.now }
        )

        let character = makeCharacter()

        // When
        await cache.insert([character], for: "rick")

        clock.advance(by: 181)

        let result = await cache.value(for: "rick")

        // Then
        XCTAssertNil(result)
    }

    func testCacheStoresEmptyResults() async {
        // Given
        let cache = CharacterCache()

        // When
        await cache.insert([], for: "unknown")
        let result = await cache.value(for: "unknown")

        // Then
        XCTAssertNotNil(result)
        XCTAssertTrue(result?.isEmpty == true)
    }

    func testClearRemovesAllEntries() async {
        // Given
        let cache = CharacterCache()
        let character = makeCharacter()

        // When
        await cache.insert([character], for: "rick")
        await cache.clear()

        let result = await cache.value(for: "rick")

        // Then
        XCTAssertNil(result)
    }
}

private final class TestClock: @unchecked Sendable {
    private let lock = NSLock()
    private var currentDate = Date()

    var now: Date {
        lock.lock()
        defer { lock.unlock() }
        return currentDate
    }

    func advance(by seconds: TimeInterval) {
        lock.lock()
        defer { lock.unlock() }
        currentDate.addTimeInterval(seconds)
    }
}
