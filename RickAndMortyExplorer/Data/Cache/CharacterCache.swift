//
//  CharacterCache.swift
//  RickAndMortyExplorer
//
//  Created by Arnau Rivas on 02/12/2026.
//

import Foundation

actor CharacterCache {

    private struct CacheEntry {
        let characters: [RMCharacter]
        let expirationDate: Date
    }

    private var storage: [String: CacheEntry] = [:]

    private let ttl: TimeInterval
    private let now: () -> Date

    init(
        ttl: TimeInterval = 180,
        now: @escaping () -> Date = Date.init
    ) {
        self.ttl = ttl
        self.now = now
    }

    func value(for query: String) -> [RMCharacter]? {
        guard let entry = storage[query] else {
            return nil
        }

        guard now() < entry.expirationDate else {
            storage.removeValue(forKey: query)
            return nil
        }

        return entry.characters
    }

    func insert(_ characters: [RMCharacter], for query: String) {
        let entry = CacheEntry(
            characters: characters,
            expirationDate: now().addingTimeInterval(ttl)
        )

        storage[query] = entry
    }

    func clear() {
        storage.removeAll()
    }
}
