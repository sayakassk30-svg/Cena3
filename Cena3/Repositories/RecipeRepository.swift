//
//  RecipeRepository.swift
//  Cena3
//
//  Created by Sayaka Sasaki on 2025/11/21.
//

import Foundation

protocol RecipeRepositoryProtocol {
    func getAllRecipes() -> [Recipe]
    func getRecipe(by id: UUID) -> Recipe?
    func saveRecipe(_ recipe: Recipe)
    func deleteRecipe(_ recipe: Recipe)
    func searchRecipes(
        ingredients: [String]?,
        cookingTime: Int?,
        genres: [RecipeGenre]?,
        moods: [RecipeMood]?
    ) -> [Recipe]
}

class RecipeRepository: RecipeRepositoryProtocol {
    private var recipes: [Recipe] = []
    
    init() {
        // 初期データを読み込む（将来的にCoreData/SQLiteから読み込む）
        loadInitialData()
    }
    
    func getAllRecipes() -> [Recipe] {
        return recipes
    }
    
    func getRecipe(by id: UUID) -> Recipe? {
        return recipes.first { $0.id == id }
    }
    
    func saveRecipe(_ recipe: Recipe) {
        if let index = recipes.firstIndex(where: { $0.id == recipe.id }) {
            var updatedRecipe = recipe
            updatedRecipe.updatedAt = Date()
            recipes[index] = updatedRecipe
        } else {
            recipes.append(recipe)
        }
        // 将来的にCoreData/SQLiteに保存
    }
    
    func deleteRecipe(_ recipe: Recipe) {
        recipes.removeAll { $0.id == recipe.id }
        // 将来的にCoreData/SQLiteから削除
    }
    
    func searchRecipes(
        ingredients: [String]? = nil,
        cookingTime: Int? = nil,
        genres: [RecipeGenre]? = nil,
        moods: [RecipeMood]? = nil
    ) -> [Recipe] {
        var filteredRecipes = recipes
        
        // 食材でフィルタリング
        if let ingredients = ingredients, !ingredients.isEmpty {
            filteredRecipes = filteredRecipes.filter { recipe in
                ingredients.allSatisfy { ingredientName in
                    recipe.ingredients.contains { $0.name.localizedCaseInsensitiveContains(ingredientName) }
                }
            }
        }
        
        // 調理時間でフィルタリング
        if let cookingTime = cookingTime {
            filteredRecipes = filteredRecipes.filter { $0.cookingTime <= cookingTime }
        }
        
        // ジャンルでフィルタリング
        if let genres = genres, !genres.isEmpty {
            filteredRecipes = filteredRecipes.filter { genres.contains($0.genre) }
        }
        
        // 気分でフィルタリング
        if let moods = moods, !moods.isEmpty {
            filteredRecipes = filteredRecipes.filter { recipe in
                guard let recipeMood = recipe.mood else { return false }
                return moods.contains(recipeMood)
            }
        }
        
        return filteredRecipes
    }
    
    private func loadInitialData() {
        // 将来的にCoreData/SQLiteから読み込む
        // テスト用のサンプルデータを追加
        let sampleRecipes = createSampleRecipes()
        recipes = sampleRecipes
    }
    
    private func createSampleRecipes() -> [Recipe] {
        let calculator = NutritionCalculator()
        
        // 親子丼
        let oyakodonIngredients = [
            Ingredient(name: "鶏もも肉", amount: 200, unit: "g", foodId: "001"),
            Ingredient(name: "玉ねぎ", amount: 100, unit: "g", foodId: "009"),
            Ingredient(name: "卵", amount: 2, unit: "個", foodId: "006"),
            Ingredient(name: "しょうゆ", amount: 2, unit: "大さじ", foodId: "031"),
            Ingredient(name: "みりん", amount: 1, unit: "大さじ", foodId: "061"),
            Ingredient(name: "白米", amount: 200, unit: "g", foodId: "007")
        ]
        let oyakodonNutrition = calculator.calculateNutrition(ingredients: oyakodonIngredients)
        let oyakodon = Recipe(
            title: "親子丼",
            description: "鶏肉と卵を使った定番の丼物",
            cookingTime: 15,
            genre: .japanese,
            mood: .light,
            ingredients: oyakodonIngredients,
            steps: [
                CookingStep(stepNumber: 1, description: "鶏もも肉を一口大に切る"),
                CookingStep(stepNumber: 2, description: "玉ねぎを薄切りにする"),
                CookingStep(stepNumber: 3, description: "フライパンで鶏肉を炒める", timerDuration: 300),
                CookingStep(stepNumber: 4, description: "調味料を加えて煮る", timerDuration: 180),
                CookingStep(stepNumber: 5, description: "卵を流し入れて半熟にする")
            ],
            nutrition: oyakodonNutrition
        )
        
        // ハンバーグ
        let hamburgerIngredients = [
            Ingredient(name: "牛もも肉", amount: 200, unit: "g", foodId: "005"),
            Ingredient(name: "玉ねぎ", amount: 100, unit: "g", foodId: "009"),
            Ingredient(name: "パン", amount: 50, unit: "g", foodId: "035"),
            Ingredient(name: "卵", amount: 1, unit: "個", foodId: "006"),
            Ingredient(name: "サラダ油", amount: 1, unit: "大さじ", foodId: "030")
        ]
        let hamburgerNutrition = calculator.calculateNutrition(ingredients: hamburgerIngredients)
        let hamburger = Recipe(
            title: "ハンバーグ",
            description: "ジューシーなハンバーグ",
            cookingTime: 30,
            genre: .western,
            mood: .rich,
            ingredients: hamburgerIngredients,
            steps: [
                CookingStep(stepNumber: 1, description: "玉ねぎをみじん切りにして炒める"),
                CookingStep(stepNumber: 2, description: "ひき肉と玉ねぎ、パン粉、卵を混ぜる"),
                CookingStep(stepNumber: 3, description: "形を作ってフライパンで焼く", timerDuration: 600),
                CookingStep(stepNumber: 4, description: "裏返してさらに焼く", timerDuration: 300)
            ],
            nutrition: hamburgerNutrition
        )
        
        // 麻婆豆腐
        let mabodofuIngredients = [
            Ingredient(name: "豆腐", amount: 300, unit: "g", foodId: "019"),
            Ingredient(name: "豚バラ肉", amount: 100, unit: "g", foodId: "003"),
            Ingredient(name: "にんにく", amount: 10, unit: "g", foodId: "053"),
            Ingredient(name: "しょうが", amount: 10, unit: "g", foodId: "054"),
            Ingredient(name: "トウガラシ", amount: 5, unit: "g", foodId: "069"),
            Ingredient(name: "しょうゆ", amount: 1, unit: "大さじ", foodId: "031")
        ]
        let mabodofuNutrition = calculator.calculateNutrition(ingredients: mabodofuIngredients)
        let mabodofu = Recipe(
            title: "麻婆豆腐",
            description: "ピリ辛の麻婆豆腐",
            cookingTime: 20,
            genre: .chinese,
            mood: .rich,
            ingredients: mabodofuIngredients,
            steps: [
                CookingStep(stepNumber: 1, description: "豆腐を一口大に切る"),
                CookingStep(stepNumber: 2, description: "豚バラ肉を炒める", timerDuration: 180),
                CookingStep(stepNumber: 3, description: "にんにく、しょうが、トウガラシを加える"),
                CookingStep(stepNumber: 4, description: "豆腐を加えて煮る", timerDuration: 300)
            ],
            nutrition: mabodofuNutrition
        )
        
        // サラダ
        let saladIngredients = [
            Ingredient(name: "レタス", amount: 100, unit: "g", foodId: "044"),
            Ingredient(name: "トマト", amount: 100, unit: "g", foodId: "012"),
            Ingredient(name: "きゅうり", amount: 50, unit: "g", foodId: "013"),
            Ingredient(name: "オリーブオイル", amount: 1, unit: "大さじ", foodId: "065"),
            Ingredient(name: "酢", amount: 1, unit: "大さじ", foodId: "063")
        ]
        let saladNutrition = calculator.calculateNutrition(ingredients: saladIngredients)
        let salad = Recipe(
            title: "サラダ",
            description: "さっぱりとしたサラダ",
            cookingTime: 10,
            genre: .western,
            mood: .healthy,
            ingredients: saladIngredients,
            steps: [
                CookingStep(stepNumber: 1, description: "レタスをちぎる"),
                CookingStep(stepNumber: 2, description: "トマトときゅうりを切る"),
                CookingStep(stepNumber: 3, description: "ドレッシングを作る"),
                CookingStep(stepNumber: 4, description: "すべてを混ぜる")
            ],
            nutrition: saladNutrition
        )
        
        return [oyakodon, hamburger, mabodofu, salad]
    }
}

