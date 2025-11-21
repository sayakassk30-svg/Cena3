//
//  SearchFiltersView.swift
//  Cena3
//
//  Created by Sayaka Sasaki on 2025/11/21.
//

import SwiftUI

struct SearchFiltersView: View {
    @Binding var selectedCookingTime: Int?
    @Binding var selectedGenres: Set<RecipeGenre>
    @Binding var selectedMoods: Set<RecipeMood>
    @Binding var searchText: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // テキスト検索
            TextField("食材名で検索", text: $searchText)
                .textFieldStyle(RoundedBorderTextFieldStyle())
            
            // 調理時間フィルター
            VStack(alignment: .leading, spacing: 8) {
                Text("調理時間")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                HStack(spacing: 8) {
                    FilterButton(
                        title: "10分以内",
                        isSelected: selectedCookingTime == 10,
                        action: { selectedCookingTime = selectedCookingTime == 10 ? nil : 10 }
                    )
                    FilterButton(
                        title: "15分以内",
                        isSelected: selectedCookingTime == 15,
                        action: { selectedCookingTime = selectedCookingTime == 15 ? nil : 15 }
                    )
                    FilterButton(
                        title: "20分以内",
                        isSelected: selectedCookingTime == 20,
                        action: { selectedCookingTime = selectedCookingTime == 20 ? nil : 20 }
                    )
                    FilterButton(
                        title: "30分以内",
                        isSelected: selectedCookingTime == 30,
                        action: { selectedCookingTime = selectedCookingTime == 30 ? nil : 30 }
                    )
                }
            }
            
            // ジャンルフィルター
            VStack(alignment: .leading, spacing: 8) {
                Text("ジャンル")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                HStack(spacing: 8) {
                    ForEach(RecipeGenre.allCases, id: \.self) { genre in
                        FilterChip(
                            title: genre.rawValue,
                            isSelected: selectedGenres.contains(genre),
                            action: {
                                if selectedGenres.contains(genre) {
                                    selectedGenres.remove(genre)
                                } else {
                                    selectedGenres.insert(genre)
                                }
                            }
                        )
                    }
                }
            }
            
            // 気分フィルター
            VStack(alignment: .leading, spacing: 8) {
                Text("気分")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                HStack(spacing: 8) {
                    ForEach(RecipeMood.allCases, id: \.self) { mood in
                        FilterChip(
                            title: mood.rawValue,
                            isSelected: selectedMoods.contains(mood),
                            action: {
                                if selectedMoods.contains(mood) {
                                    selectedMoods.remove(mood)
                                } else {
                                    selectedMoods.insert(mood)
                                }
                            }
                        )
                    }
                }
            }
        }
        .padding()
    }
}

struct FilterButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.blue : Color.gray.opacity(0.2))
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(8)
        }
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.green : Color.gray.opacity(0.2))
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(16)
        }
    }
}

#Preview {
    SearchFiltersView(
        selectedCookingTime: .constant(15),
        selectedGenres: .constant([.japanese]),
        selectedMoods: .constant([.light]),
        searchText: .constant("")
    )
}

