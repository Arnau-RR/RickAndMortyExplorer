//
//  DetailView.swift
//  RickAndMortyExplorer
//
//  Created by Arnau Rivas on 02/12/2026.
//

import SwiftUI

struct DetailView: View {
    
    @StateObject private var viewModel: DetailViewModel
    
    init(viewModel: DetailViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        Group {
            if viewModel.isLoading {
                LoadingView(
                       title: String(localized: "loading.opening_portal"),
                       subtitle: String(localized: "loading.character_information")
                   )
                
            } else if let errorMessage = viewModel.errorMessage {
                ContentUnavailableView(
                    "Error",
                    systemImage: "exclamationmark.triangle",
                    description: Text(errorMessage)
                )
                
            } else if let character = viewModel.character {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        
                        Text(character.name)
                            .font(.largeTitle.bold())
                        
                        GlassCard {
                            
                            AsyncImage(url: character.imageURL) { image in
                                image
                                    .resizable()
                                    .scaledToFit()
                            } placeholder: {
                                ProgressView()
                            }
                            .frame(maxWidth: .infinity)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            
                        }
                        
                        GlassCard {
                            Group {
                                DetailRow(title: String(localized: "detail.status"), value: character.status)
                                DetailRow(title: String(localized: "detail.species"), value: character.species)
                                DetailRow(title: String(localized: "detail.gender"), value: character.gender)
                                DetailRow(title: String(localized: "detail.origin"), value: character.origin)
                                DetailRow(title: String(localized: "detail.location"), value: character.location)
                            }
                        }
                    }
                    .padding()
                    
                }
                
            } else {
                ContentUnavailableView(
                    String(localized: "detail.unavailable"),
                    systemImage: "person.crop.circle.badge.questionmark"
                )
            }
        }
        .navigationTitle(String(localized: "detail.navigation_title"))
        .navigationBarTitleDisplayMode(.inline)
        .task {
            viewModel.loadCharacter()
        }
    }
    
    
}
