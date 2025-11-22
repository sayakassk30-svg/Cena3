//
//  CookingModeView.swift
//  Cena3
//
//  Created by Sayaka Sasaki on 2025/11/21.
//

import SwiftUI

struct CookingModeView: View {
    let recipe: Recipe
    @Environment(\.dismiss) var dismiss
    @State private var currentStepIndex: Int = 0
    @State private var showCompletionAlert: Bool = false
    
    private let nutritionRepository = NutritionRepository.shared
    
    var currentStep: CookingStep? {
        guard currentStepIndex < recipe.steps.count else { return nil }
        return recipe.steps[currentStepIndex]
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // 料理名表示（常に上部に表示）
                        HStack {
                            Text(recipe.title)
                                .font(.title2)
                                .fontWeight(.bold)
                                .padding(.horizontal)
                                .padding(.vertical, 12)
                        }
                        .frame(maxWidth: .infinity)
                        .background(Color(.systemBackground))
            
            // 進捗インジケータ
            HStack {
                Button("一覧に戻る") {
                    dismiss()
                }
                .padding()
                
                Spacer()
                
                Text("\(currentStepIndex + 1) / \(recipe.steps.count)")
                    .font(.headline)
                    .padding()
                
                Spacer()
                
                // スペーサー
                Color.clear
                    .frame(width: 60)
            }
            .background(Color(.systemBackground))
            
            // 進捗バー
            GeometryReader { geometry in
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(height: 4)
                    .overlay(
                        Rectangle()
                            .fill(Color.brown)
                            .frame(width: geometry.size.width * CGFloat(currentStepIndex + 1) / CGFloat(recipe.steps.count))
                        , alignment: .leading
                    )
            }
            .frame(height: 4)
            
            // 手順表示
            ScrollView {
                VStack(spacing: 24) {
                    if let step = currentStep {
                        // 手順画像（プレースホルダー）
                        if step.imageURL != nil {
                            Rectangle()
                                .fill(Color.gray.opacity(0.3))
                                .frame(height: 200)
                                .cornerRadius(12)
                                .overlay(
                                    Image(systemName: "photo")
                                        .font(.system(size: 40))
                                        .foregroundColor(.gray)
                                )
                        }
                        
                        // 手順説明
                        Text(step.description)
                            .font(.title2)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(12)
                        
                        // タイマー
                        if let timerDuration = step.timerDuration {
                            CookingTimerView(duration: timerDuration)
                                .id("\(currentStepIndex)-\(timerDuration)")
                        }
                    }
                }
                .padding()
            }
            
            // ナビゲーションボタン
            HStack(spacing: 20) {
                Button(action: {
                    if currentStepIndex > 0 {
                        currentStepIndex -= 1
                    }
                }) {
                    HStack {
                        Image(systemName: "chevron.left")
                        Text("前へ")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(currentStepIndex > 0 ? Color.brown.opacity(0.5) : Color.gray.opacity(0.3))
                    .foregroundColor(currentStepIndex > 0 ? .white : .gray)
                    .cornerRadius(12)
                }
                .disabled(currentStepIndex == 0)
                
                Button(action: {
                    if currentStepIndex < recipe.steps.count - 1 {
                        currentStepIndex += 1
                    } else {
                        // 最後のステップ - 調理完了
                        showCompletionAlert = true
                    }
                }) {
                    HStack {
                        Text(currentStepIndex < recipe.steps.count - 1 ? "次へ" : "完了")
                        Image(systemName: "chevron.right")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.brown.opacity(0.9))
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
            }
            .padding()
            .background(Color(.systemBackground))
        }
        .navigationBarHidden(true)
        .alert("調理完了!", isPresented: $showCompletionAlert) {
            Button("記録に追加") {
                addToNutritionRecord()
                dismiss()
            }
            Button("スキップ") {
                dismiss()
            }
        } message: {
            Text("このレシピを栄養記録に追加しますか？")
        }
    }
    
    private func addToNutritionRecord() {
        guard let nutrition = recipe.nutrition else { return }
        
        let today = Date()
        var dailyNutrition = nutritionRepository.getDailyNutrition(for: today) ?? DailyNutrition(date: today)
        
        // 夕食として追加（簡易実装）
        dailyNutrition.dinner = nutrition
        
        nutritionRepository.saveDailyNutrition(dailyNutrition)
    }
}

#Preview {
    CookingModeView(
        recipe: Recipe(
            title: "親子丼",
            cookingTime: 15,
            genre: .japanese,
            steps: [
                CookingStep(stepNumber: 1, description: "鶏もも肉を一口大に切る", timerDuration: nil),
                CookingStep(stepNumber: 2, description: "玉ねぎを薄切りにする", timerDuration: nil),
                CookingStep(stepNumber: 3, description: "フライパンで鶏肉を炒める", timerDuration: 300),
                CookingStep(stepNumber: 4, description: "調味料を加えて煮る", timerDuration: 180)
            ]
        )
    )
}

