//
//  SearchView.swift
//  RickAndMortyExplorer
//
//  Created by Arnau Rivas on 02/12/2026.
//

import SwiftUI

struct SearchView: View {

    @StateObject private var viewModel: SearchViewModel

    init(viewModel: SearchViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    LoadingView(
                            title: String(localized: "loading.exploring_multiverse"),
                            subtitle: String(localized: "loading.searching_characters")
                        )
                } else if let errorMessage = viewModel.errorMessage {
                    errorView(errorMessage)
                } else if viewModel.characters.isEmpty && viewModel.hasSearched {
                    ContentUnavailableView(
                        String(localized: "search.not_found.title"),
                        systemImage: "person.crop.circle.badge.questionmark",
                        description: Text(String(localized: "search.not_found.message"))
                    )
                } else if viewModel.characters.isEmpty {
                    ContentUnavailableView(
                        String(localized: "search.empty.title"),
                        systemImage: "magnifyingglass",
                        description: Text(String(localized: "search.empty.message"))
                    )
                
                } else {
                    List(viewModel.characters) { character in
                        NavigationLink {
                            DetailView(
                                viewModel: viewModel.makeDetailViewModel(for: character)
                            )
                        } label: {
                            CharacterRowView(character: character)
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Rick and Morty")
            .searchable(
                text: $viewModel.query,
                prompt: String(localized: "search.placeholder")
            )
            .onSubmit(of: .search) {
                viewModel.search()
            }
            .onChange(of: viewModel.query) { _, newValue in
                if newValue.isEmpty {
                    viewModel.cancelSearch()
                    viewModel.clearResults()
                }
            }
        }
    }

    private func errorView(_ message: String) -> some View {
        ContentUnavailableView {
            Label(String(localized: "error.generic.title"), systemImage: "wifi.exclamationmark")
        } description: {
            Text(message)
        } actions: {
            Button(String(localized: "error.retry")) {
                viewModel.search()
            }
            .buttonStyle(.borderedProminent)
        }
    }
}
