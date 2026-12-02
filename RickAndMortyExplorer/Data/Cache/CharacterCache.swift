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

    init(ttl: TimeInterval = 180) {
        self.ttl = ttl
    }

    func value(for query: String) -> [RMCharacter]? {

        guard let entry = storage[query] else {
            return nil
        }

        guard Date() < entry.expirationDate else {
            storage.removeValue(forKey: query)
            return nil
        }

        return entry.characters
    }

    func insert(
        _ characters: [RMCharacter],
        for query: String
    ) {
        let entry = CacheEntry(
            characters: characters,
            expirationDate: Date().addingTimeInterval(ttl)
        )

        storage[query] = entry
    }

    func clear() {
        storage.removeAll()
    }
}
