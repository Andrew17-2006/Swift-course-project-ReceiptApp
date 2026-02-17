// RecipeApp.swift
import SwiftUI

@main
struct RecipeApp: App {
    @StateObject private var favoriteManager = FavoriteManager()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(favoriteManager)
        }
    }
}

// ContentView.swift
struct ContentView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            RecipeSearchView()
                .tabItem {
                    Label("Пошук", systemImage: "magnifyingglass")
                }
                .tag(0)
            
            FavoritesView()
                .tabItem {
                    Label("Моя Книга", systemImage: "book.fill")
                }
                .tag(1)
        }
    }
}

// ФАЙЛ 1/9: RecipeApp.swift + ContentView.swift
// Головна структура додатку з двома вкладками
