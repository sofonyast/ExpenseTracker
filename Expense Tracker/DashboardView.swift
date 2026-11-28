import SwiftUI

// MARK: - Shared formatting

/// Birr amounts in one format everywhere, with tabular digits.
func birr(_ value: Double) -> String {
    value.formatted(.number.precision(.fractionLength(2)))
}

/// Parses an amount the way people type it: "1850", "1,850.50" or "1850,5".
func parseAmount(_ text: String) -> Double? {
    let trimmed = text.trimmingCharacters(in: .whitespaces)
    guard !trimmed.isEmpty else { return nil }
    if let value = Double(trimmed.replacingOccurrences(of: ",", with: "")) { return value }
    return Double(trimmed.replacingOccurrences(of: ",", with: "."))
}

struct DashboardView: View {
    @EnvironmentObject var store: FinanceStore
    @State private var showAddSheet = false
    @State private var showResetConfirm = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    BalanceCard(
                        balance: store.currentBalance,
                        moneyIn: store.totalIncome + store.initialBalance,
                        moneyOut: store.totalExpenses
                    )

                    Button {
                        showAddSheet = true
                    } label: {
                        Label("Add transaction", systemImage: "plus")
                            .font(.body.weight(.medium))
                            .frame(maxWidth: .infinity)
                            .frame(height: 48)
                    }
                    .buttonStyle(.borderedProminent)
                    .buttonBorderShape(.roundedRectangle(radius: 12))

                    if !store.transactions.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Recent")
                                .font(.headline)
                                .padding(.horizontal, 4)

                            VStack(spacing: 0) {
                                ForEach(Array(store.transactions.prefix(5).enumerated()), id: \.element.id) { index, transaction in
                                    if index > 0 { Divider().padding(.leading, 16) }
                                    TransactionRow(transaction: transaction)
                                }
                            }
                            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Expense Tracker")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button("Reset everything", systemImage: "trash", role: .destructive) {
                            showResetConfirm = true
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                    .accessibilityLabel("More")
                }
            }
            .alert("Reset everything?", isPresented: $showResetConfirm) {
                Button("Reset", role: .destructive) { store.resetAll() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This erases all transactions and your starting balance. You cannot undo it.")
            }
            .sheet(isPresented: $showAddSheet) {
                AddTransactionView(defaultType: .expense)
                    .environmentObject(store)
            }
        }
    }
}

// MARK: - Balance card
// The one large figure on the screen: the balance in birr, with money in and out below it.

struct BalanceCard: View {
    let balance: Double
    let moneyIn: Double
    let moneyOut: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Balance")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text("ETB")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                    Text(birr(balance))
                        .font(.system(size: 40, weight: .medium))
                        .monospacedDigit()
                        .foregroundStyle(balance < 0 ? Color.red : Color.primary)
                        .minimumScaleFactor(0.6)
                        .lineLimit(1)
                }
            }

            HStack(spacing: 0) {
                Figure(label: "Money in", value: moneyIn)
                Rectangle()
                    .fill(Color.primary.opacity(0.08))
                    .frame(width: 1, height: 32)
                    .padding(.horizontal, 16)
                Figure(label: "Money out", value: moneyOut)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    private struct Figure: View {
        let label: String
        let value: Double

        var body: some View {
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(birr(value))
                    .font(.body.weight(.medium))
                    .monospacedDigit()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

// MARK: - Transaction row

struct TransactionRow: View {
    let transaction: Transaction

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(transaction.title)
                    .font(.body)
                Text(transaction.date.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text((transaction.type == .expense ? "−" : "+") + birr(transaction.amount))
                .font(.body.weight(.medium))
                .monospacedDigit()
                .foregroundStyle(transaction.type == .expense ? Color.primary : Color.accentColor)
        }
        .padding(.horizontal, 16)
        .frame(minHeight: 56)
        .contentShape(Rectangle())
    }
}
