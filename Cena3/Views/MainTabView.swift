//
//  MainTabView.swift
//  Cena3
//
//  Created by Sayaka Sasaki on 2025/11/21.
//

import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("ホーム", systemImage: "house.fill")
                }
            
            RecipeSearchView()
                .tabItem {
                    Label("検索", systemImage: "magnifyingglass")
                }
            
            NutritionRecordView()
                .tabItem {
                    Label("記録", systemImage: "chart.bar.fill")
                }
        }
    }
}

#Preview {
    MainTabView()
}

