//
//  NutritionInfo.swift
//  Cena3
//
//  Created by Sayaka Sasaki on 2025/11/21.
//

import Foundation

struct NutritionInfo: Identifiable, Codable, Equatable {
    let id: String
    var calories: Double // カロリー（kcal）
    var protein: Double // タンパク質（g）
    var fat: Double // 脂質（g）
    var carbohydrate: Double // 炭水化物（g）
    var sodium: Double // 食塩相当量（g）
    
    init(
        id: String = UUID().uuidString,
        calories: Double = 0,
        protein: Double = 0,
        fat: Double = 0,
        carbohydrate: Double = 0,
        sodium: Double = 0
    ) {
        self.id = id
        self.calories = calories
        self.protein = protein
        self.fat = fat
        self.carbohydrate = carbohydrate
        self.sodium = sodium
    }
    
    /// 2つのNutritionInfoを合算する
    static func + (lhs: NutritionInfo, rhs: NutritionInfo) -> NutritionInfo {
        NutritionInfo(
            calories: lhs.calories + rhs.calories,
            protein: lhs.protein + rhs.protein,
            fat: lhs.fat + rhs.fat,
            carbohydrate: lhs.carbohydrate + rhs.carbohydrate,
            sodium: lhs.sodium + rhs.sodium
        )
    }
}

