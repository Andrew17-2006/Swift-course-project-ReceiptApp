// Recipe.swift - ФАЙЛ 2/9
import Foundation

// MARK: - Search Response Models
struct RecipeSearchResponse: Codable {
    let results: [RecipeSearchResult]
    let offset: Int
    let number: Int
    let totalResults: Int
}

struct RecipeSearchResult: Codable, Identifiable {
    let id: Int
    let title: String
    let image: String?
    let imageType: String?
}

// MARK: - Recipe Detail Models
struct RecipeDetail: Codable, Identifiable {
    let id: Int
    let title: String
    let image: String?
    let summary: String?
    let instructions: String?
    let extendedIngredients: [Ingredient]?
    let readyInMinutes: Int?
    let servings: Int?
    let sourceUrl: String?
    
    var cleanSummary: String {
        stripHTML(from: summary ?? "")
    }
    
    var cleanInstructions: String {
        stripHTML(from: instructions ?? "Інструкції недоступні")
    }
    
    private func stripHTML(from text: String) -> String {
        let regex = try? NSRegularExpression(pattern: "<[^>]+>", options: [])
        let range = NSRange(location: 0, length: text.utf16.count)
        let cleanText = regex?.stringByReplacingMatches(in: text, options: [], range: range, withTemplate: "") ?? text
        return cleanText.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

struct Ingredient: Codable, Identifiable {
    let id: Int
    let name: String
    let amount: Double
    let unit: String
    let original: String
}

// MARK: - Favorite Recipe (for local storage)
struct FavoriteRecipe: Codable, Identifiable {
    let id: Int
    let title: String
    let imageURL: String?
    let summary: String
    let instructions: String
    let ingredients: [String]
    let readyInMinutes: Int?
    let servings: Int?
    let sourceUrl: String?
    let savedDate: Date
    
    init(from detail: RecipeDetail) {
        self.id = detail.id
        self.title = detail.title
        self.imageURL = detail.image
        self.summary = detail.cleanSummary
        self.instructions = detail.cleanInstructions
        self.ingredients = detail.extendedIngredients?.map { $0.original } ?? []
        self.readyInMinutes = detail.readyInMinutes
        self.servings = detail.servings
        self.sourceUrl = detail.sourceUrl
        self.savedDate = Date()
    }
}
