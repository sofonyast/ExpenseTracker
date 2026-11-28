//
//  ChartView.swift
//  Expense Tracker
//
//  Created by Sofonyas Tilahun on 5/11/26.
//

import Foundation
import SwiftUI
import Charts

struct ChartView: View {
    @EnvironmentObject var store: FinanceStore

    private struct DaySpend: Identifiable {
        let day: Date
        let amount: Double
        var id: Date { day }
    }

    /// Spending per day for the last 14 days, including days with no spending.
    private var dailySpending: [DaySpend] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        return (0..<14).reversed().compactMap { offset in
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { return nil }
            let total = store.transactions
                .filter { $0.type == .expense && calendar.isDate($0.date, inSameDayAs: day) }
                .reduce(0) { $0 + $1.amount }
            return DaySpend(day: day, amount: total)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    if store.transactions.isEmpty {
                        ContentUnavailableView(
                            "No spending yet",
                            systemImage: "chart.bar",
                            description: Text("Add a transaction to see your daily spending")
                        )
                        .padding(.top, 64)
                    } else {
                        spendingChart
                        breakdown
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Charts")
        }
    }

    private var spendingChart: some View {
        let days = dailySpending
        let total = days.reduce(0) { $0 + $1.amount }
        let today = Calendar.current.startOfDay(for: Date())

        return VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Spending, last 14 days")
                    .font(.headline)
                Text("ETB \(birr(total))")
                    .font(.subheadline)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }

            Chart(days) { item in
                BarMark(
                    x: .value("Day", item.day, unit: .day),
                    y: .value("Spent", item.amount)
                )
                .cornerRadius(3)
                .foregroundStyle(item.day == today ? Color.accentColor : Color.primary.opacity(0.18))
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day, count: 3)) { _ in
                    AxisValueLabel(format: .dateTime.day().month(.abbreviated))
                }
            }
            .chartYAxis {
                AxisMarks { _ in
                    AxisGridLine().foregroundStyle(Color.primary.opacity(0.08))
                    AxisValueLabel()
                }
            }
            .frame(height: 220)
        }
        .padding(20)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    private var breakdown: some View {
        VStack(spacing: 0) {
            BreakdownRow(label: "Starting balance", value: store.initialBalance)
            Divider().padding(.leading, 16)
            BreakdownRow(label: "Income", value: store.totalIncome)
            Divider().padding(.leading, 16)
            BreakdownRow(label: "Expenses", value: -store.totalExpenses)
            Divider().padding(.leading, 16)
            BreakdownRow(label: "Balance", value: store.currentBalance, emphasized: true)
        }
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }
}

private struct BreakdownRow: View {
    let label: String
    let value: Double
    var emphasized = false

    var body: some View {
        HStack {
            Text(label)
                .foregroundStyle(emphasized ? .primary : .secondary)
            Spacer()
            Text(birr(value))
                .monospacedDigit()
                .fontWeight(emphasized ? .medium : .regular)
                .foregroundStyle(value < 0 && emphasized ? Color.red : Color.primary)
        }
        .padding(.horizontal, 16)
        .frame(minHeight: 48)
    }
}
