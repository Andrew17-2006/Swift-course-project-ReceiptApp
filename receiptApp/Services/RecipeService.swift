// RecipeService.swift - ФАЙЛ 3/9
import Foundation

enum NetworkError: LocalizedError {
    case invalidURL
    case noData
    case decodingError
    case serverError(String)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Невірний URL"
        case .noData:
            return "Дані не отримано"
        case .decodingError:
            return "Помилка обробки даних"
        case .serverError(let message):
            return "Помилка сервера: \(message)"
        }
    }
}

class RecipeService {
    static let shared = RecipeService()
    
    // ВАЖЛИВО: Замініть на ваш API ключ з https://spoonacular.com/food-api
    private let apiKey = "b9b3a1f269b14d8087ec25c0602a3f17"
    private let baseURL = "https://api.spoonacular.com"
    
    private init() {}
    
    // MARK: - Search Recipes
    func searchRecipes(query: String, number: Int = 20) async throws -> [RecipeSearchResult] {
        let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
        let urlString = "\(baseURL)/recipes/complexSearch?query=\(encodedQuery)&number=\(number)&apiKey=\(apiKey)"
        
        print("🔍 Пошук: \(query)")
        print("🌐 URL: \(urlString)")
        
        guard let url = URL(string: urlString) else {
            print("❌ Невірний URL")
            throw NetworkError.invalidURL
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        print("📥 Отримано \(data.count) байт даних")
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            let statusCode = (response as? HTTPURLResponse)?.statusCode ?? 0
            print("❌ Помилка сервера: \(statusCode)")
            
            // Спробуємо прочитати повідомлення про помилку
            if let errorText = String(data: data, encoding: .utf8) {
                print("📄 Відповідь сервера: \(errorText)")
            }
            
            throw NetworkError.serverError("Код відповіді: \(statusCode)")
        }
        
        do {
            let searchResponse = try JSONDecoder().decode(RecipeSearchResponse.self, from: data)
            print("✅ Знайдено \(searchResponse.results.count) рецептів")
            return searchResponse.results
        } catch {
            print("❌ Decoding error: \(error)")
            if let jsonString = String(data: data, encoding: .utf8) {
                print("📄 JSON: \(jsonString)")
            }
            throw NetworkError.decodingError
        }
    }
    
    // MARK: - Get Recipe Detail
    func getRecipeDetail(id: Int) async throws -> RecipeDetail {
        let urlString = "\(baseURL)/recipes/\(id)/information?apiKey=\(apiKey)"
        
        guard let url = URL(string: urlString) else {
            throw NetworkError.invalidURL
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw NetworkError.serverError("Код відповіді: \((response as? HTTPURLResponse)?.statusCode ?? 0)")
        }
        
        do {
            let recipeDetail = try JSONDecoder().decode(RecipeDetail.self, from: data)
            return recipeDetail
        } catch {
            print("Decoding error: \(error)")
            throw NetworkError.decodingError
        }
    }
}
