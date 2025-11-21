//
//  NutritionCommentView.swift
//  Cena3
//
//  Created by Sayaka Sasaki on 2025/11/21.
//

import SwiftUI

struct NutritionCommentView: View {
    let nutrition: NutritionInfo
    
    var comments: [String] {
        analyzeNutritionBalance(nutrition: nutrition)
    }
    
    var body: some View {
        if !comments.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                Text("栄養バランスのアドバイス")
                    .font(.headline)
                
                ForEach(comments, id: \.self) { comment in
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "info.circle.fill")
                            .foregroundColor(.blue)
                            .font(.caption)
                        Text(comment)
                            .font(.subheadline)
                            .foregroundColor(.primary)
                    }
                }
            }
            .padding()
            .background(Color.blue.opacity(0.1))
            .cornerRadius(12)
        }
    }
    
    private func analyzeNutritionBalance(nutrition: NutritionInfo) -> [String] {
        var comments: [String] = []
        
        // 脂質のチェック（総カロリーの30%を超える場合）
        let fatCalories = nutrition.fat * 9
        let fatRatio = fatCalories / max(1, nutrition.calories)
        if fatRatio > 0.35 {
            comments.append("脂質が多めです。バランスの良い食事を心がけましょう。")
        } else if fatRatio < 0.2 && nutrition.calories > 500 {
            comments.append("脂質が少なめです。適度な脂質も必要です。")
        }
        
        // タンパク質のチェック（体重1kgあたり1g未満を想定、簡易的に60g未満）
        if nutrition.protein < 40 && nutrition.calories > 1000 {
            comments.append("タンパク質が不足しています。肉・魚・豆類を意識して摂りましょう。")
        }
        
        // 食塩相当量のチェック（6gを超える場合）
        if nutrition.sodium > 6.0 {
            comments.append("塩分が多めです。減塩を心がけましょう。")
        }
        
        // カロリーのチェック
        if nutrition.calories < 1200 {
            comments.append("カロリーが少なめです。適切な量を摂取しましょう。")
        } else if nutrition.calories > 2500 {
            comments.append("カロリーが多めです。適度な運動も心がけましょう。")
        }
        
        // 炭水化物のチェック
        let carbCalories = nutrition.carbohydrate * 4
        let carbRatio = carbCalories / max(1, nutrition.calories)
        if carbRatio < 0.4 && nutrition.calories > 1000 {
            comments.append("炭水化物が少なめです。ご飯やパンも適度に摂りましょう。")
        }
        
        return comments
    }
}

#Preview {
    NutritionCommentView(
        nutrition: NutritionInfo(
            calories: 1800,
            protein: 35.0,
            fat: 70.0,
            carbohydrate: 200.0,
            sodium: 7.0
        )
    )
    .padding()
}

