//
//  CharacterCacheTests.swift
//  RickAndMortyExplorer
//
//  Created by Arnau Rivas on 02/12/2026.
//

import XCTest
@testable import RickAndMortyExplorer

final class CharacterCacheTests: XCTestCase {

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
        let character = TestFixtures.character()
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

        // When
        await cache.insert([TestFixtures.character()], for: "rick")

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

        // When
        await cache.insert([TestFixtures.character()], for: "rick")
        await cache.clear()

        let result = await cache.value(for: "rick")

        // Then
        XCTAssertNil(result)
    }
}
