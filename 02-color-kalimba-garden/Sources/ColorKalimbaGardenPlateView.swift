import SwiftUI

public struct MusicalPad: Identifiable {
    public let id: String
    public let label: String
    public let spoken: String
    public let frequency: Double
    public let hex: String
}

/// Universal iPadOS + macOS Musical Plate View for Color Kalimba Garden.
public struct ColorKalimbaGardenPlateView: View {
    @StateObject private var audio = ColorKalimbaGardenAudioEngine()
    @State private var activePadId: String?
    @State private var showParentGate = false

    private let pads: [MusicalPad] = [
        MusicalPad(id: "Red", label: "Red", spoken: "Red", frequency: 261.63, hex: "#EF5B5B"),
        MusicalPad(id: "Orange", label: "Orange", spoken: "Orange", frequency: 293.66, hex: "#FF9F43"),
        MusicalPad(id: "Yellow", label: "Yellow", spoken: "Yellow", frequency: 329.63, hex: "#FECA57"),
        MusicalPad(id: "Green", label: "Green", spoken: "Green", frequency: 392.0, hex: "#2ECC71"),
        MusicalPad(id: "Blue", label: "Blue", spoken: "Blue", frequency: 440.0, hex: "#48A9FE"),
        MusicalPad(id: "Purple", label: "Purple", spoken: "Purple", frequency: 523.25, hex: "#9B6BFF")
    ]

    public init() {}

    public var body: some View {
        ZStack {
            Color(red: 0.99, green: 0.97, blue: 0.94).ignoresSafeArea()

            VStack(spacing: 24) {
                HStack {
                    Text("Color Kalimba Garden")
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
