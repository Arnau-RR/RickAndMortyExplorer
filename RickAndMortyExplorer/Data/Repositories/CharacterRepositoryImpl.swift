//
//  CharacterRepositoryImpl.swift
//  RickAndMortyExplorer
//
//  Created by Arnau Rivas on 02/12/2026.
//

import Foundation

struct CharacterRepositoryImpl: CharacterRepository {

    private let apiClient: APIClient
    private let cache: CharacterCache

    init(
        apiClient: APIClient,
        cache: CharacterCache
    ) {
        self.apiClient = apiClient
        self.cache = cache
    }

    // MARK: - Search

    func searchCharacters(name: String) async throws -> [RMCharacter] {

        try Task.checkCancellation()

        let query = name
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()

        // Check Cache First

        if let cachedCharacters = await cache.value(for: query) {
            return cachedCharacters
        }

        try Task.checkCancellation()

        // Create URL

        var components = URLComponents(
            string: "https://rickandmortyapi.com/api/character/"
        )

        components?.queryItems = [
            URLQueryItem(name: "name", value: query)
        ]

        guard let url = components?.url else {
            throw APIError.invalidURL
        }

        // Ask API

        let response: CharacterResponseDTO

        do {
            response = try await apiClient.get(url: url)

        } catch APIError.httpError(404) {
            // If User Not Found In API, Return Empty List
            try Task.checkCancellation()
            await cache.insert([], for: query)
            return []

        } catch is CancellationError {
            throw CancellationError()

        } catch APIError.networkError {
            throw SearchError.network

        } catch APIError.httpError(let statusCode)
            where (500...599).contains(statusCode) {
            throw SearchError.server

        } catch {
            throw SearchError.unexpected
        }

        try Task.checkCancellation()

        // DTOs --> Entities

        let characters = response.results.map {
            CharacterMapper.map(from: $0)
        }

        // Save Cache

        await cache.insert(characters, for: query)

        return characters
    }

    // MARK: - Detail

    func getCharacter(id: Int) async throws -> RMCharacter {

        try Task.checkCancellation()

        guard let url = URL(
            string: "https://rickandmortyapi.com/api/character/\(id)"
        ) else {
            throw APIError.invalidURL
        }

        let dto: CharacterDTO = try await apiClient.get(url: url)

        try Task.checkCancellation()

        return CharacterMapper.map(from: dto)
    }
}
