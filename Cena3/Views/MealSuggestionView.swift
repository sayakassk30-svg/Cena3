//
//  MealSuggestionView.swift
//  Cena3
//
//  Created by Sayaka Sasaki on 2025/11/21.
//

import SwiftUI
import Combine

struct MealSuggestionView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = MealSuggestionViewModel()
    @State private var showConditions: Bool = false
    @State private var selectedCookingTime: Int? = nil
    @State private var selectedMoods: Set<RecipeMood> = []
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // 提案レシピカード
                    if let suggestedRecipe = viewModel.suggestedRecipe {
                        SuggestedRecipeCard(recipe: suggestedRecipe)
                            .padding(.horizontal)
                        
                        // 提案理由
                        if let reason = viewModel.suggestionReason {
                            Text(reason)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .padding(.horizontal)
                        }
                        
                        // アクションボタン
                        HStack(spacing: 16) {
                            Button(action: {
                                viewModel.suggestAnother(excludedIds: [suggestedRecipe.id])
                            }) {
                                HStack {
                                    Image(systemName: "arrow.clockwise")
                                    Text("もう1回")
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.gray.opacity(0.2))
                                .foregroundColor(.primary)
                                .cornerRadius(12)
                            }
                            
                            NavigationLink(destination: RecipeDetailView(recipe: suggestedRecipe)) {
                                HStack {
                                    Text("これにする")
                                    Image(systemName: "chevron.right")
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.brown.opacity(0.7))
                                .foregroundColor(.white)
                                .cornerRadius(12)
                            }
                        }
                        .padding(.horizontal)
                    } else if viewModel.isLoading {
                        ProgressView()
                            .padding()
                    } else {
                        VStack(spacing: 16) {
                            Image(systemName: "fork.knife")
                                .font(.system(size: 50))
                                .foregroundColor(.gray)
                            Text("レシピが見つかりませんでした")
                                .foregroundColor(.secondary)
                        }
                        .padding()
                    }
                    
                    // 条件変更セクション
                    Button(action: {
                        showConditions.toggle()
                    }) {
                        HStack {
                            Text("条件を変更")
                            Image(systemName: showConditions ? "chevron.up" : "chevron.down")
                        }
                        .font(.subheadline)
                        .foregroundColor(.black)
                        .padding()
                    }
                    
                    if showConditions {
                        SuggestionConditionView(
                            selectedCookingTime: $selectedCookingTime,
                            selectedMoods: $selectedMoods
                        )
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("今日の献立おまかせ")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("閉じる") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                viewModel.loadSuggestion(
                    preferredCookingTime: selectedCookingTime,
                    preferredMoods: Array(selectedMoods)
                )
            }
            .onChange(of: selectedCookingTime) { oldValue, newValue in
                viewModel.loadSuggestion(
                    preferredCookingTime: newValue,
                    preferredMoods: Array(selectedMoods)
                )
            }
            .onChange(of: selectedMoods) { oldValue, newValue in
                viewModel.loadSuggestion(
                    preferredCookingTime: selectedCookingTime,
                    preferredMoods: Array(newValue)
                )
            }
        }
    }
}

struct SuggestedRecipeCard: View {
    let recipe: Recipe
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // レシピ画像（プレースホルダー）
            Rectangle()
                .fill(Color.gray.opacity(0.3))
                .frame(height: 200)
                .cornerRadius(16)
                .overlay(
                    Image(systemName: "photo")
                        .font(.system(size: 60))
                        .foregroundColor(.gray)
                )
            
            // レシピ名
            Text(recipe.title)
                .font(.title2)
                .fontWeight(.bold)
            
            // 調理時間と栄養情報
            HStack(spacing: 16) {
                Label("\(recipe.cookingTime)分", systemImage: "clock")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                if let nutrition = recipe.nutrition {
                    Text("\(Int(nutrition.calories))kcal")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
            
            // ジャンル・気分タグ
            HStack(spacing: 8) {
                Text(recipe.genre.rawValue)
                    .font(.caption)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.blue.opacity(0.2))
                    .foregroundColor(.blue)
                    .cornerRadius(8)
                
                if let mood = recipe.mood {
                    Text(mood.rawValue)
                        .font(.caption)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.green.opacity(0.2))
                        .foregroundColor(.green)
                        .cornerRadius(8)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)
    }
}

struct SuggestionConditionView: View {
    @Binding var selectedCookingTime: Int?
    @Binding var selectedMoods: Set<RecipeMood>
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // 調理時間
            VStack(alignment: .leading, spacing: 8) {
                Text("調理時間")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                HStack(spacing: 8) {
                    FilterButton(
                        title: "10分",
                        isSelected: selectedCookingTime == 10,
                        action: { selectedCookingTime = selectedCookingTime == 10 ? nil : 10 }
                    )
                    FilterButton(
                        title: "15分",
                        isSelected: selectedCookingTime == 15,
                        action: { selectedCookingTime = selectedCookingTime == 15 ? nil : 15 }
                    )
                    FilterButton(
                        title: "20分",
                        isSelected: selectedCookingTime == 20,
                        action: { selectedCookingTime = selectedCookingTime == 20 ? nil : 20 }
                    )
                    FilterButton(
                        title: "30分",
                        isSelected: selectedCookingTime == 30,
                        action: { selectedCookingTime = selectedCookingTime == 30 ? nil : 30 }
                    )
                }
            }
            
            // 気分
            VStack(alignment: .leading, spacing: 8) {
                Text("気分")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                HStack(spacing: 8) {
                    ForEach(RecipeMood.allCases, id: \.self) { mood in
                        FilterChip(
                            title: mood.rawValue,
                            isSelected: selectedMoods.contains(mood),
                            action: {
                                if selectedMoods.contains(mood) {
                                    selectedMoods.remove(mood)
                                } else {
                                    selectedMoods.insert(mood)
                                }
                            }
                        )
                    }
                }
            }
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }
}

class MealSuggestionViewModel: ObservableObject {
    @Published var suggestedRecipe: Recipe?
    @Published var suggestionReason: String?
    @Published var isLoading: Bool = false
    
    private let suggestionEngine = MealSuggestionEngine()
    private let recipeRepository: RecipeRepositoryProtocol
    private let nutritionRepository: NutritionRepositoryProtocol
    private let userPreferencesRepository: UserPreferencesRepositoryProtocol
    
    private var excludedRecipeIds: [UUID] = []
    
    init(
        recipeRepository: RecipeRepositoryProtocol = RecipeRepository(),
        nutritionRepository: NutritionRepositoryProtocol = NutritionRepository.shared,
        userPreferencesRepository: UserPreferencesRepositoryProtocol = UserPreferencesRepository()
    ) {
        self.recipeRepository = recipeRepository
        self.nutritionRepository = nutritionRepository
        self.userPreferencesRepository = userPreferencesRepository
    }
    
    func loadSuggestion(
        preferredCookingTime: Int? = nil,
        preferredMoods: [RecipeMood] = []
    ) {
        isLoading = true
        
        // 今日の栄養記録を取得
        let today = Date()
        let todayNutrition = nutritionRepository.getDailyNutrition(for: today)?.totalNutrition ?? NutritionInfo()
        
        // ユーザー設定を取得
        var preferences = userPreferencesRepository.getPreferences()
        if let cookingTime = preferredCookingTime {
            preferences.preferredCookingTime = cookingTime
        }
        if !preferredMoods.isEmpty {
            preferences.preferredMoods = preferredMoods
        }
        
        // 利用可能なレシピを取得
        let availableRecipes = recipeRepository.getAllRecipes()
        
        // 提案を生成
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            if let recipe = self.suggestionEngine.suggestRecipe(
                todayNutrition: todayNutrition,
                availableRecipes: availableRecipes,
                preferences: preferences,
                excludedRecipeIds: self.excludedRecipeIds
            ) {
                self.suggestedRecipe = recipe
                self.suggestionReason = self.generateSuggestionReason(
                    recipe: recipe,
                    todayNutrition: todayNutrition
                )
            }
            self.isLoading = false
        }
    }
    
    func suggestAnother(excludedIds: [UUID]) {
        excludedRecipeIds.append(contentsOf: excludedIds)
        loadSuggestion()
    }
    
    private func generateSuggestionReason(
        recipe: Recipe,
        todayNutrition: NutritionInfo
    ) -> String {
        guard let nutrition = recipe.nutrition else {
            return ""
        }
        
        var reasons: [String] = []
        
        // タンパク質が不足している場合
        if todayNutrition.protein < 40 && nutrition.protein > 15 {
            reasons.append("タンパク質が不足しているので")
        }
        
        // カロリーが不足している場合
        if todayNutrition.calories < 1500 && nutrition.calories > 300 {
            reasons.append("カロリーが不足しているので")
        }
        
        // 脂質が少ない場合
        if todayNutrition.fat < 30 && nutrition.fat > 10 {
            reasons.append("脂質が少ないので")
        }
        
        if reasons.isEmpty {
            return "栄養バランスを考慮して選びました"
        }
        
        return reasons.joined(separator: "、")
    }
}

#Preview {
    MealSuggestionView()
}

