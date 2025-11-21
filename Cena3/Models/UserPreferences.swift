//
//  UserPreferences.swift
//  Cena3
//
//  Created by Sayaka Sasaki on 2025/11/21.
//

import Foundation

struct UserPreferences: Identifiable, Codable, Equatable {
    let id: UUID
    var preferredCookingTime: Int? // 希望調理時間（分）
    var preferredMoods: [RecipeMood] // 好みの気分
    var dislikedIngredients: [String] // 苦手な食材
    var favoriteRecipes: [UUID] // お気に入りレシピIDリスト
    var searchHistory: [String] // 検索履歴
    
    init(
        id: UUID = UUID(),
        preferredCookingTime: Int? = nil,
        preferredMoods: [RecipeMood] = [],
        dislikedIngredients: [String] = [],
        favoriteRecipes: [UUID] = [],
        searchHistory: [String] = []
    ) {
        self.id = id
        self.preferredCookingTime = preferredCookingTime
        self.preferredMoods = preferredMoods
        self.dislikedIngredients = dislikedIngredients
        self.favoriteRecipes = favoriteRecipes
        self.searchHistory = searchHistory
    }
}

