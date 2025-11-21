//
//  MealSuggestionEngine.swift
//  Cena3
//
//  Created by Sayaka Sasaki on 2025/11/21.
//

import Foundation

class MealSuggestionEngine {
    // 目標栄養値（1日あたり、簡易版）
    private let targetCalories: Double = 2000.0
    private let targetProtein: Double = 60.0 // g
    private let targetFat: Double = 55.0 // g
    private let targetCarbohydrate: Double = 250.0 // g
    
    func suggestRecipe(
        todayNutrition: NutritionInfo,
        availableRecipes: [Recipe],
        preferences: UserPreferences,
        excludedRecipeIds: [UUID] = []
    ) -> Recipe? {
        // 除外されたレシピをフィルタリング
        let candidateRecipes = availableRecipes.filter { !excludedRecipeIds.contains($0.id) }
        
        guard !candidateRecipes.isEmpty else {
            return nil
        }
        
        // 各レシピをスコアリング
        let scoredRecipes = candidateRecipes.map { recipe in
            (recipe: recipe, score: calculateScore(
                recipe: recipe,
                todayNutrition: todayNutrition,
                preferences: preferences
            ))
        }
        
        // スコアが高い順にソート
        let sortedRecipes = scoredRecipes.sorted { $0.score > $1.score }
        
        // 最高スコアのレシピを返す
        return sortedRecipes.first?.recipe
    }
    
    private func calculateScore(
        recipe: Recipe,
        todayNutrition: NutritionInfo,
        preferences: UserPreferences
    ) -> Double {
        guard let recipeNutrition = recipe.nutrition else {
            return 0.0
        }
        
        // 栄養補正スコア（0.5の重み）
        let nutritionScore = calculateNutritionScore(
            recipeNutrition: recipeNutrition,
            todayNutrition: todayNutrition
        )
        
        // 調理時間適合スコア（0.3の重み）
        let cookingTimeScore = calculateCookingTimeScore(
            recipeCookingTime: recipe.cookingTime,
            preferredCookingTime: preferences.preferredCookingTime
        )
        
        // 好み一致スコア（0.2の重み）
        let preferenceScore = calculatePreferenceScore(
            recipeMood: recipe.mood,
            preferredMoods: preferences.preferredMoods
        )
        
        // 重み付け合計
        let totalScore = (nutritionScore * 0.5) + (cookingTimeScore * 0.3) + (preferenceScore * 0.2)
        
        return totalScore
    }
    
    private func calculateNutritionScore(
        recipeNutrition: NutritionInfo,
        todayNutrition: NutritionInfo
    ) -> Double {
        var score: Double = 0.0
        
        // カロリーの不足度を計算
        let calorieDeficit = max(0, targetCalories - todayNutrition.calories)
        if calorieDeficit > 0 {
            let calorieContribution = min(recipeNutrition.calories, calorieDeficit) / calorieDeficit
            score += calorieContribution * 0.3
        } else {
            // 過剰摂取を避ける（上限チェック）
            let excess = todayNutrition.calories - targetCalories
            if excess > 0 && recipeNutrition.calories > 100 {
                score -= 0.1 // 高カロリーレシピは減点
            }
        }
        
        // タンパク質の不足度を計算
        let proteinDeficit = max(0, targetProtein - todayNutrition.protein)
        if proteinDeficit > 0 {
            let proteinContribution = min(recipeNutrition.protein, proteinDeficit) / proteinDeficit
            score += proteinContribution * 0.3
        }
        
        // 脂質のバランスを計算
        let fatRatio = todayNutrition.fat / max(1, todayNutrition.calories / 9) // 脂質の割合
        if fatRatio < 0.2 { // 脂質が少ない場合
            score += min(recipeNutrition.fat / 20.0, 0.2) * 0.2
        } else if fatRatio > 0.35 { // 脂質が多い場合
            if recipeNutrition.fat > 15 {
                score -= 0.1 // 高脂質レシピは減点
            }
        }
        
        // 炭水化物の不足度を計算
        let carbDeficit = max(0, targetCarbohydrate - todayNutrition.carbohydrate)
        if carbDeficit > 0 {
            let carbContribution = min(recipeNutrition.carbohydrate, carbDeficit) / carbDeficit
            score += carbContribution * 0.2
        }
        
        return max(0, min(1.0, score)) // 0.0〜1.0の範囲に正規化
    }
    
    private func calculateCookingTimeScore(
        recipeCookingTime: Int,
        preferredCookingTime: Int?
    ) -> Double {
        guard let preferredTime = preferredCookingTime else {
            return 0.7 // 設定がない場合は中程度のスコア
        }
        
        if recipeCookingTime <= preferredTime {
            return 1.0 // 希望時間内
        } else if recipeCookingTime <= Int(Double(preferredTime) * 1.5) {
            return 0.7 // 希望時間の1.5倍以内
        } else {
            return 0.3 // それ以上
        }
    }
    
    private func calculatePreferenceScore(
        recipeMood: RecipeMood?,
        preferredMoods: [RecipeMood]
    ) -> Double {
        guard let mood = recipeMood else {
            return 0.5 // 気分が設定されていない場合は中程度
        }
        
        if preferredMoods.isEmpty {
            return 0.5 // 好みが設定されていない場合は中程度
        }
        
        if preferredMoods.contains(mood) {
            return 1.0 // 完全一致
        } else {
            return 0.0 // 不一致
        }
    }
}

