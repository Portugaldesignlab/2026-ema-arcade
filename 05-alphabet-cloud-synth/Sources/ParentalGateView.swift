import SwiftUI

/// App Store Guideline 1.3 compliant Parental Gate using spelled-out adult math.
public struct ParentalGateView: View {
    @State private var a = Int.random(in: 5...9)
    @State private var b = Int.random(in: 4...8)
    @State private var answer = ""
    public let onUnlock: () -> Void
    public let onCancel: () -> Void

    private static let words = [
        0: "Zero", 1: "One", 2: "Two", 3: "Three", 4: "Four",
        5: "Five", 6: "Six", 7: "Seven", 8: "Eight", 9: "Nine"
    ]

    public init(onUnlock: @escaping () -> Void, onCancel: @escaping () -> Void) {
        self.onUnlock = onUnlock
        self.onCancel = onCancel
    }

    public var body: some View {
        VStack(spacing: 18) {
            Text("Parents Only")
                .font(.title2.bold())
            Text("To continue, please solve:\n\(Self.words[a] ?? "") plus \(Self.words[b] ?? "")")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            TextField("Enter number", text: $answer)
                .textFieldStyle(.roundedBorder)
                .frame(maxWidth: 180)
            HStack(spacing: 16) {
                Button("Cancel", action: onCancel)
                Button("Continue") {
                    if Int(answer.trimmingCharacters(in: .whitespaces)) == a + b {
                        onUnlock()
                    }
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(32)
    }
}
