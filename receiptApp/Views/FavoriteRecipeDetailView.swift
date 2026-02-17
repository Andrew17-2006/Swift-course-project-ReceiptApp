// FavoriteRecipeDetailView.swift - ФАЙЛ 9/9
import SwiftUI

struct FavoriteRecipeDetailView: View {
    let recipe: FavoriteRecipe
    
    @EnvironmentObject var favoriteManager: FavoriteManager
    @State private var showShareSheet = false
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Recipe Image
                if let imageURL = recipe.imageURL {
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
                    if !recipe.ingredients.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Інгредієнти")
                                .font(.title2)
                                .fontWeight(.semibold)
                            
                            ForEach(recipe.ingredients, id: \.self) { ingredient in
                                HStack(alignment: .top) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.green)
                                        .font(.caption)
                                    Text(ingredient)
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
                        
                        Text(recipe.instructions)
                            .font(.body)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    
                    // Summary
                    if !recipe.summary.isEmpty {
                        Divider()
                        
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Опис")
                                .font(.title2)
                                .fontWeight(.semibold)
                            
                            Text(recipe.summary)
                                .font(.body)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    // Saved Date
                    Divider()
                    
                    Text("Збережено: \(recipe.savedDate.formatted(date: .abbreviated, time: .shortened))")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding()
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
                    
                    // Remove from Favorites
                    Button(action: {
                        favoriteManager.removeFavorite(recipe)
                        dismiss()
                    }) {
                        Image(systemName: "heart.fill")
                            .foregroundColor(.red)
                    }
                }
            }
        }
        .sheet(isPresented: $showShareSheet) {
            ShareSheet(items: [generateShareText()])
        }
    }
    
    private func generateShareText() -> String {
        var text = "🍳 \(recipe.title)\n\n"
        
        if let time = recipe.readyInMinutes {
            text += "⏱️ Час: \(time) хвилин\n"
        }
        if let servings = recipe.servings {
            text += "👥 Порцій: \(servings)\n"
        }
        
        if !recipe.ingredients.isEmpty {
            text += "\n📝 Інгредієнти:\n"
            for ingredient in recipe.ingredients {
                text += "• \(ingredient)\n"
            }
        }
        
        text += "\n📖 Інструкції:\n\(recipe.instructions)\n"
        
        if let url = recipe.sourceUrl {
            text += "\n🔗 Джерело: \(url)"
        }
        
        return text
    }
}
