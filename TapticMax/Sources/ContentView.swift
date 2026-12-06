import SwiftUI
import CoreHaptics
import AudioToolbox

struct ContentView: View {
@State private var engine: CHHapticEngine?
@State private var isPulsing = false
@State private var timer: Timer?

var body: some View {
    VStack(spacing: 24) {
        Text("Taptic Max Test")
            .font(.largeTitle.bold())

        Button(action: triggerHeavyImpact) {
            Text("Одиночный удар (Max)")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(14)
        }

        Button(action: toggleContinuousHaptic) {
            Text(isPulsing ? "Остановить вибрацию" : "Запустить на всю (Пульс)")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding()
                .background(isPulsing ? Color.red : Color.green)
                .foregroundColor(.white)
                .cornerRadius(14)
        }
    }
    .padding(30)
    .onAppear(perform: prepareHaptics)
}

func prepareHaptics() {
    guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
    do {
        engine = try CHHapticEngine()
        try engine?.start()
    } catch {
        print("Ошибка запуска CHHapticEngine: \(error.localizedDescription)")
    }
}

func triggerHeavyImpact() {
    let generator = UIImpactFeedbackGenerator(style: .heavy)
    generator.prepare()
    generator.impactOccurred(intensity: 1.0)
    playCustomBurst()
}

func playCustomBurst() {
    guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else {
        AudioServicesPlaySystemSound(1520)
        return
    }

    let intensity = CHHapticEventParameter(parameterID: .hapticIntensity, value: 1.0)
    let sharpness = CHHapticEventParameter(parameterID: .hapticSharpness, value: 1.0)

    let event = CHHapticEvent(
        eventType: .hapticTransient,
        parameters: [intensity, sharpness],
        relativeTime: 0
    )

    do {
        let pattern = try CHHapticPattern(events: [event], parameters: [])
        let player = try engine?.makePlayer(with: pattern)
        try engine?.start()
        try player?.start(atTime: 0)
    } catch {
        print("Ошибка воспроизведения: \(error.localizedDescription)")
    }
}

func toggleContinuousHaptic() {
    isPulsing.toggle()
    if isPulsing {
        timer = Timer.scheduledTimer(withTimeInterval: 0.08, repeats: true) { _ in
            let generator = UIImpactFeedbackGenerator(style: .rigid)
            generator.impactOccurred(intensity: 1.0)
            playCustomBurst()
        }
    } else {
        timer?.invalidate()
        timer = nil
    }
}
}
