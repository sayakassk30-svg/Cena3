//
//  Recipe.swift
//  Cena3
//
//  Created by Sayaka Sasaki on 2025/11/21.
//

import Foundation

struct Recipe: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String // レシピ名
    var imageURL: String? // 画像URL（ローカルまたはリモート）
    var description: String? // レシピの説明
    var cookingTime: Int // 調理時間（分）
    var genre: RecipeGenre // ジャンル（和/洋/中）
    var mood: RecipeMood? // 気分（さっぱり・こってり・ヘルシー）
    var ingredients: [Ingredient] // 材料リスト
    var steps: [CookingStep] // 調理手順
    var nutrition: NutritionInfo? // 栄養情報
    var createdAt: Date // 作成日時
    var updatedAt: Date // 更新日時
    
    init(
        id: UUID = UUID(),
        title: String,
        imageURL: String? = nil,
        description: String? = nil,
        cookingTime: Int,
        genre: RecipeGenre,
        mood: RecipeMood? = nil,
        ingredients: [Ingredient] = [],
        steps: [CookingStep] = [],
        nutrition: NutritionInfo? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.imageURL = imageURL
        self.description = description
        self.cookingTime = cookingTime
        self.genre = genre
        self.mood = mood
        self.ingredients = ingredients
        self.steps = steps
        self.nutrition = nutrition
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

