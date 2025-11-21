//
//  NutritionChartView.swift
//  Cena3
//
//  Created by Sayaka Sasaki on 2025/11/21.
//

import SwiftUI
import Charts

struct NutritionChartView: View {
    let nutrition: NutritionInfo
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("栄養バランス")
                .font(.headline)
            
            // PFCバランスの円グラフ
            Chart {
                SectorMark(
                    angle: .value("タンパク質", nutrition.protein * 4),
                    innerRadius: .ratio(0.5),
                    angularInset: 2
                )
                .foregroundStyle(Color.blue)
                .annotation(position: .overlay) {
                    Text("P")
                        .font(.caption2)
                        .foregroundColor(.white)
                }
                
                SectorMark(
                    angle: .value("脂質", nutrition.fat * 9),
                    innerRadius: .ratio(0.5),
                    angularInset: 2
                )
                .foregroundStyle(Color.orange)
                .annotation(position: .overlay) {
                    Text("F")
                        .font(.caption2)
                        .foregroundColor(.white)
                }
                
                SectorMark(
                    angle: .value("炭水化物", nutrition.carbohydrate * 4),
                    innerRadius: .ratio(0.5),
                    angularInset: 2
                )
                .foregroundStyle(Color.green)
                .annotation(position: .overlay) {
                    Text("C")
                        .font(.caption2)
                        .foregroundColor(.white)
                }
            }
            .frame(height: 200)
            
            // 凡例
            HStack(spacing: 20) {
                LegendItem(color: .blue, label: "タンパク質")
                LegendItem(color: .orange, label: "脂質")
                LegendItem(color: .green, label: "炭水化物")
            }
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }
}

struct LegendItem: View {
    let color: Color
    let label: String
    
    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(color)
                .frame(width: 12, height: 12)
            Text(label)
                .font(.caption)
        }
    }
}

struct NutritionBarChartView: View {
    let nutrition: NutritionInfo
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("栄養素")
                .font(.headline)
            
            VStack(spacing: 12) {
                NutritionBarRow(
                    label: "カロリー",
                    value: nutrition.calories,
                    maxValue: 2000,
                    unit: "kcal",
                    color: .red
                )
                
                NutritionBarRow(
                    label: "タンパク質",
                    value: nutrition.protein,
                    maxValue: 60,
                    unit: "g",
                    color: .blue
                )
                
                NutritionBarRow(
                    label: "脂質",
                    value: nutrition.fat,
                    maxValue: 55,
                    unit: "g",
                    color: .orange
                )
                
                NutritionBarRow(
                    label: "炭水化物",
                    value: nutrition.carbohydrate,
                    maxValue: 250,
                    unit: "g",
                    color: .green
                )
                
                NutritionBarRow(
                    label: "食塩相当量",
                    value: nutrition.sodium,
                    maxValue: 6,
                    unit: "g",
                    color: .purple
                )
            }
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }
}

struct NutritionBarRow: View {
    let label: String
    let value: Double
    let maxValue: Double
    let unit: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(label)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Spacer()
                Text("\(String(format: "%.1f", value))\(unit)")
                    .font(.subheadline)
                    .fontWeight(.semibold)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 8)
                        .cornerRadius(4)
                    
                    Rectangle()
                        .fill(color)
                        .frame(
                            width: min(geometry.size.width, geometry.size.width * CGFloat(value / maxValue)),
                            height: 8
                        )
                        .cornerRadius(4)
                }
            }
            .frame(height: 8)
        }
    }
}

#Preview {
    VStack {
        NutritionChartView(
            nutrition: NutritionInfo(
                calories: 1500,
                protein: 45.0,
                fat: 40.0,
                carbohydrate: 200.0,
                sodium: 5.0
            )
        )
        
        NutritionBarChartView(
            nutrition: NutritionInfo(
                calories: 1500,
                protein: 45.0,
                fat: 40.0,
                carbohydrate: 200.0,
                sodium: 5.0
            )
        )
    }
    .padding()
}

