// RecipeSearchViewModel.swift - ФАЙЛ 5/9
import Foundation
import Combine

@MainActor
class RecipeSearchViewModel: ObservableObject {
    @Published var searchQuery: String = ""
    @Published var recipes: [RecipeSearchResult] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    private let service = RecipeService.shared
    private var searchTask: Task<Void, Never>?
    
    // MARK: - Search with Debounce
    func searchRecipes() {
        // Скасувати попередній пошук
        searchTask?.cancel()
        
        guard !searchQuery.trimmingCharacters(in: .whitespaces).isEmpty else {
            recipes = []
            return
        }
        
        searchTask = Task {
            // Debounce - чекаємо 0.5 секунди
            try? await Task.sleep(nanoseconds: 500_000_000)
            
            guard !Task.isCancelled else { return }
            
            isLoading = true
            errorMessage = nil
            
            do {
                let results = try await service.searchRecipes(query: searchQuery)
                
                guard !Task.isCancelled else { return }
                
                recipes = results
                isLoading = false
            } catch {
                guard !Task.isCancelled else { return }
                
                errorMessage = error.localizedDescription
                isLoading = false
            }
        }
    }
    
    // MARK: - Clear Search
    func clearSearch() {
        searchQuery = ""
        recipes = []
        errorMessage = nil
    }
}

// MARK: - Recipe Detail ViewModel
@MainActor
class RecipeDetailViewModel: ObservableObject {
    @Published var recipeDetail: RecipeDetail?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    private let service = RecipeService.shared
    
    func loadRecipeDetail(id: Int) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let detail = try await service.getRecipeDetail(id: id)
            recipeDetail = detail
            isLoading = false
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
        }
    }
}
