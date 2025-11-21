//
//  NutritionRecordView.swift
//  Cena3
//
//  Created by Sayaka Sasaki on 2025/11/21.
//

import SwiftUI
import Combine

struct NutritionRecordView: View {
    @StateObject private var viewModel = NutritionRecordViewModel()
    @State private var selectedDate: Date = Date()
    @State private var selectedPeriod: PeriodType = .day
    
    enum PeriodType: String, CaseIterable {
        case day = "日"
        case week = "週"
        case month = "月"
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // 期間選択
                    Picker("期間", selection: $selectedPeriod) {
                        ForEach(PeriodType.allCases, id: \.self) { period in
                            Text(period.rawValue).tag(period)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .padding(.horizontal)
                    .onChange(of: selectedPeriod) { oldValue, newValue in
                        viewModel.loadData(period: newValue, date: selectedDate)
                    }
                    
                    // 日付選択（日表示の場合）
                    if selectedPeriod == .day {
                        DatePicker("日付", selection: $selectedDate, displayedComponents: .date)
                            .datePickerStyle(.compact)
                            .padding(.horizontal)
                            .onChange(of: selectedDate) { oldValue, newValue in
                                viewModel.loadData(period: selectedPeriod, date: newValue)
                            }
                    }
                    
                    // 栄養表示
                    if selectedPeriod == .day {
                        DailyNutritionView(
                            dailyNutrition: viewModel.dailyNutrition,
                            selectedDate: selectedDate
                        )
                    } else if selectedPeriod == .week {
                        WeeklyNutritionView(
                            weeklyNutritions: viewModel.weeklyNutritions
                        )
                    } else {
                        MonthlyNutritionView(
                            monthlyNutritions: viewModel.monthlyNutritions
                        )
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("栄養記録")
            .onAppear {
                viewModel.loadData(period: selectedPeriod, date: selectedDate)
            }
        }
    }
}

struct DailyNutritionView: View {
    let dailyNutrition: DailyNutrition?
    let selectedDate: Date
    
    var body: some View {
        VStack(spacing: 20) {
            if let nutrition = dailyNutrition {
                // 栄養サマリーグラフ
                NutritionBarChartView(nutrition: nutrition.totalNutrition)
                    .padding(.horizontal)
                
                // 栄養の偏りコメント
                NutritionCommentView(nutrition: nutrition.totalNutrition)
                    .padding(.horizontal)
                
                // 食事別表示
                VStack(alignment: .leading, spacing: 16) {
                    Text("食事別")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    if let breakfast = nutrition.breakfast {
                        MealSectionView(
                            title: "朝食",
                            nutrition: breakfast
                        )
                    }
                    
                    if let lunch = nutrition.lunch {
                        MealSectionView(
                            title: "昼食",
                            nutrition: lunch
                        )
                    }
                    
                    if let dinner = nutrition.dinner {
                        MealSectionView(
                            title: "夕食",
                            nutrition: dinner
                        )
                    }
                    
                    if !nutrition.snacks.isEmpty {
                        ForEach(nutrition.snacks.indices, id: \.self) { index in
                            MealSectionView(
                                title: "間食 \(index + 1)",
                                nutrition: nutrition.snacks[index]
                            )
                        }
                    }
                }
            } else {
                VStack(spacing: 16) {
                    Image(systemName: "chart.bar")
                        .font(.system(size: 50))
                        .foregroundColor(.gray)
                    Text("この日の記録はありません")
                        .foregroundColor(.secondary)
                }
                .padding()
            }
        }
    }
}

struct MealSectionView: View {
    let title: String
    let nutrition: NutritionInfo
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.semibold)
                .padding(.horizontal)
            
            HStack {
                Text("\(Int(nutrition.calories))kcal")
                    .font(.headline)
                Spacer()
                Text("P:\(String(format: "%.1f", nutrition.protein))g F:\(String(format: "%.1f", nutrition.fat))g C:\(String(format: "%.1f", nutrition.carbohydrate))g")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal)
        }
        .padding(.vertical, 8)
        .background(Color.gray.opacity(0.05))
    }
}

struct WeeklyNutritionView: View {
    let weeklyNutritions: [DailyNutrition]
    
    var body: some View {
        VStack(spacing: 20) {
            if !weeklyNutritions.isEmpty {
                // 週間平均
                let averageNutrition = calculateAverage(nutritions: weeklyNutritions)
                NutritionBarChartView(nutrition: averageNutrition)
                    .padding(.horizontal)
                
                // 日別リスト
                VStack(alignment: .leading, spacing: 12) {
                    Text("日別")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    ForEach(weeklyNutritions) { nutrition in
                        NavigationLink(destination: DailyNutritionDetailView(nutrition: nutrition)) {
                            HStack {
                                Text(formatDate(nutrition.date))
                                    .foregroundColor(.primary)
                                Spacer()
                                Text("\(Int(nutrition.totalNutrition.calories))kcal")
                                    .foregroundColor(.secondary)
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.secondary)
                                    .font(.caption)
                            }
                            .padding()
                            .background(Color.gray.opacity(0.05))
                            .cornerRadius(8)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.horizontal)
            } else {
                VStack(spacing: 16) {
                    Image(systemName: "chart.bar")
                        .font(.system(size: 50))
                        .foregroundColor(.gray)
                    Text("この週の記録はありません")
                        .foregroundColor(.secondary)
                }
                .padding()
            }
        }
    }
    
    private func calculateAverage(nutritions: [DailyNutrition]) -> NutritionInfo {
        guard !nutritions.isEmpty else {
            return NutritionInfo()
        }
        
        let total = nutritions.reduce(NutritionInfo()) { $0 + $1.totalNutrition }
        let count = Double(nutritions.count)
        
        return NutritionInfo(
            calories: total.calories / count,
            protein: total.protein / count,
            fat: total.fat / count,
            carbohydrate: total.carbohydrate / count,
            sodium: total.sodium / count
        )
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M/d (E)"
        formatter.locale = Locale(identifier: "ja_JP")
        return formatter.string(from: date)
    }
}

struct MonthlyNutritionView: View {
    let monthlyNutritions: [DailyNutrition]
    
    var body: some View {
        VStack(spacing: 20) {
            if !monthlyNutritions.isEmpty {
                // 月間平均
                let averageNutrition = calculateAverage(nutritions: monthlyNutritions)
                NutritionBarChartView(nutrition: averageNutrition)
                    .padding(.horizontal)
                
                Text("月間の詳細表示は今後実装予定です")
                    .foregroundColor(.secondary)
                    .padding()
            } else {
                VStack(spacing: 16) {
                    Image(systemName: "chart.bar")
                        .font(.system(size: 50))
                        .foregroundColor(.gray)
                    Text("この月の記録はありません")
                        .foregroundColor(.secondary)
                }
                .padding()
            }
        }
    }
    
    private func calculateAverage(nutritions: [DailyNutrition]) -> NutritionInfo {
        guard !nutritions.isEmpty else {
            return NutritionInfo()
        }
        
        let total = nutritions.reduce(NutritionInfo()) { $0 + $1.totalNutrition }
        let count = Double(nutritions.count)
        
        return NutritionInfo(
            calories: total.calories / count,
            protein: total.protein / count,
            fat: total.fat / count,
            carbohydrate: total.carbohydrate / count,
            sodium: total.sodium / count
        )
    }
}

struct DailyNutritionDetailView: View {
    let nutrition: DailyNutrition
    
    var body: some View {
        ScrollView {
            DailyNutritionView(
                dailyNutrition: nutrition,
                selectedDate: nutrition.date
            )
        }
        .navigationTitle(formatDate(nutrition.date))
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M月d日"
        formatter.locale = Locale(identifier: "ja_JP")
        return formatter.string(from: date)
    }
}

class NutritionRecordViewModel: ObservableObject {
    @Published var dailyNutrition: DailyNutrition?
    @Published var weeklyNutritions: [DailyNutrition] = []
    @Published var monthlyNutritions: [DailyNutrition] = []
    
    private let nutritionRepository: NutritionRepositoryProtocol
    
    init(nutritionRepository: NutritionRepositoryProtocol = NutritionRepository.shared) {
        self.nutritionRepository = nutritionRepository
    }
    
    func loadData(period: NutritionRecordView.PeriodType, date: Date) {
        switch period {
        case .day:
            dailyNutrition = nutritionRepository.getDailyNutrition(for: date)
        case .week:
            let calendar = Calendar.current
            let startOfWeek = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)) ?? date
            weeklyNutritions = nutritionRepository.getWeeklyNutrition(startDate: startOfWeek)
        case .month:
            let calendar = Calendar.current
            let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: date)) ?? date
            monthlyNutritions = nutritionRepository.getMonthlyNutrition(startDate: startOfMonth)
        }
    }
}

#Preview {
    NutritionRecordView()
}

