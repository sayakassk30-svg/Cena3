//
//  FoodItem.swift
//  Cena3
//
//  Created by Sayaka Sasaki on 2025/11/21.
//

import Foundation

struct FoodItem: Identifiable, Codable, Equatable {
    let id: String // 食品ID
    var name: String // 食品名
    var nameVariations: [String] // 別名・表記ゆれ対応
    var nutritionPer100g: NutritionInfo // 100gあたりの栄養価
    var category: String? // 食品カテゴリ
    
    init(
        id: String,
        name: String,
        nameVariations: [String] = [],
        nutritionPer100g: NutritionInfo,
        category: String? = nil
    ) {
        self.id = id
        self.name = name
        self.nameVariations = nameVariations
        self.nutritionPer100g = nutritionPer100g
        self.category = category
    }
    
    /// 食品名または別名に一致するかチェック
    func matches(_ searchTerm: String) -> Bool {
        let lowerSearchTerm = searchTerm.lowercased()
        if name.lowercased().contains(lowerSearchTerm) {
            return true
        }
        return nameVariations.contains { $0.lowercased().contains(lowerSearchTerm) }
    }
}

struct FoodsData: Codable {
    let foods: [FoodItem]
}

