import Foundation
import Combine

#if canImport(HealthKit)
import HealthKit

/// Pulso en vivo durante el entrenamiento. Usa una sesión de entrenamiento del reloj SOLO para leer el
/// pulso (y mantener la app en primer plano); al terminar se descarta con `discardWorkout()`.
/// El entrenamiento lo guarda en Salud únicamente el iPhone, así no hay duplicados.
final class WatchHeartRateMonitor: NSObject, ObservableObject, HKLiveWorkoutBuilderDelegate {
    @Published private(set) var heartRate: Double?

    private let store = HKHealthStore()
    private var session: HKWorkoutSession?
    private var builder: HKLiveWorkoutBuilder?
    private var wantsRunning = false
    private var isRequesting = false

    func start() {
        wantsRunning = true
        guard HKHealthStore.isHealthDataAvailable(), session == nil, !isRequesting else { return }
        guard let heartRateType = HKObjectType.quantityType(forIdentifier: .heartRate) else { return }
        isRequesting = true
        let share: Set<HKSampleType> = [HKObjectType.workoutType()]
        let read: Set<HKObjectType> = [heartRateType]
        store.requestAuthorization(toShare: share, read: read) { [weak self] success, _ in
            DispatchQueue.main.async {
                self?.begin(authorized: success)
            }
        }
    }

    func stop() {
        wantsRunning = false
        heartRate = nil
        guard let session, let builder else { return }
        self.session = nil
        self.builder = nil
        builder.delegate = nil
        session.end()
        // No se guarda: el iPhone ya registra el entrenamiento en Salud.
        builder.discardWorkout()
    }

    private func begin(authorized: Bool) {
        isRequesting = false
        guard authorized, wantsRunning, session == nil else { return }
        let configuration = HKWorkoutConfiguration()
        configuration.activityType = .traditionalStrengthTraining
        configuration.locationType = .indoor
        do {
            let newSession = try HKWorkoutSession(healthStore: store, configuration: configuration)
            let newBuilder: HKLiveWorkoutBuilder = newSession.associatedWorkoutBuilder()
            newBuilder.dataSource = HKLiveWorkoutDataSource(healthStore: store, workoutConfiguration: configuration)
            newBuilder.delegate = self
            let now = Date()
            newSession.startActivity(with: now)
            newBuilder.beginCollection(withStart: now) { _, _ in }
            session = newSession
            builder = newBuilder
        } catch {
            session = nil
            builder = nil
        }
    }

    // MARK: HKLiveWorkoutBuilderDelegate

    func workoutBuilder(_ workoutBuilder: HKLiveWorkoutBuilder, didCollectDataOf collectedTypes: Set<HKSampleType>) {
        guard let heartRateType = HKObjectType.quantityType(forIdentifier: .heartRate) else { return }
        guard collectedTypes.contains(heartRateType) else { return }
        let unit: HKUnit = HKUnit.count().unitDivided(by: HKUnit.minute())
        let value: Double? = workoutBuilder.statistics(for: heartRateType)?.mostRecentQuantity()?.doubleValue(for: unit)
        DispatchQueue.main.async { [weak self] in
            guard let self, self.wantsRunning else { return }
            self.heartRate = value
        }
    }

    func workoutBuilderDidCollectEvent(_ workoutBuilder: HKLiveWorkoutBuilder) {}
}

#else

/// Sin HealthKit no hay pulso: la interfaz simplemente no lo muestra.
final class WatchHeartRateMonitor: ObservableObject {
    @Published private(set) var heartRate: Double?

    func start() {}
    func stop() {}
}

#endif
