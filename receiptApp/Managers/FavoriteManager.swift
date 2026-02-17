// FavoriteManager.swift - ФАЙЛ 4/9
import Foundation
import Combine

class FavoriteManager: ObservableObject {
    @Published var favorites: [FavoriteRecipe] = []
    
    private let favoritesKey = "savedRecipes"
    
    init() {
        loadFavorites()
    }
    
    // MARK: - Save to Favorites
    func addFavorite(_ recipe: RecipeDetail) {
        let favorite = FavoriteRecipe(from: recipe)
        
        // Перевірка, чи вже збережено
        if !favorites.contains(where: { $0.id == favorite.id }) {
            favorites.append(favorite)
            saveFavorites()
        }
    }
    
    // MARK: - Remove from Favorites
    func removeFavorite(_ recipe: FavoriteRecipe) {
        favorites.removeAll { $0.id == recipe.id }
        saveFavorites()
    }
    
    func removeFavorite(id: Int) {
        favorites.removeAll { $0.id == id }
        saveFavorites()
    }
    
    // MARK: - Check if Favorite
    func isFavorite(id: Int) -> Bool {
        favorites.contains { $0.id == id }
    }
    
    // MARK: - Persistence
    private func saveFavorites() {
        if let encoded = try? JSONEncoder().encode(favorites) {
            UserDefaults.standard.set(encoded, forKey: favoritesKey)
        }
    }
    
    private func loadFavorites() {
        if let data = UserDefaults.standard.data(forKey: favoritesKey),
           let decoded = try? JSONDecoder().decode([FavoriteRecipe].self, from: data) {
            favorites = decoded
        }
    }
    
    // MARK: - Clear All
    func clearAll() {
        favorites.removeAll()
        saveFavorites()
    }
}
