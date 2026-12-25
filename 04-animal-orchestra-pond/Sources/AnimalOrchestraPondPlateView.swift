import SwiftUI

public struct MusicalPad: Identifiable {
    public let id: String
    public let label: String
    public let spoken: String
    public let frequency: Double
    public let hex: String
}

/// Universal iPadOS + macOS Musical Plate View for Animal Orchestra Pond.
public struct AnimalOrchestraPondPlateView: View {
    @StateObject private var audio = AnimalOrchestraPondAudioEngine()
    @State private var activePadId: String?
    @State private var showParentGate = false

    private let pads: [MusicalPad] = [
        MusicalPad(id: "Bear", label: "Bear", spoken: "Bear Cello", frequency: 196.0, hex: "#C68B59"),
        MusicalPad(id: "Duck", label: "Duck", spoken: "Duck Flute", frequency: 523.25, hex: "#FFD166"),
        MusicalPad(id: "Turtle", label: "Turtle", spoken: "Turtle Steel Drum", frequency: 329.63, hex: "#52B788"),
        MusicalPad(id: "Frog", label: "Frog", spoken: "Frog Bass", frequency: 146.83, hex: "#74C69D"),
        MusicalPad(id: "Owl", label: "Owl", spoken: "Owl Chimes", frequency: 659.25, hex: "#9B89F5")
    ]

    public init() {}

    public var body: some View {
        ZStack {
            Color(red: 0.99, green: 0.97, blue: 0.94).ignoresSafeArea()

            VStack(spacing: 24) {
                HStack {
                    Text("Animal Orchestra Pond")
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
