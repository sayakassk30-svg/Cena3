//
//  HomeView.swift
//  Cena3
//
//  Created by Sayaka Sasaki on 2025/11/21.
//

import SwiftUI
import Combine

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    @State private var showMealSuggestion: Bool = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // ヘッダー
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("献立 きゅん")
                                .font(.custom("Mamelon", size: 25)) // 実際のフォントファイル名を使用
                                .foregroundColor(Color(red: 0.9, green: 0.4, blue: 0.6)) // ダスティピンク
                              
                            Text(formatDate(Date()))
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        Spacer()

                    }
                    .padding(.horizontal)
                    
                    // 栄養サマリー
                    if let dailyNutrition = viewModel.dailyNutrition {
                        NavigationLink(destination: NutritionRecordView()) {
                            NutritionSummaryView(nutrition: dailyNutrition.totalNutrition)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .padding(.horizontal)
                    }
                    
                    // 今日の献立おまかせボタン
                    Button(action: {
                        showMealSuggestion = true
                    }) {
                        VStack(spacing: 12) {
                            Image(systemName: "sparkles")
                                .font(.system(size: 40))
                                .foregroundColor(.white)
                            Text("今日の献立おまかせ")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                            Text("タップして提案を受け取る")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.9))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 40)
                        .background(
                            LinearGradient(
                                colors: [Color.yellow, Color.purple.opacity(0.6)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .cornerRadius(20)
                        .shadow(color: Color.green.opacity(0.3), radius: 10, x: 0, y: 5)
                    }
                    .padding(.horizontal)
                    
                    // レシピ検索ショートカット
                    VStack(alignment: .leading, spacing: 12) {
                        Text("クイック検索")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        HStack(spacing: 12) {
                            NavigationLink(destination: RecipeSearchView()) {
                                QuickSearchCard(
                                    title: "食材検索",
                                    icon: "magnifyingglass",
                                    color: .blue
                                ) {}
                            }
                            .buttonStyle(PlainButtonStyle())
                            
                            NavigationLink(destination: RecipeSearchView()) {
                                QuickSearchCard(
                                    title: "時短検索",
                                    icon: "clock",
                                    color: .orange
                                ) {}
                            }
                            .buttonStyle(PlainButtonStyle())
                            
                            NavigationLink(destination: RecipeSearchView()) {
                                QuickSearchCard(
                                    title: "気分検索",
                                    icon: "heart",
                                    color: .pink
                                ) {}
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                        .padding(.horizontal)
                    }
                    
                    // 最近のレシピ
                    VStack(alignment: .leading, spacing: 12) {
                        Text("最近閲覧したレシピ")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        if !viewModel.recentRecipes.isEmpty {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 16) {
                                    ForEach(viewModel.recentRecipes.prefix(3)) { recipe in
                                        NavigationLink(destination: RecipeDetailView(recipe: recipe)) {
                                            RecentRecipeCard(recipe: recipe)
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                    }
                                }
                                .padding(.horizontal)
                            }
                        } else {
                            Text("最近みたレシピはありません")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal)
                                .padding(.vertical, 8)
                        }
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showMealSuggestion) {
                MealSuggestionView()
            }
            .onAppear {
                viewModel.loadData()
            }
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M月d日 (E)"
        formatter.locale = Locale(identifier: "ja_JP")
        return formatter.string(from: date)
    }
}

struct NutritionSummaryView: View {
    let nutrition: NutritionInfo
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("今日の栄養")
                .font(.headline)
            
            HStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(Int(nutrition.calories))")
                        .font(.title2)
                        .fontWeight(.bold)
                    Text("kcal")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Divider()
                    .frame(height: 40)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(String(format: "%.1f", nutrition.protein))g")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    Text("タンパク質")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(String(format: "%.1f", nutrition.fat))g")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    Text("脂質")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(String(format: "%.1f", nutrition.carbohydrate))g")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    Text("炭水化物")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }
}

struct QuickSearchCard: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                Text(title)
                    .font(.caption)
                    .foregroundColor(.primary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .background(Color.gray.opacity(0.1))
            .cornerRadius(12)
        }
    }
}

struct RecentRecipeCard: View {
    let recipe: Recipe
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Rectangle()
                .fill(Color.gray.opacity(0.3))
                .frame(width: 120, height: 80)
                .cornerRadius(8)
                .overlay(
                    Image(systemName: "photo")
                        .font(.system(size: 30))
                        .foregroundColor(.gray)
                )
            
            Text(recipe.title)
                .font(.caption)
                .lineLimit(2)
                .foregroundColor(.primary)
        }
        .frame(width: 120)
    }
}

class HomeViewModel: ObservableObject {
    @Published var dailyNutrition: DailyNutrition?
    @Published var recentRecipes: [Recipe] = []
    
    private let nutritionRepository: NutritionRepositoryProtocol
    private let recipeRepository: RecipeRepositoryProtocol
    private let userPreferencesRepository: UserPreferencesRepositoryProtocol
    
    init(
        nutritionRepository: NutritionRepositoryProtocol = NutritionRepository(),
        recipeRepository: RecipeRepositoryProtocol = RecipeRepository(),
        userPreferencesRepository: UserPreferencesRepositoryProtocol = UserPreferencesRepository()
    ) {
        self.nutritionRepository = nutritionRepository
        self.recipeRepository = recipeRepository
        self.userPreferencesRepository = userPreferencesRepository
    }
    
    func loadData() {
        // 今日の栄養記録を取得（データが存在しない場合は空のDailyNutritionを作成）
        let today = Date()
        dailyNutrition = nutritionRepository.getDailyNutrition(for: today) ?? DailyNutrition(date: today)
        
        // 最近のレシピを取得（お気に入りから）
        let preferences = userPreferencesRepository.getPreferences()
        recentRecipes = preferences.favoriteRecipes.compactMap { recipeId in
            recipeRepository.getRecipe(by: recipeId)
        }
    }
}

#Preview {
    HomeView()
}

