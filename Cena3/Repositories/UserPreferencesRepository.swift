//
//  UserPreferencesRepository.swift
//  Cena3
//
//  Created by Sayaka Sasaki on 2025/11/21.
//

import Foundation

protocol UserPreferencesRepositoryProtocol {
    func getPreferences() -> UserPreferences
    func savePreferences(_ preferences: UserPreferences)
    func addToSearchHistory(_ keyword: String)
    func addFavoriteRecipe(_ recipeId: UUID)
    func removeFavoriteRecipe(_ recipeId: UUID)
}

class UserPreferencesRepository: UserPreferencesRepositoryProtocol {
    private var preferences: UserPreferences = UserPreferences()
    
    init() {
        // 将来的にUserDefaultsまたはCoreData/SQLiteから読み込む
        loadPreferences()
    }
    
    func getPreferences() -> UserPreferences {
        return preferences
    }
    
    func savePreferences(_ preferences: UserPreferences) {
        self.preferences = preferences
        // 将来的にUserDefaultsまたはCoreData/SQLiteに保存
        saveToUserDefaults()
    }
    
    func addToSearchHistory(_ keyword: String) {
        var updatedPreferences = preferences
        // 既に存在する場合は削除してから先頭に追加
        updatedPreferences.searchHistory.removeAll { $0 == keyword }
        updatedPreferences.searchHistory.insert(keyword, at: 0)
        // 最大20件まで保持
        if updatedPreferences.searchHistory.count > 20 {
            updatedPreferences.searchHistory = Array(updatedPreferences.searchHistory.prefix(20))
        }
        savePreferences(updatedPreferences)
    }
    
    func addFavoriteRecipe(_ recipeId: UUID) {
        var updatedPreferences = preferences
        if !updatedPreferences.favoriteRecipes.contains(recipeId) {
            updatedPreferences.favoriteRecipes.append(recipeId)
            savePreferences(updatedPreferences)
        }
    }
    
    func removeFavoriteRecipe(_ recipeId: UUID) {
        var updatedPreferences = preferences
        updatedPreferences.favoriteRecipes.removeAll { $0 == recipeId }
        savePreferences(updatedPreferences)
    }
    
    private func loadPreferences() {
        // UserDefaultsから読み込む
        if let data = UserDefaults.standard.data(forKey: "userPreferences"),
           let decoded = try? JSONDecoder().decode(UserPreferences.self, from: data) {
            preferences = decoded
        }
    }
    
    private func saveToUserDefaults() {
        // UserDefaultsに保存
        if let encoded = try? JSONEncoder().encode(preferences) {
            UserDefaults.standard.set(encoded, forKey: "userPreferences")
        }
    }
}

