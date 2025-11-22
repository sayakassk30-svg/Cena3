//
//  NutritionCalculator.swift
//  Cena3
//
//  Created by Sayaka Sasaki on 2025/11/21.
//

import Foundation

protocol NutritionCalculatorProtocol {
    func calculateNutrition(ingredients: [Ingredient]) -> NutritionInfo
    func calculateNutritionForRecipe(recipe: Recipe) -> NutritionInfo
}

class NutritionCalculator: NutritionCalculatorProtocol {
    private let nutritionDatabase: NutritionDatabaseProtocol
    private let unitConverter: UnitConverterProtocol
    
    init(
        nutritionDatabase: NutritionDatabaseProtocol = NutritionDatabase(),
        unitConverter: UnitConverterProtocol = UnitConverter()
    ) {
        self.nutritionDatabase = nutritionDatabase
        self.unitConverter = unitConverter
    }
    
    func calculateNutrition(ingredients: [Ingredient]) -> NutritionInfo {
        var totalNutrition = NutritionInfo()
        
        for ingredient in ingredients {
            if let nutrition = calculateNutritionForIngredient(ingredient) {
                totalNutrition = totalNutrition + nutrition
            }
        }
        
        return totalNutrition
    }
    
    func calculateNutritionForRecipe(recipe: Recipe) -> NutritionInfo {
        return calculateNutrition(ingredients: recipe.ingredients)
    }
    
    private func calculateNutritionForIngredient(_ ingredient: Ingredient) -> NutritionInfo? {
        // foodIdがある場合はそれを使用、ない場合は名前で検索
        var foodItem: FoodItem?
        
        if let foodId = ingredient.foodId {
            foodItem = nutritionDatabase.searchFoodById(foodId: foodId)
            // foodIdで見つからない場合は名前で検索
            if foodItem == nil {
                foodItem = nutritionDatabase.searchFood(name: ingredient.name)
            }
        } else {
            foodItem = nutritionDatabase.searchFood(name: ingredient.name)
        }
        
        guard let food = foodItem else {
            // 材料が見つからない場合はnilを返す（エラーハンドリングは呼び出し側で）
            print("🔥みつからないよ")
            return nil
        }
        
        // 単位をgに変換
        let amountInGrams: Double
        let lowerUnit = ingredient.unit.lowercased()
        
        if lowerUnit.contains("大さじ") || lowerUnit.contains("大匙") {
            amountInGrams = unitConverter.convertTablespoonToGrams(amount: ingredient.amount, ingredient: ingredient.name)
        } else if lowerUnit.contains("小さじ") || lowerUnit.contains("小匙") {
            amountInGrams = unitConverter.convertTeaspoonToGrams(amount: ingredient.amount, ingredient: ingredient.name)
        } else if lowerUnit == "個" || lowerUnit == "枚" || lowerUnit == "本" {
            // 「個」単位の場合は食材名を渡す
            amountInGrams = unitConverter.convertPieceToGrams(amount: ingredient.amount, ingredient: ingredient.name)
        } else {
            amountInGrams = unitConverter.convertToGrams(amount: ingredient.amount, unit: ingredient.unit, ingredient: ingredient.name)
        }
        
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
}

