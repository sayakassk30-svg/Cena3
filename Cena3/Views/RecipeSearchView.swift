//
//  RecipeSearchView.swift
//  Cena3
//
//  Created by Sayaka Sasaki on 2025/11/21.
//

import SwiftUI
import Combine

struct RecipeSearchView: View {
    @StateObject private var viewModel = RecipeSearchViewModel()
    @State private var selectedCookingTime: Int? = nil
    @State private var selectedGenres: Set<RecipeGenre> = []
    @State private var selectedMoods: Set<RecipeMood> = []
    @State private var searchText: String = ""
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // フィルターセクション
                ScrollView {
                    SearchFiltersView(
                        selectedCookingTime: $selectedCookingTime,
                        selectedGenres: $selectedGenres,
                        selectedMoods: $selectedMoods,
                        searchText: $searchText
                    )
                    
                    // 検索ボタン
                    Button(action: {
                        performSearch()
                    }) {
                        Text("検索")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .cornerRadius(12)
                    }
                    .padding(.horizontal)
                    .padding(.bottom)
                    
                    // 検索結果
                    if viewModel.isLoading {
                        ProgressView()
                            .padding()
                    } else if viewModel.recipes.isEmpty && viewModel.hasSearched {
                        VStack(spacing: 16) {
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: 50))
                                .foregroundColor(.gray)
                            Text("レシピが見つかりませんでした")
                                .foregroundColor(.secondary)
                        }
                        .padding()
                    } else if !viewModel.recipes.isEmpty {
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: 16) {
                            ForEach(viewModel.recipes) { recipe in
                                NavigationLink(destination: RecipeDetailView(recipe: recipe)) {
                                    RecipeCardView(recipe: recipe) {}
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("レシピ検索")
        }
    }
    
    private func performSearch() {
        let ingredients = searchText.isEmpty ? nil : [searchText]
        let genres = selectedGenres.isEmpty ? nil : Array(selectedGenres)
        let moods = selectedMoods.isEmpty ? nil : Array(selectedMoods)
        
        viewModel.searchRecipes(
            ingredients: ingredients,
            cookingTime: selectedCookingTime,
            genres: genres,
            moods: moods
        )
    }
}

class RecipeSearchViewModel: ObservableObject {
    @Published var recipes: [Recipe] = []
    @Published var isLoading: Bool = false
    @Published var hasSearched: Bool = false
    
    private let recipeRepository: RecipeRepositoryProtocol
    private let userPreferencesRepository: UserPreferencesRepositoryProtocol
    
    init(
        recipeRepository: RecipeRepositoryProtocol = RecipeRepository(),
        userPreferencesRepository: UserPreferencesRepositoryProtocol = UserPreferencesRepository()
    ) {
        self.recipeRepository = recipeRepository
        self.userPreferencesRepository = userPreferencesRepository
    }
    
    func searchRecipes(
        ingredients: [String]?,
        cookingTime: Int?,
        genres: [RecipeGenre]?,
        moods: [RecipeMood]?
    ) {
        isLoading = true
        hasSearched = true
        
        // 検索実行
        let results = recipeRepository.searchRecipes(
            ingredients: ingredients,
            cookingTime: cookingTime,
            genres: genres,
            moods: moods
        )
        
        // 検索履歴に保存
        if let ingredients = ingredients, !ingredients.isEmpty {
            for ingredient in ingredients {
                userPreferencesRepository.addToSearchHistory(ingredient)
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.recipes = results
            self.isLoading = false
        }
    }
}

#Preview {
    RecipeSearchView()
}

