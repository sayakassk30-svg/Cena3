//
//  DailyNutrition.swift
//  Cena3
//
//  Created by Sayaka Sasaki on 2025/11/21.
//

import Foundation

struct DailyNutrition: Identifiable, Codable, Equatable {
    let id: UUID
    var date: Date // 記録日
    var breakfast: NutritionInfo? // 朝食の栄養
    var lunch: NutritionInfo? // 昼食の栄養
    var dinner: NutritionInfo? // 夕食の栄養
    var snacks: [NutritionInfo] // 間食の栄養
    var totalNutrition: NutritionInfo { // 合計栄養（計算値）
        var total = NutritionInfo()
        if let breakfast = breakfast {
            total = total + breakfast
        }
        if let lunch = lunch {
            total = total + lunch
        }
        if let dinner = dinner {
            total = total + dinner
        }
        for snack in snacks {
            total = total + snack
        }
        return total
    }
    
    init(
        id: UUID = UUID(),
        date: Date = Date(),
        breakfast: NutritionInfo? = nil,
        lunch: NutritionInfo? = nil,
        dinner: NutritionInfo? = nil,
        snacks: [NutritionInfo] = []
    ) {
        self.id = id
        self.date = date
        self.breakfast = breakfast
        self.lunch = lunch
        self.dinner = dinner
        self.snacks = snacks
    }
}

