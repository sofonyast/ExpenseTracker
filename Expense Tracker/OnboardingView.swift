import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var store: FinanceStore
    @State private var balanceText = ""
    @State private var showError   = false

    var body: some View {
        VStack(alignment: .leading, spacing: 32) {
            Spacer()

            VStack(alignment: .leading, spacing: 12) {
                Image(systemName: "wallet.bifold")
                    .font(.system(size: 32, weight: .regular))
                    .foregroundStyle(Color.accentColor)
                Text("Track every birr you spend")
                    .font(.largeTitle.weight(.medium))
                    .fixedSize(horizontal: false, vertical: true)
                Text("Enter the money you have now. You can also start at zero.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Starting balance")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                HStack(spacing: 8) {
                    Text("ETB")
                        .foregroundStyle(.secondary)
                    TextField("0.00", text: $balanceText)
                        .keyboardType(.decimalPad)
                        .monospacedDigit()
                }
                .font(.title3)
                .padding(.horizontal, 16)
                .frame(height: 52)
                .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))

                if showError {
                    Text("Enter a number of 0 or more, or leave it empty")
                        .font(.footnote)
                        .foregroundStyle(.red)
                }
            }

            Spacer()

            VStack(spacing: 12) {
                Button {
                    if balanceText.trimmingCharacters(in: .whitespaces).isEmpty {
                        store.completeOnboarding(balance: 0)
                    } else if let amount = parseAmount(balanceText), amount >= 0 {
                        store.completeOnboarding(balance: amount)
                    } else {
                        showError = true
                    }
                } label: {
                    Text("Get Started")
                        .font(.body.weight(.medium))
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                }
                .buttonStyle(.borderedProminent)
                .buttonBorderShape(.roundedRectangle(radius: 12))

                Button("Start with ETB 0") {
                    store.completeOnboarding(balance: 0.0)
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
            }
        }
        .padding(24)
    }
}
