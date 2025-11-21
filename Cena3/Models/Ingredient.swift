//
//  Ingredient.swift
//  Cena3
//
//  Created by Sayaka Sasaki on 2025/11/21.
//

import Foundation

struct Ingredient: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String // 材料名
    var amount: Double // 分量
    var unit: String // 単位（g, ml, 個など）
    var foodId: String? // 食品成分表のID（栄養計算用）
    
    init(
        id: UUID = UUID(),
        name: String,
        amount: Double,
        unit: String,
        foodId: String? = nil
    ) {
        self.id = id
        self.name = name
        self.amount = amount
        self.unit = unit
        self.foodId = foodId
    }
}

