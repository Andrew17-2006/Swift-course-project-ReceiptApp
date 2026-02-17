// RecipeDetailView.swift - ФАЙЛ 7/9
import SwiftUI

struct RecipeDetailView: View {
    let recipeId: Int
    
    @StateObject private var viewModel = RecipeDetailViewModel()
    @EnvironmentObject var favoriteManager: FavoriteManager
    @State private var showShareSheet = false
    
    var body: some View {
        ScrollView {
            if viewModel.isLoading {
                ProgressView("Завантаження деталей...")
                    .padding()
            } else if let error = viewModel.errorMessage {
                VStack(spacing: 16) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.system(size: 50))
                        .foregroundColor(.orange)
                    Text(error)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding()
                }
                .padding()
            } else if let recipe = viewModel.recipeDetail {
                recipeContent(recipe: recipe)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                HStack(spacing: 16) {
                    // Share Button
                    Button(action: {
                        showShareSheet = true
                    }) {
                        Image(systemName: "square.and.arrow.up")
                    }
                    
                    // Favorite Button
                    if let recipe = viewModel.recipeDetail {
                        Button(action: {
                            if favoriteManager.isFavorite(id: recipe.id) {
                                favoriteManager.removeFavorite(id: recipe.id)
                            } else {
                                favoriteManager.addFavorite(recipe)
                            }
                        }) {
                            Image(systemName: favoriteManager.isFavorite(id: recipe.id) ? "heart.fill" : "heart")
                                .foregroundColor(favoriteManager.isFavorite(id: recipe.id) ? .red : .blue)
                        }
                    }
                }
            }
        }
        .sheet(isPresented: $showShareSheet) {
            if let recipe = viewModel.recipeDetail {
                ShareSheet(items: [generateShareText(recipe: recipe)])
            }
        }
        .task {
            await viewModel.loadRecipeDetail(id: recipeId)
        }
    }
    
    @ViewBuilder
    private func recipeContent(recipe: RecipeDetail) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            // Recipe Image
            if let imageURL = recipe.image {
                AsyncImage(url: URL(string: imageURL)) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Color.gray.opacity(0.2)
                        .overlay(ProgressView())
                }
                .frame(height: 250)
                .clipped()
            }
            
            VStack(alignment: .leading, spacing: 16) {
                // Title
                Text(recipe.title)
                    .font(.title)
                    .fontWeight(.bold)
                
                // Info Row
                HStack(spacing: 20) {
                    if let time = recipe.readyInMinutes {
                        Label("\(time) хв", systemImage: "clock")
                    }
                    if let servings = recipe.servings {
                        Label("\(servings) порцій", systemImage: "person.2")
                    }
                }
                .font(.subheadline)
                .foregroundColor(.secondary)
                
                Divider()
                
                // Ingredients
                if let ingredients = recipe.extendedIngredients, !ingredients.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Інгредієнти")
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        ForEach(ingredients) { ingredient in
                            HStack(alignment: .top) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                                    .font(.caption)
                                Text(ingredient.original)
                                    .font(.body)
                            }
                        }
                    }
                    
                    Divider()
                }
                
                // Instructions
                VStack(alignment: .leading, spacing: 12) {
                    Text("Інструкції")
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    Text(recipe.cleanInstructions)
                        .font(.body)
                        .fixedSize(horizontal: false, vertical: true)
                }
                
                // Summary (optional)
                if !recipe.cleanSummary.isEmpty {
                    Divider()
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Опис")
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        Text(recipe.cleanSummary)
                            .font(.body)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding()
        }
    }
    
    private func generateShareText(recipe: RecipeDetail) -> String {
        var text = "🍳 \(recipe.title)\n\n"
        
        if let time = recipe.readyInMinutes {
            text += "⏱️ Час: \(time) хвилин\n"
        }
        if let servings = recipe.servings {
            text += "👥 Порцій: \(servings)\n"
        }
        
        if let ingredients = recipe.extendedIngredients, !ingredients.isEmpty {
            text += "\n📝 Інгредієнти:\n"
            for ingredient in ingredients {
                text += "• \(ingredient.original)\n"
            }
        }
        
        text += "\n📖 Інструкції:\n\(recipe.cleanInstructions)\n"
        
        if let url = recipe.sourceUrl {
            text += "\n🔗 Джерело: \(url)"
        }
        
        return text
    }
}

// MARK: - Share Sheet
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
