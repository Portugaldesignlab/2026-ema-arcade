import SwiftUI

public struct MusicalPad: Identifiable {
    public let id: String
    public let label: String
    public let spoken: String
    public let frequency: Double
    public let hex: String
}

/// Universal iPadOS + macOS Musical Plate View for Number Marimba.
public struct NumberMarimbaPlateView: View {
    @StateObject private var audio = NumberMarimbaAudioEngine()
    @State private var activePadId: String?
    @State private var showParentGate = false

    private let pads: [MusicalPad] = [
        MusicalPad(id: "1", label: "1", spoken: "One", frequency: 261.63, hex: "#FF7E67"),
        MusicalPad(id: "2", label: "2", spoken: "Two", frequency: 293.66, hex: "#FFA351"),
        MusicalPad(id: "3", label: "3", spoken: "Three", frequency: 329.63, hex: "#FFD166"),
        MusicalPad(id: "4", label: "4", spoken: "Four", frequency: 392.0, hex: "#7BD389"),
        MusicalPad(id: "5", label: "5", spoken: "Five", frequency: 440.0, hex: "#56CFE1"),
        MusicalPad(id: "6", label: "6", spoken: "Six", frequency: 523.25, hex: "#64B5F6"),
        MusicalPad(id: "7", label: "7", spoken: "Seven", frequency: 587.33, hex: "#9B89F5"),
        MusicalPad(id: "8", label: "8", spoken: "Eight", frequency: 659.25, hex: "#F284B6"),
        MusicalPad(id: "9", label: "9", spoken: "Nine", frequency: 783.99, hex: "#FF9F89"),
        MusicalPad(id: "10", label: "10", spoken: "Ten", frequency: 880.0, hex: "#A0E7A0")
    ]

    public init() {}

    public var body: some View {
        ZStack {
            Color(red: 0.99, green: 0.97, blue: 0.94).ignoresSafeArea()

            VStack(spacing: 24) {
                HStack {
                    Text("Number Marimba")
                        .font(.largeTitle.bold())
                    Spacer()
                    Button("Parents") {
                        showParentGate = true
                    }
                    .buttonStyle(.bordered)
                }
                .padding(.horizontal, 28)

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 18)], spacing: 18) {
                    ForEach(pads) { pad in
                        Button {
                            activePadId = pad.id
                            audio.playNote(frequency: pad.frequency, spokenLabel: pad.spoken)
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) {
                                if activePadId == pad.id { activePadId = nil }
                            }
                        } label: {
                            VStack(spacing: 8) {
                                Text(pad.label)
                                    .font(.system(size: 34, weight: .heavy, design: .rounded))
                                    .foregroundStyle(.white)
                            }
                            .frame(maxWidth: .infinity, minHeight: 124)
                            .background(RoundedRectangle(cornerRadius: 28).fill(Color(hex: pad.hex)))
                            .scaleEffect(activePadId == pad.id ? 0.93 : 1.0)
                            .shadow(color: .black.opacity(0.12), radius: 10, y: 6)
                            .animation(.spring(response: 0.25, dampingFraction: 0.55), value: activePadId)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 28)
            }
            .padding(.vertical, 24)
        }
        .sheet(isPresented: $showParentGate) {
            ParentalGateView(
                onUnlock: { showParentGate = false },
                onCancel: { showParentGate = false }
            )
        }
    }
}

private extension Color {
    init(hex: String) {
        let clean = hex.replacingOccurrences(of: "#", with: "")
        var rgb: UInt64 = 0
        Scanner(string: clean).scanHexInt64(&rgb)
        self.init(
            red: Double((rgb >> 16) & 0xFF) / 255.0,
            green: Double((rgb >> 8) & 0xFF) / 255.0,
            blue: Double(rgb & 0xFF) / 255.0
        )
    }
}
