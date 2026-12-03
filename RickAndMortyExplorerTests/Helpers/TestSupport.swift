//
//  TestSupport.swift
//  RickAndMortyExplorer
//
//  Created by Arnau Rivas on 02/12/2026.
//

import Foundation
@testable import RickAndMortyExplorer

// MARK: - Test Clock

final class TestClock: @unchecked Sendable {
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

// MARK: - Fixtures

enum TestFixtures {

    static func character(
        id: Int = 1,
        name: String = "Rick Sanchez"
    ) -> RMCharacter {
        RMCharacter(
            id: id,
            name: name,
            status: "Alive",
            species: "Human",
            gender: "Male",
            origin: "Earth",
            location: "Earth",
            imageURL: nil
        )
    }
}
