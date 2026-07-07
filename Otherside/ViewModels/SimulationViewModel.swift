import SwiftUI
import Combine

enum SimulationState {
    case idle
    case loading(loadedTones: [UniverseTone])
    case success([Universe])
    case error(String)
}

class SimulationViewModel: ObservableObject {
    @Published var decision: String = ""
    @Published var decisionType: DecisionType = .past
    @Published var simulationState: SimulationState = .idle
    @Published var selectedUniverse: Universe?
    @Published var showDetail: Bool = false

    private var loadingTimer: Timer?

    var canSimulate: Bool {
        decision.trimmingCharacters(in: .whitespacesAndNewlines).count >= 3
    }

    @MainActor
    func simulate(userProfile: UserProfile) async {
        guard canSimulate else { return }
        guard userProfile.useQuantumCredit() else {
            simulationState = .error("Bugünlük Kuantum Geçiş Hakkın bitti. Yarın tekrar gel. 🌙")
            return
        }

        // Sırayla tonları yak — loading animation
        simulationState = .loading(loadedTones: [])
        startLoadingAnimation()

        do {
            let universes = try await ClaudeService.shared.generateUniverses(
                decision: decision,
                decisionType: decisionType,
                userContext: userProfile.aiContext
            )

            stopLoadingAnimation()

            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                simulationState = .success(universes)
            }

            // Simülasyonu kaydet
            let simulation = Simulation(
                decision: decision,
                decisionType: decisionType,
                universes: universes,
                selectedTone: nil,
                createdAt: Date()
            )
            userProfile.addSimulation(simulation)

        } catch {
            stopLoadingAnimation()
            // Kredisi geri ver (hata durumunda)
            userProfile.quantumCredits += 1
            simulationState = .error(error.localizedDescription)
        }
    }

    private func startLoadingAnimation() {
        var index = 0
        let tones = UniverseTone.allCases
        loadingTimer = Timer.scheduledTimer(withTimeInterval: 0.65, repeats: true) { [weak self] _ in
            guard let self else { return }
            if index < tones.count {
                let loaded = Array(tones.prefix(index + 1))
                DispatchQueue.main.async {
                    self.simulationState = .loading(loadedTones: loaded)
                }
                index += 1
            }
        }
    }

    private func stopLoadingAnimation() {
        loadingTimer?.invalidate()
        loadingTimer = nil
    }

    func selectUniverse(_ universe: Universe) {
        selectedUniverse = universe
        withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
            showDetail = true
        }
    }

    func reset() {
        withAnimation(.easeInOut(duration: 0.3)) {
            simulationState = .idle
            selectedUniverse = nil
            showDetail = false
        }
    }
}
