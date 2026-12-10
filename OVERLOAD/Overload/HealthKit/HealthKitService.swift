import Foundation
import HealthKit

/// Acceso a Apple Salud. Todas las operaciones son seguras: si Salud no está disponible o el usuario
/// no ha dado permiso, devuelven `nil`/`false` sin efectos.
///
/// Duplicados: hoy SOLO el iPhone guarda el entrenamiento en Salud (una vez por sesión, ver
/// `WorkoutSession.healthKitUUID`). La app del reloj usa una sesión de entrenamiento únicamente para leer
/// el pulso en vivo y la descarta al terminar. Si en el futuro el reloj guardara su propio `HKWorkout`,
/// el iPhone debe dejar de llamar a `saveStrengthWorkout` para esa sesión.
final class HealthKitService: @unchecked Sendable {
    private let store = HKHealthStore()

    init() {}

    var isAvailable: Bool {
        HKHealthStore.isHealthDataAvailable()
    }

    // MARK: Tipos

    private var bodyMassType: HKQuantityType? { HKObjectType.quantityType(forIdentifier: .bodyMass) }
    private var heartRateType: HKQuantityType? { HKObjectType.quantityType(forIdentifier: .heartRate) }
    private var activeEnergyType: HKQuantityType? { HKObjectType.quantityType(forIdentifier: .activeEnergyBurned) }
    private var sleepType: HKCategoryType? { HKObjectType.categoryType(forIdentifier: .sleepAnalysis) }

    private var readTypes: Set<HKObjectType> {
        var types: Set<HKObjectType> = [HKObjectType.workoutType()]
        if let heartRateType { types.insert(heartRateType) }
        if let activeEnergyType { types.insert(activeEnergyType) }
        if let bodyMassType { types.insert(bodyMassType) }
        if let sleepType { types.insert(sleepType) }
        return types
    }

    private var shareTypes: Set<HKSampleType> {
        var types: Set<HKSampleType> = [HKObjectType.workoutType()]
        if let bodyMassType { types.insert(bodyMassType) }
        return types
    }

    // MARK: Permisos

    /// Muestra la hoja de permisos de Salud (solo la primera vez). `true` si la petición se completó;
    /// por privacidad, iOS no revela si el usuario concedió la lectura.
    func requestAuthorization() async -> Bool {
        guard isAvailable else { return false }
        let store = self.store
        let share: Set<HKSampleType> = shareTypes
        let read: Set<HKObjectType> = readTypes
        return await withCheckedContinuation { (continuation: CheckedContinuation<Bool, Never>) in
            store.requestAuthorization(toShare: share, read: read) { success, _ in
                continuation.resume(returning: success)
            }
        }
    }

    private func canShare(_ type: HKObjectType) -> Bool {
        guard isAvailable else { return false }
        return store.authorizationStatus(for: type) == .sharingAuthorized
    }

    // MARK: Peso corporal

    func latestBodyMass() async -> (kg: Double, date: Date)? {
        guard isAvailable, let type = bodyMassType else { return nil }
        let store = self.store
        let sort = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)
        return await withCheckedContinuation { (continuation: CheckedContinuation<(kg: Double, date: Date)?, Never>) in
            let query = HKSampleQuery(sampleType: type, predicate: nil, limit: 1, sortDescriptors: [sort]) { _, samples, _ in
                guard let sample = samples?.first as? HKQuantitySample else {
                    continuation.resume(returning: nil)
                    return
                }
                let kg: Double = sample.quantity.doubleValue(for: HKUnit.gramUnit(with: .kilo))
                continuation.resume(returning: (kg: kg, date: sample.endDate))
            }
            store.execute(query)
        }
    }

    func saveBodyMass(kg: Double, date: Date) async {
        guard kg > 0, let type = bodyMassType, canShare(type) else { return }
        let store = self.store
        let quantity = HKQuantity(unit: HKUnit.gramUnit(with: .kilo), doubleValue: kg)
        let sample = HKQuantitySample(type: type, quantity: quantity, start: date, end: date)
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            store.save(sample) { _, _ in
                continuation.resume()
            }
        }
    }

    // MARK: Sueño

    /// Horas dormidas anoche: muestras "dormido" entre ayer a las 18:00 y hoy a las 12:00,
    /// uniendo intervalos solapados de distintas fuentes para no contar dos veces.
    func sleepHoursLastNight() async -> Double? {
        guard isAvailable, let type = sleepType else { return nil }
        let calendar = Calendar.current
        let now = Date()
        let todayStart: Date = calendar.startOfDay(for: now)
        guard
            let yesterday = calendar.date(byAdding: .day, value: -1, to: todayStart),
            let windowStart = calendar.date(bySettingHour: 18, minute: 0, second: 0, of: yesterday),
            let noon = calendar.date(bySettingHour: 12, minute: 0, second: 0, of: todayStart)
        else { return nil }
        let windowEnd: Date = min(noon, now)
        guard windowEnd > windowStart else { return nil }

        let store = self.store
        let predicate = HKQuery.predicateForSamples(withStart: windowStart, end: windowEnd, options: [])
        let asleepValues: Set<Int> = [
            HKCategoryValueSleepAnalysis.asleepUnspecified.rawValue,
            HKCategoryValueSleepAnalysis.asleepCore.rawValue,
            HKCategoryValueSleepAnalysis.asleepDeep.rawValue,
            HKCategoryValueSleepAnalysis.asleepREM.rawValue
        ]
        let intervals: [DateInterval] = await withCheckedContinuation { (continuation: CheckedContinuation<[DateInterval], Never>) in
            let query = HKSampleQuery(sampleType: type, predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: nil) { _, samples, _ in
                var result: [DateInterval] = []
                for sample in samples ?? [] {
                    guard let category = sample as? HKCategorySample, asleepValues.contains(category.value) else { continue }
                    let start: Date = max(category.startDate, windowStart)
                    let end: Date = min(category.endDate, windowEnd)
                    if end > start {
                        result.append(DateInterval(start: start, end: end))
                    }
                }
                continuation.resume(returning: result)
            }
            store.execute(query)
        }
        let seconds: TimeInterval = HealthKitService.mergedDuration(of: intervals)
        guard seconds > 0 else { return nil }
        return seconds / 3600
    }

    private static func mergedDuration(of intervals: [DateInterval]) -> TimeInterval {
        let sorted: [DateInterval] = intervals.sorted { $0.start < $1.start }
        var total: TimeInterval = 0
        var currentStart: Date?
        var currentEnd: Date?
        for interval in sorted {
            if let start = currentStart, let end = currentEnd {
                if interval.start <= end {
                    currentEnd = max(end, interval.end)
                } else {
                    total += end.timeIntervalSince(start)
                    currentStart = interval.start
                    currentEnd = interval.end
                }
            } else {
                currentStart = interval.start
                currentEnd = interval.end
            }
        }
        if let start = currentStart, let end = currentEnd {
            total += end.timeIntervalSince(start)
        }
        return total
    }

    // MARK: Entrenamientos

    /// Guarda un entrenamiento de fuerza tradicional y devuelve el UUID del `HKWorkout` creado.
    /// Quien llama debe guardar ese UUID y no volver a llamar para la misma sesión.
    func saveStrengthWorkout(start: Date, end: Date, name: String, externalID: String? = nil) async -> UUID? {
        guard end > start, canShare(HKObjectType.workoutType()) else { return nil }
        let configuration = HKWorkoutConfiguration()
        configuration.activityType = .traditionalStrengthTraining
        configuration.locationType = .indoor
        let builder = HKWorkoutBuilder(healthStore: store, configuration: configuration, device: HKDevice.local())

        var metadata: [String: Any] = [HKMetadataKeyWorkoutBrandName: "OVERLOAD"]
        if !name.isEmpty {
            metadata["OverloadWorkoutName"] = name
        }
        if let externalID {
            metadata[HKMetadataKeyExternalUUID] = externalID
        }

        let began: Bool = await withCheckedContinuation { (continuation: CheckedContinuation<Bool, Never>) in
            builder.beginCollection(withStart: start) { success, _ in
                continuation.resume(returning: success)
            }
        }
        guard began else { return nil }

        let metadataToAdd: [String: Any] = metadata
        _ = await withCheckedContinuation { (continuation: CheckedContinuation<Bool, Never>) in
            builder.addMetadata(metadataToAdd) { success, _ in
                continuation.resume(returning: success)
            }
        }

        let ended: Bool = await withCheckedContinuation { (continuation: CheckedContinuation<Bool, Never>) in
            builder.endCollection(withEnd: end) { success, _ in
                continuation.resume(returning: success)
            }
        }
        guard ended else {
            builder.discardWorkout()
            return nil
        }

        let identifier: UUID? = await withCheckedContinuation { (continuation: CheckedContinuation<UUID?, Never>) in
            builder.finishWorkout { workout, _ in
                continuation.resume(returning: workout?.uuid)
            }
        }
        return identifier
    }

    // MARK: Estadísticas

    /// Pulso medio (lat/min) en el intervalo, si hay muestras (p. ej. del Apple Watch).
    func averageHeartRate(start: Date, end: Date) async -> Double? {
        guard isAvailable, end > start, let type = heartRateType else { return nil }
        let store = self.store
        let predicate = HKQuery.predicateForSamples(withStart: start, end: end, options: [])
        let unit: HKUnit = HKUnit.count().unitDivided(by: HKUnit.minute())
        return await withCheckedContinuation { (continuation: CheckedContinuation<Double?, Never>) in
            let query = HKStatisticsQuery(quantityType: type, quantitySamplePredicate: predicate, options: .discreteAverage) { _, statistics, _ in
                let value: Double? = statistics?.averageQuantity()?.doubleValue(for: unit)
                continuation.resume(returning: value)
            }
            store.execute(query)
        }
    }

    /// Energía activa (kcal) en el intervalo.
    func activeEnergy(start: Date, end: Date) async -> Double? {
        guard isAvailable, end > start, let type = activeEnergyType else { return nil }
        let store = self.store
        let predicate = HKQuery.predicateForSamples(withStart: start, end: end, options: [])
        let unit: HKUnit = HKUnit.kilocalorie()
        return await withCheckedContinuation { (continuation: CheckedContinuation<Double?, Never>) in
            let query = HKStatisticsQuery(quantityType: type, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, statistics, _ in
                let value: Double? = statistics?.sumQuantity()?.doubleValue(for: unit)
                continuation.resume(returning: value)
            }
            store.execute(query)
        }
    }
}
