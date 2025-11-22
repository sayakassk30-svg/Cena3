//
//  RecipeCardView.swift
//  Cena3
//
//  Created by Sayaka Sasaki on 2025/11/21.
//

import SwiftUI

struct RecipeCardView: View {
    let recipe: Recipe
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 8) {
                // レシピ画像（プレースホルダー）
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(height: 150)
                    .overlay(
                        //Image(systemName: "photo")
                        Image("oyakodon")
                            .font(.system(size: 40))
                            .foregroundColor(.gray)
                    )
                    .cornerRadius(12)
                
                // レシピ名
                Text(recipe.title)
                    .font(.headline)
                    .foregroundColor(.primary)
                    .lineLimit(2)
                
                // 調理時間と栄養情報
                HStack(spacing: 12) {
                    Label("\(recipe.cookingTime)分", systemImage: "clock")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    if let nutrition = recipe.nutrition {
                        Text("\(Int(nutrition.calories))kcal")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                // ジャンル・気分タグ
                HStack(spacing: 6) {
                    Text(recipe.genre.rawValue)
                        .font(.caption2)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.blue.opacity(0.2))
                        .foregroundColor(.blue)
                        .cornerRadius(4)
                    
                    if let mood = recipe.mood {
                        Text(mood.rawValue)
                            .font(.caption2)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.green.opacity(0.2))
                            .foregroundColor(.green)
                            .cornerRadius(4)
                    }
                }
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    RecipeCardView(
        recipe: Recipe(
            title: "親子丼",
            cookingTime: 15,
            genre: .japanese,
            mood: .light
        ),
        onTap: {}
    )
    .padding()
}

