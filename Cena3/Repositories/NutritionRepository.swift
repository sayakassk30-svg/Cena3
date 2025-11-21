//
//  NutritionRepository.swift
//  Cena3
//
//  Created by Sayaka Sasaki on 2025/11/21.
//

import Foundation

protocol NutritionRepositoryProtocol {
    func getDailyNutrition(for date: Date) -> DailyNutrition?
    func saveDailyNutrition(_ dailyNutrition: DailyNutrition)
    func getWeeklyNutrition(startDate: Date) -> [DailyNutrition]
    func getMonthlyNutrition(startDate: Date) -> [DailyNutrition]
}

class NutritionRepository: NutritionRepositoryProtocol {
    static let shared = NutritionRepository()
    
    private var dailyNutritions: [DailyNutrition] = []
    
    init() {
        // 将来的にCoreData/SQLiteから読み込む
    }
    
    func getDailyNutrition(for date: Date) -> DailyNutrition? {
        let calendar = Calendar.current
        return dailyNutritions.first { calendar.isDate($0.date, inSameDayAs: date) }
    }
    
    func saveDailyNutrition(_ dailyNutrition: DailyNutrition) {
        let calendar = Calendar.current
        if let index = dailyNutritions.firstIndex(where: { calendar.isDate($0.date, inSameDayAs: dailyNutrition.date) }) {
            dailyNutritions[index] = dailyNutrition
        } else {
            dailyNutritions.append(dailyNutrition)
        }
        // 将来的にCoreData/SQLiteに保存
    }
    
    func getWeeklyNutrition(startDate: Date) -> [DailyNutrition] {
        let calendar = Calendar.current
        let endDate = calendar.date(byAdding: .day, value: 7, to: startDate) ?? startDate
        
        return dailyNutritions.filter { nutrition in
            nutrition.date >= startDate && nutrition.date < endDate
        }.sorted { $0.date < $1.date }
    }
    
    func getMonthlyNutrition(startDate: Date) -> [DailyNutrition] {
        let calendar = Calendar.current
        let endDate = calendar.date(byAdding: .month, value: 1, to: startDate) ?? startDate
        
        return dailyNutritions.filter { nutrition in
            nutrition.date >= startDate && nutrition.date < endDate
        }.sorted { $0.date < $1.date }
    }
}

