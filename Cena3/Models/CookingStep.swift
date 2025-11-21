//
//  CookingStep.swift
//  Cena3
//
//  Created by Sayaka Sasaki on 2025/11/21.
//

import Foundation

struct CookingStep: Identifiable, Codable, Equatable {
    let id: UUID
    var stepNumber: Int // 手順番号
    var description: String // 手順の説明
    var timerDuration: Int? // タイマー時間（秒、オプション）
    var imageURL: String? // 手順画像（オプション）
    
    init(
        id: UUID = UUID(),
        stepNumber: Int,
        description: String,
        timerDuration: Int? = nil,
        imageURL: String? = nil
    ) {
        self.id = id
        self.stepNumber = stepNumber
        self.description = description
        self.timerDuration = timerDuration
        self.imageURL = imageURL
    }
}

