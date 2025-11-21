//
//  NutritionInfoView.swift
//  Cena3
//
//  Created by Sayaka Sasaki on 2025/11/21.
//

import SwiftUI

struct NutritionInfoView: View {
    let nutrition: NutritionInfo
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("栄養情報")
                .font(.headline)
            
            VStack(spacing: 8) {
                NutritionRow(label: "カロリー", value: "\(Int(nutrition.calories))", unit: "kcal")
                NutritionRow(label: "タンパク質", value: String(format: "%.1f", nutrition.protein), unit: "g")
                NutritionRow(label: "脂質", value: String(format: "%.1f", nutrition.fat), unit: "g")
                NutritionRow(label: "炭水化物", value: String(format: "%.1f", nutrition.carbohydrate), unit: "g")
                NutritionRow(label: "食塩相当量", value: String(format: "%.2f", nutrition.sodium), unit: "g")
            }
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }
}

struct NutritionRow: View {
    let label: String
    let value: String
    let unit: String
    
    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.secondary)
            Spacer()
            Text("\(value)\(unit)")
                .fontWeight(.semibold)
        }
    }
}

#Preview {
    NutritionInfoView(
        nutrition: NutritionInfo(
            calories: 500,
            protein: 25.0,
            fat: 15.0,
            carbohydrate: 60.0,
            sodium: 2.5
        )
    )
    .padding()
}

