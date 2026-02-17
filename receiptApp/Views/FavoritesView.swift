// FavoritesView.swift - ФАЙЛ 8/9
import SwiftUI

struct FavoritesView: View {
    @EnvironmentObject var favoriteManager: FavoriteManager
    @State private var showClearAlert = false
    
    var body: some View {
        NavigationView {
            Group {
                if favoriteManager.favorites.isEmpty {
                    emptyState
                } else {
                    favoritesList
                }
            }
            .navigationTitle("Моя Кулінарна Книга")
            .toolbar {
                if !favoriteManager.favorites.isEmpty {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Очистити") {
                            showClearAlert = true
                        }
                        .foregroundColor(.red)
                    }
                }
            }
            .alert("Очистити всі збережені рецепти?", isPresented: $showClearAlert) {
                Button("Скасувати", role: .cancel) {}
                Button("Очистити", role: .destructive) {
                    favoriteManager.clearAll()
                }
            }
        }
    }
    
    private var emptyState: some View {
        VStack(spacing: 20) {
            Image(systemName: "book.closed")
                .font(.system(size: 70))
                .foregroundColor(.gray)
            
            Text("Ваша Кулінарна Книга порожня")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Збережіть улюблені рецепти,\nщоб швидко знайти їх потім")
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
                .padding(.horizontal)
        }
    }
    
    private var favoritesList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(favoriteManager.favorites) { recipe in
                    NavigationLink(destination: FavoriteRecipeDetailView(recipe: recipe)) {
                        FavoriteRecipeRowView(recipe: recipe)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .contextMenu {
                        Button(role: .destructive) {
                            favoriteManager.removeFavorite(recipe)
                        } label: {
                            Label("Видалити", systemImage: "trash")
                        }
                    }
                }
            }
            .padding()
        }
    }
}

// MARK: - Favorite Recipe Row View
struct FavoriteRecipeRowView: View {
    let recipe: FavoriteRecipe
    
    var body: some View {
        HStack(spacing: 12) {
            // Recipe Image
            AsyncImage(url: URL(string: recipe.imageURL ?? "")) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                Color.gray.opacity(0.2)
                    .overlay(Image(systemName: "photo").foregroundColor(.gray))
            }
            .frame(width: 80, height: 80)
            .cornerRadius(8)
            
            VStack(alignment: .leading, spacing: 6) {
                Text(recipe.title)
                    .font(.headline)
                    .foregroundColor(.primary)
                    .lineLimit(2)
                
                HStack(spacing: 12) {
                    if let time = recipe.readyInMinutes {
                        Label("\(time) хв", systemImage: "clock")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    if let servings = recipe.servings {
                        Label("\(servings)", systemImage: "person.2")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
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
