//
//  NutritionDatabase.swift
//  Cena3
//
//  Created by Sayaka Sasaki on 2025/11/21.
//

import Foundation

protocol NutritionDatabaseProtocol {
    func searchFood(name: String) -> FoodItem?
    func searchFoods(keyword: String) -> [FoodItem]
    func searchFoodById(foodId: String) -> FoodItem?
    func getNutrition(foodId: String, amount: Double, unit: String) -> NutritionInfo?
}

class NutritionDatabase: NutritionDatabaseProtocol {
    private var foods: [FoodItem] = []
    private let fileName = "foods"
    
    init() {
        loadFoods()
    }
    
    func searchFood(name: String) -> FoodItem? {
        let lowerName = name.lowercased()
        return foods.first { food in
            food.name.lowercased() == lowerName ||
            food.nameVariations.contains { $0.lowercased() == lowerName }
        }
    }
    
    func searchFoods(keyword: String) -> [FoodItem] {
        return foods.filter { food in
            food.matches(keyword)
        }
    }
    
    func searchFoodById(foodId: String) -> FoodItem? {
        return foods.first { $0.id == foodId }
    }
    
    func getNutrition(foodId: String, amount: Double, unit: String) -> NutritionInfo? {
        guard let food = foods.first(where: { $0.id == foodId }) else {
            return nil
        }
        
        // 単位をgに変換
        let amountInGrams = convertToGrams(amount: amount, unit: unit)
        
        // 100gあたりの栄養価から指定量の栄養価を計算
        let ratio = amountInGrams / 100.0
        var nutrition = food.nutritionPer100g
        nutrition.calories *= ratio
        nutrition.protein *= ratio
        nutrition.fat *= ratio
        nutrition.carbohydrate *= ratio
        nutrition.sodium *= ratio
        
        return nutrition
    }
    
    private func loadFoods() {
        guard let url = Bundle.main.url(forResource: fileName, withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let foodsData = try? JSONDecoder().decode(FoodsData.self, from: data) else {
            print("Warning: Could not load foods.json. Using empty database.")
            return
        }
        self.foods = foodsData.foods
    }
    
    private func convertToGrams(amount: Double, unit: String) -> Double {
        // 基本的な単位変換
        switch unit.lowercased() {
        case "g", "グラム":
            return amount
        case "kg", "キログラム":
            return amount * 1000
        case "ml", "ミリリットル":
            // 水の密度を仮定（1ml = 1g）
            return amount
        case "l", "リットル", "L":
            return amount * 1000
        case "個", "枚", "本":
            // 個数はそのままgとして扱う（将来的により正確な変換テーブルが必要）
            return amount
        default:
            // 不明な単位はそのままgとして扱う
            return amount
        }
    }
}

