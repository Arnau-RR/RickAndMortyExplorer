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
                       title: "Abriendo portal...",
                       subtitle: "Cargando información del personaje"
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
                                DetailRow(title: "Status", value: character.status)
                                DetailRow(title: "Species", value: character.species)
                                DetailRow(title: "Gender", value: character.gender)
                                DetailRow(title: "Origin", value: character.origin)
                                DetailRow(title: "Location", value: character.location)
                            }
                        }
                    }
                    .padding()
                    
                }
                
            } else {
                ContentUnavailableView(
                    "Personaje no disponible",
                    systemImage: "person.crop.circle.badge.questionmark"
                )
            }
        }
        .navigationTitle("Detalle")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            viewModel.loadCharacter()
        }
    }
    
    
}
