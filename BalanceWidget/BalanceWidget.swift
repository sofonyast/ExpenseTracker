import WidgetKit
import SwiftUI

struct WidgetData {
    static func load() -> (balance: Double, expenses: Double) {
        let defaults = UserDefaults(suiteName: "group.com.sofonyas.expensetracker") ?? .standard
        let initialBalance = defaults.double(forKey: "initialBalance")

        var transactions: [WidgetTransaction] = []
        if let data = defaults.data(forKey: "transactions"),
           let decoded = try? JSONDecoder().decode([WidgetTransaction].self, from: data) {
            transactions = decoded
        }

        let income   = transactions.filter { $0.type == "Income"  }.reduce(0) { $0 + $1.amount }
        let expenses = transactions.filter { $0.type == "Expense" }.reduce(0) { $0 + $1.amount }
        let balance  = initialBalance + income - expenses
        return (balance, expenses)
    }
}

struct WidgetTransaction: Codable {
    var amount: Double
    var type: String
}

struct BalanceEntry: TimelineEntry {
    let date: Date
    let balance: Double
    let expenses: Double
}

struct BalanceProvider: TimelineProvider {
    func placeholder(in context: Context) -> BalanceEntry {
        BalanceEntry(date: Date(), balance: 15000, expenses: 3200)
    }

    func getSnapshot(in context: Context, completion: @escaping (BalanceEntry) -> Void) {
        let data = WidgetData.load()
        completion(BalanceEntry(date: Date(), balance: data.balance, expenses: data.expenses))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<BalanceEntry>) -> Void) {
        let data  = WidgetData.load()
        let entry = BalanceEntry(date: Date(), balance: data.balance, expenses: data.expenses)
        completion(Timeline(entries: [entry], policy: .atEnd))
    }
}

struct BalanceWidgetView: View {
    let entry: BalanceEntry

    // Ledger green, the same accent as the app.
    private let accent = Color(red: 0.184, green: 0.420, blue: 0.310)

    private func birr(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(2)))
    }

    var body: some View {
        Link(destination: URL(string: "expensetracker://add")!) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Balance")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("ETB")
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(.secondary)
                    Text(birr(entry.balance))
                        .font(.system(size: 26, weight: .medium))
                        .monospacedDigit()
                        .minimumScaleFactor(0.5)
                        .lineLimit(1)
                }

                Text("Spent \(birr(entry.expenses))")
                    .font(.caption)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)

                Spacer(minLength: 8)

                Label("Add", systemImage: "plus")
                    .font(.caption.weight(.medium))
                    .frame(maxWidth: .infinity)
                    .frame(height: 32)
                    .background(accent, in: RoundedRectangle(cornerRadius: 8))
                    .foregroundStyle(.white)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .containerBackground(.fill.tertiary, for: .widget)
        }
    }
}

struct BalanceWidget: Widget {
    let kind: String = "BalanceWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: BalanceProvider()) { entry in
            BalanceWidgetView(entry: entry)
        }
        .configurationDisplayName("Expense Tracker")
        .description("See your balance and add transactions.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

@main
struct BalanceWidgetBundle: WidgetBundle {
    var body: some Widget {
        BalanceWidget()
    }
}
