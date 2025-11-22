//
//  RecipeDetailView.swift
//  Cena3
//
//  Created by Sayaka Sasaki on 2025/11/21.
//

import SwiftUI

struct RecipeDetailView: View {
    let recipe: Recipe
    @Environment(\.dismiss) var dismiss
    @State private var showCookingMode: Bool = false
    @State private var isFavorite: Bool = false
    
    private let userPreferencesRepository = UserPreferencesRepository()
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // レシピ画像（プレースホルダー）
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(height: 250)
                    .overlay(
                        //Image(systemName: "photo")
                        Image("oyakodon")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                    )
                    .overlay(
                        // お気に入りボタン
                        VStack {
                            HStack {
                                Spacer()
                                Button(action: {
                                    toggleFavorite()
                                }) {
                                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                                        .font(.title2)
                                        .foregroundColor(isFavorite ? .red : .white)
                                        .padding()
                                        .background(Color.black.opacity(0.3))
                                        .clipShape(Circle())
                                }
                                .padding()
                            }
                            Spacer()
                        }
                    )
                
                // 基本情報
                VStack(alignment: .leading, spacing: 12) {
                    Text(recipe.title)
                        .font(.title)
                        .fontWeight(.bold)
                    
                    HStack(spacing: 16) {
                        Label("\(recipe.cookingTime)分", systemImage: "clock")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        Text(recipe.genre.rawValue)
                            .font(.subheadline)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.blue.opacity(0.2))
                            .foregroundColor(.blue)
                            .cornerRadius(4)
                        
                        if let mood = recipe.mood {
                            Text(mood.rawValue)
                                .font(.subheadline)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.green.opacity(0.2))
                                .foregroundColor(.green)
                                .cornerRadius(4)
                        }
                    }
                    
                    if let description = recipe.description {
                        Text(description)
                            .font(.body)
                            .foregroundColor(.secondary)
                            .padding(.top, 4)
                    }
                }
                .padding(.horizontal)
                
                // 栄養情報
                if let nutrition = recipe.nutrition {
                    NutritionInfoView(nutrition: nutrition)
                        .padding(.horizontal)
                }
                
                // 材料リスト
                IngredientListView(ingredients: recipe.ingredients)
                
                // 調理手順
                VStack(alignment: .leading, spacing: 12) {
                    Text("作り方")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    ForEach(recipe.steps.sorted(by: { $0.stepNumber < $1.stepNumber })) { step in
                        HStack(alignment: .top, spacing: 12) {
                            Text("\(step.stepNumber)")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(width: 30, height: 30)
                                .background(Color.yellow.opacity(0.5))
                                .clipShape(Circle())
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(step.description)
                                    .foregroundColor(.primary)
                                
                                if let timerDuration = step.timerDuration {
                                    Label("\(timerDuration / 60)分", systemImage: "timer")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                            
                            Spacer()
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 8)
                    }
                }
                .padding(.vertical)
                
                // 調理開始ボタン
                Button(action: {
                    showCookingMode = true
                }) {
                    Text("調理を始める")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.brown)
                        .cornerRadius(12)
                }
                .padding(.horizontal)
                .padding(.bottom)
            }
        }
        .navigationTitle(recipe.title)
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(isPresented: $showCookingMode) {
            NavigationStack {
                CookingModeView(recipe: recipe)
            }
        }
        .onAppear {
            checkFavoriteStatus()
        }
    }
    
    private func checkFavoriteStatus() {
        isFavorite = userPreferencesRepository.getPreferences().favoriteRecipes.contains(recipe.id)
    }
    
    private func toggleFavorite() {
        if isFavorite {
            userPreferencesRepository.removeFavoriteRecipe(recipe.id)
        } else {
            userPreferencesRepository.addFavoriteRecipe(recipe.id)
        }
        checkFavoriteStatus()
    }
}

#Preview {
    NavigationStack {
        RecipeDetailView(
            recipe: Recipe(
                title: "親子丼",
                description: "鶏肉と卵を使った定番の丼物",
                cookingTime: 15,
                genre: .japanese,
                mood: .light,
                ingredients: [
                    Ingredient(name: "鶏もも肉", amount: 200, unit: "g"),
                    Ingredient(name: "玉ねぎ", amount: 1, unit: "個"),
                    Ingredient(name: "卵", amount: 2, unit: "個"),
                    Ingredient(name: "しょうゆ", amount: 2, unit: "大さじ")
                ],
                steps: [
                    CookingStep(stepNumber: 1, description: "鶏もも肉を一口大に切る"),
                    CookingStep(stepNumber: 2, description: "玉ねぎを薄切りにする"),
                    CookingStep(stepNumber: 3, description: "フライパンで鶏肉を炒める", timerDuration: 300),
                    CookingStep(stepNumber: 4, description: "調味料を加えて煮る", timerDuration: 180),
                    CookingStep(stepNumber: 5, description: "卵を流し入れて半熟にする")
                ],
                nutrition: NutritionInfo(
                    calories: 500,
                    protein: 25.0,
                    fat: 15.0,
                    carbohydrate: 60.0,
                    sodium: 2.5
                )
            )
        )
    }
}

