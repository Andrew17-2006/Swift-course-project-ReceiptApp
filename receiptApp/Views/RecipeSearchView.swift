// RecipeSearchView.swift - ФАЙЛ 6/9
import SwiftUI

struct RecipeSearchView: View {
    @StateObject private var viewModel = RecipeSearchViewModel()
    
    var body: some View {
        NavigationView {
            VStack {
                // Search Bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)
                    
                    TextField("Пошук рецептів або інгредієнтів...", text: $viewModel.searchQuery)
                        .textFieldStyle(PlainTextFieldStyle())
                        .onChange(of: viewModel.searchQuery) { _, _ in
                            viewModel.searchRecipes()
                        }
                    
                    if !viewModel.searchQuery.isEmpty {
                        Button(action: {
                            viewModel.clearSearch()
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.gray)
                        }
                    }
                }
                .padding(10)
                .background(Color(.systemGray6))
                .cornerRadius(10)
                .padding(.horizontal)
                
                // Content
                if viewModel.isLoading {
                    Spacer()
                    ProgressView("Завантаження...")
                    Spacer()
                } else if let error = viewModel.errorMessage {
                    Spacer()
                    VStack(spacing: 16) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.system(size: 50))
                            .foregroundColor(.orange)
                        Text(error)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding()
                    }
                    Spacer()
                } else if viewModel.recipes.isEmpty && !viewModel.searchQuery.isEmpty {
                    Spacer()
                    VStack(spacing: 16) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 50))
                            .foregroundColor(.gray)
                        Text("Нічого не знайдено")
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                } else if viewModel.recipes.isEmpty {
                    Spacer()
                    VStack(spacing: 16) {
                        Image(systemName: "book.closed")
                            .font(.system(size: 50))
                            .foregroundColor(.blue)
                        Text("Почніть пошук рецептів")
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                } else {
                    recipeList
                }
            }
            .navigationTitle("Пошук Рецептів")
        }
    }
    
    private var recipeList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(viewModel.recipes) { recipe in
                    NavigationLink(destination: RecipeDetailView(recipeId: recipe.id)) {
                        RecipeRowView(recipe: recipe)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding()
        }
    }
}

// MARK: - Recipe Row View
struct RecipeRowView: View {
    let recipe: RecipeSearchResult
    
    var body: some View {
        HStack(spacing: 12) {
            // Recipe Image
            AsyncImage(url: URL(string: recipe.image ?? "")) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                Color.gray.opacity(0.2)
                    .overlay(Image(systemName: "photo").foregroundColor(.gray))
            }
            .frame(width: 80, height: 80)
            .cornerRadius(8)
            
            // Recipe Title
            Text(recipe.title)
                .font(.headline)
                .foregroundColor(.primary)
                .multilineTextAlignment(.leading)
                .lineLimit(2)
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
                .font(.caption)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 3, x: 0, y: 2)
    }
}
