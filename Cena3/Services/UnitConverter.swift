//
//  UnitConverter.swift
//  Cena3
//
//  Created by Sayaka Sasaki on 2025/11/21.
//

import Foundation

protocol UnitConverterProtocol {
    func convertToGrams(amount: Double, unit: String) -> Double
    func convertToGrams(amount: Double, unit: String, ingredient: String?) -> Double
    func convertTablespoonToGrams(amount: Double, ingredient: String) -> Double
    func convertTeaspoonToGrams(amount: Double, ingredient: String) -> Double
    func convertPieceToGrams(amount: Double, ingredient: String) -> Double
}

class UnitConverter: UnitConverterProtocol {
    // 基本的な単位変換テーブル
    private let unitConversionTable: [String: Double] = [
        "g": 1.0,
        "グラム": 1.0,
        "kg": 1000.0,
        "キログラム": 1000.0,
        "ml": 1.0, // 水の密度を仮定（1ml = 1g）
        "ミリリットル": 1.0,
        "l": 1000.0,
        "リットル": 1000.0,
        "L": 1000.0,
        "個": 1.0, // 個数はそのままgとして扱う（将来的により正確な変換テーブルが必要）
        "枚": 1.0,
        "本": 1.0,
        "束": 1.0,
        "パック": 1.0,
        "袋": 1.0
    ]
    
    // 大さじ1の重量（g） - 食材によって異なる
    private let tablespoonWeights: [String: Double] = [
        "しょうゆ": 18.0,
        "みそ": 18.0,
        "砂糖": 9.0,
        "小麦粉": 9.0,
        "バター": 12.0,
        "サラダ油": 12.0,
        "ごま油": 12.0,
        "オリーブオイル": 12.0,
        "マヨネーズ": 12.0,
        "ケチャップ": 15.0,
        "みりん": 18.0,
        "酒": 15.0,
        "酢": 15.0,
        "水": 15.0,
        "牛乳": 15.0
    ]
    
    // 小さじ1の重量（g）
    private let teaspoonWeights: [String: Double] = [
        "しょうゆ": 6.0,
        "みそ": 6.0,
        "砂糖": 3.0,
        "小麦粉": 3.0,
        "バター": 4.0,
        "サラダ油": 4.0,
        "ごま油": 4.0,
        "オリーブオイル": 4.0,
        "マヨネーズ": 4.0,
        "ケチャップ": 5.0,
        "みりん": 6.0,
        "酒": 5.0,
        "酢": 5.0,
        "水": 5.0,
        "牛乳": 5.0
    ]
    
    // 個数単位の重量（g） - 食材によって異なる
    private let pieceWeights: [String: Double] = [
        "卵": 50.0,           // 卵1個 = 50g
        "たまご": 50.0,
        "鶏卵": 50.0,
        "玉子": 50.0,
        "トマト": 150.0,      // トマト1個 = 150g（中サイズ）
        "玉ねぎ": 200.0,      // 玉ねぎ1個 = 200g（中サイズ）
        "タマネギ": 200.0,
        "たまねぎ": 200.0,
        "じゃがいも": 150.0,  // じゃがいも1個 = 150g（中サイズ）
        "ジャガイモ": 150.0,
        "にんじん": 100.0,    // にんじん1本 = 100g
        "ニンジン": 100.0,
        "人参": 100.0,
        "きゅうり": 100.0,   // きゅうり1本 = 100g
        "キュウリ": 100.0,
        "なす": 80.0,        // なす1個 = 80g
        "ナス": 80.0,
        "茄子": 80.0,
        "ピーマン": 30.0,    // ピーマン1個 = 30g
        "りんご": 200.0,     // りんご1個 = 200g（中サイズ）
        "リンゴ": 200.0,
        "林檎": 200.0,
        "みかん": 100.0,     // みかん1個 = 100g
        "ミカン": 100.0,
        "バナナ": 100.0,     // バナナ1本 = 100g
        "いちご": 15.0,      // いちご1個 = 15g
        "イチゴ": 15.0,
        "苺": 15.0
    ]
    
    func convertToGrams(amount: Double, unit: String) -> Double {
        return convertToGrams(amount: amount, unit: unit, ingredient: nil)
    }
    
    func convertToGrams(amount: Double, unit: String, ingredient: String?) -> Double {
        let lowerUnit = unit.lowercased()
        
        // 大さじ・小さじの処理
        if lowerUnit.contains("大さじ") || lowerUnit.contains("大匙") {
            if let ingredient = ingredient {
                return convertTablespoonToGrams(amount: amount, ingredient: ingredient)
            }
            return amount * 15.0 // デフォルト値
        }
        
        if lowerUnit.contains("小さじ") || lowerUnit.contains("小匙") {
            if let ingredient = ingredient {
                return convertTeaspoonToGrams(amount: amount, ingredient: ingredient)
            }
            return amount * 5.0 // デフォルト値
        }
        
        // 「個」「枚」「本」などの個数単位の処理
        if lowerUnit == "個" || lowerUnit == "枚" || lowerUnit == "本" {
            if let ingredient = ingredient {
                return convertPieceToGrams(amount: amount, ingredient: ingredient)
            }
            // 食材名がない場合はデフォルト値
            return amount * 50.0
        }
        
        // 通常の単位変換
        if let conversionFactor = unitConversionTable[lowerUnit] {
            return amount * conversionFactor
        }
        
        // 不明な単位はそのままgとして扱う
        return amount
    }
    
    func convertTablespoonToGrams(amount: Double, ingredient: String) -> Double {
        let lowerIngredient = ingredient.lowercased()
        
        // 食材名から重量を検索
        for (key, weight) in tablespoonWeights {
            if lowerIngredient.contains(key.lowercased()) {
                return amount * weight
            }
        }
        
        // 見つからない場合はデフォルト値（15g）
        return amount * 15.0
    }
    
    func convertTeaspoonToGrams(amount: Double, ingredient: String) -> Double {
        let lowerIngredient = ingredient.lowercased()
        
        // 食材名から重量を検索
        for (key, weight) in teaspoonWeights {
            if lowerIngredient.contains(key.lowercased()) {
                return amount * weight
            }
        }
        
        // 見つからない場合はデフォルト値（5g）
        return amount * 5.0
    }
    
    func convertPieceToGrams(amount: Double, ingredient: String) -> Double {
        let lowerIngredient = ingredient.lowercased()
        
        // 食材名から重量を検索
        for (key, weight) in pieceWeights {
            if lowerIngredient.contains(key.lowercased()) {
                return amount * weight
            }
        }
        
        // 見つからない場合はデフォルト値（50g - 一般的な食材の平均）
        return amount * 50.0
    }
}

