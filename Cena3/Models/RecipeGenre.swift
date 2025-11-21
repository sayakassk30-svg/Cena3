//
//  RecipeGenre.swift
//  Cena3
//
//  Created by Sayaka Sasaki on 2025/11/21.
//

import Foundation

enum RecipeGenre: String, CaseIterable, Codable {
    case japanese = "和"
    case western = "洋"
    case chinese = "中"
    case other = "その他"
}

