//
//  IngredientListView.swift
//  Cena3
//
//  Created by Sayaka Sasaki on 2025/11/21.
//

import SwiftUI

struct IngredientListView: View {
    let ingredients: [Ingredient]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("材料")
                .font(.headline)
                .padding(.horizontal)
            
            ForEach(ingredients) { ingredient in
                HStack {
                    Text(ingredient.name)
                        .foregroundColor(.primary)
                    Spacer()
                    Text("\(Int(ingredient.amount))\(ingredient.unit)")
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal)
                .padding(.vertical, 4)
            }
        }
        .padding(.vertical)
    }
}

#Preview {
    IngredientListView(
        ingredients: [
            Ingredient(name: "鶏もも肉", amount: 200, unit: "g"),
            Ingredient(name: "玉ねぎ", amount: 1, unit: "個"),
            Ingredient(name: "しょうゆ", amount: 2, unit: "大さじ")
        ]
    )
}

