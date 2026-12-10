import Foundation

/// Configuración de progresión de un ejercicio.
public struct ProgressionConfig: Hashable, Codable, Sendable {
    public var repMin: Int
    public var repMax: Int
    public var targetRIR: Double
    /// Incremento mínimo de carga disponible (kg).
    public var increment: Double
    public var targetSets: Int
    /// Límite de series que el motor puede llegar a sugerir.
    public var maxSets: Int

    public init(
        repMin: Int = 8,
        repMax: Int = 12,
        targetRIR: Double = 2,
        increment: Double = 2.5,
        targetSets: Int = 3,
        maxSets: Int = 5
    ) {
        self.repMin = max(1, min(repMin, repMax))
        self.repMax = max(repMin, repMax)
        self.targetRIR = max(0, targetRIR)
        self.increment = increment > 0 ? increment : 2.5
        self.targetSets = max(1, targetSets)
        self.maxSets = max(self.targetSets, maxSets)
    }
}

public enum ProgressionAction: String, Codable, Sendable {
    /// Sin historial: empezar con una carga cómoda.
    case start
    case increaseWeight
    case increaseReps
    case addSet
    /// Mismo peso y repeticiones, buscando terminar con más repeticiones en reserva.
    case improveRIR
    case hold
    case reduceWeight
}

public struct SetTarget: Hashable, Codable, Sendable {
    public var weight: Double
    public var reps: Int

    public init(weight: Double, reps: Int) {
        self.weight = weight
        self.reps = reps
    }
}

/// Sugerencia opcional y justificada. La app nunca la aplica sin acción del usuario.
public struct ProgressionSuggestion: Hashable, Codable, Sendable {
    public var action: ProgressionAction
    public var title: L10n
    /// Motivos legibles que explican la sugerencia (transparencia).
    public var reasons: [L10n]
    /// Objetivo por serie para la próxima sesión. Vacío cuando no hay historial.
    public var targets: [SetTarget]
    /// Indica que hay señales de precaución (dolor, técnica, fatiga).
    public var isCautionary: Bool

    public init(action: ProgressionAction, title: L10n, reasons: [L10n], targets: [SetTarget], isCautionary: Bool = false) {
        self.action = action
        self.title = title
        self.reasons = reasons
        self.targets = targets
        self.isCautionary = isCautionary
    }
}

public enum ProgressionEngine {
    /// Fatiga (1–5) a partir de la cual no se sugiere aumentar la carga.
    public static let highFatigueThreshold = 4
    /// Caída relativa de repeticiones totales que se considera una bajada de rendimiento considerable.
    public static let significantDropRatio = 0.15
    /// Sesiones consecutivas sin cambios para considerar un estancamiento.
    public static let stallSessions = 3

    public static func roundToIncrement(_ weight: Double, increment: Double) -> Double {
        guard increment > 0 else { return weight }
        return max(0, (weight / increment).rounded() * increment)
    }

    static func format(_ value: Double) -> String {
        if value == value.rounded() { return String(Int(value)) }
        return String(format: "%.1f", value)
    }

    /// Peso de trabajo de la sesión: el más repetido entre las series de trabajo (en empate, el mayor).
    static func workingWeight(of sets: [SetRecord]) -> Double {
        var counts: [Double: Int] = [:]
        for set in sets { counts[set.weight, default: 0] += 1 }
        let best = counts.max { a, b in
            if a.value != b.value { return a.value < b.value }
            return a.key < b.key
        }
        return best?.key ?? 0
    }

    /// Analiza el historial (cualquier orden) y devuelve una sugerencia para la próxima sesión.
    public static func suggest(
        history: [ExerciseSessionRecord],
        config: ProgressionConfig,
        weeklyFrequency: Double? = nil
    ) -> ProgressionSuggestion {
        let sessions = history
            .filter { !$0.workSets.isEmpty }
            .sorted { $0.date > $1.date }

        guard let last = sessions.first else {
            return ProgressionSuggestion(
                action: .start,
                title: L10n("Establece tu punto de partida", "Set your baseline"),
                reasons: [L10n(
                    "Aún no hay historial. Elige una carga con la que completes \(config.repMin)–\(config.repMax) repeticiones dejando unas \(format(config.targetRIR)) en reserva.",
                    "No history yet. Pick a load that lets you complete \(config.repMin)–\(config.repMax) reps leaving about \(format(config.targetRIR)) in reserve."
                )],
                targets: []
            )
        }

        let allLastSets = last.workSets
        let weight = workingWeight(of: allLastSets)
        let lastSets = allLastSets.filter { abs($0.weight - weight) < 0.01 }
        let lastReps = lastSets.map { $0.reps }
        let totalReps = lastReps.reduce(0, +)
        let rirValues = lastSets.compactMap { $0.effectiveRIR }
        let averageRIR: Double? = rirValues.isEmpty ? nil : rirValues.reduce(0, +) / Double(rirValues.count)
        let sameTargets = lastReps.map { SetTarget(weight: weight, reps: $0) }

        // 1. Señales de precaución: nunca se sugiere subir carga.
        if last.painReported {
            let reduced = roundToIncrement(weight * 0.9, increment: config.increment)
            return ProgressionSuggestion(
                action: .reduceWeight,
                title: L10n("Prioriza recuperarte", "Prioritise recovery"),
                reasons: [
                    L10n("Registraste dolor en la última sesión de este ejercicio.", "You reported pain in the last session of this exercise."),
                    L10n("Reduce la carga a \(format(reduced)) kg o elige una alternativa sin molestias. Si el dolor persiste, consulta a un profesional.",
                         "Drop to \(format(reduced)) kg or choose a pain-free alternative. If pain persists, see a professional.")
                ],
                targets: lastReps.map { SetTarget(weight: reduced, reps: max(config.repMin, $0)) },
                isCautionary: true
            )
        }
        if last.poorTechnique {
            return ProgressionSuggestion(
                action: .hold,
                title: L10n("Mantén y pule la técnica", "Hold and clean up technique"),
                reasons: [
                    L10n("Marcaste la técnica de la última sesión como deficiente.", "You flagged poor technique in the last session."),
                    L10n("Repite \(format(weight)) kg con ejecución sólida antes de progresar.", "Repeat \(format(weight)) kg with solid form before progressing.")
                ],
                targets: sameTargets,
                isCautionary: true
            )
        }

        // 2. Caída considerable del rendimiento.
        let previousSameWeight = sessions.dropFirst().first { session in
            abs(workingWeight(of: session.workSets) - weight) < 0.01
        }
        if let previous = previousSameWeight {
            let previousSets = previous.workSets.filter { abs($0.weight - weight) < 0.01 }
            let count = min(previousSets.count, lastSets.count)
            if count > 0 {
                let prevTotal = previousSets.prefix(count).reduce(0) { $0 + $1.reps }
                let lastTotal = lastSets.prefix(count).reduce(0) { $0 + $1.reps }
                if prevTotal > 0, Double(prevTotal - lastTotal) / Double(prevTotal) >= significantDropRatio {
                    // ¿Dos bajadas consecutivas? Entonces reducir temporalmente.
                    let older = sessions.dropFirst().drop { $0.date >= previous.date }.first { session in
                        abs(workingWeight(of: session.workSets) - weight) < 0.01
                    }
                    var consecutiveDrops = false
                    if let older {
                        let olderSets = older.workSets.filter { abs($0.weight - weight) < 0.01 }
                        let c2 = min(olderSets.count, previousSets.count)
                        if c2 > 0 {
                            let olderTotal = olderSets.prefix(c2).reduce(0) { $0 + $1.reps }
                            let prevTotal2 = previousSets.prefix(c2).reduce(0) { $0 + $1.reps }
                            consecutiveDrops = prevTotal2 < olderTotal
                        }
                    }
                    if consecutiveDrops {
                        let reduced = roundToIncrement(weight * 0.9, increment: config.increment)
                        return ProgressionSuggestion(
                            action: .reduceWeight,
                            title: L10n("Reduce temporalmente la carga", "Temporarily reduce the load"),
                            reasons: [
                                L10n("Tu rendimiento con \(format(weight)) kg ha bajado dos sesiones seguidas (\(prevTotal) → \(lastTotal) repeticiones).",
                                     "Your performance at \(format(weight)) kg dropped two sessions in a row (\(prevTotal) → \(lastTotal) reps)."),
                                L10n("Baja a \(format(reduced)) kg, recupera repeticiones y vuelve a subir. Revisa sueño y fatiga acumulada.",
                                     "Drop to \(format(reduced)) kg, rebuild reps and climb again. Check sleep and accumulated fatigue.")
                            ],
                            targets: lastReps.map { _ in SetTarget(weight: reduced, reps: config.repMin + (config.repMax - config.repMin) / 2) },
                            isCautionary: true
                        )
                    }
                    return ProgressionSuggestion(
                        action: .hold,
                        title: L10n("Mantén la carga", "Hold the load"),
                        reasons: [
                            L10n("Hiciste menos repeticiones que la sesión anterior con \(format(weight)) kg (\(prevTotal) → \(lastTotal)).",
                                 "You did fewer reps than last time at \(format(weight)) kg (\(prevTotal) → \(lastTotal))."),
                            L10n("Repite el peso e intenta recuperar las repeticiones previas.", "Repeat the weight and try to recover your previous reps.")
                        ],
                        targets: previousSets.prefix(count).map { SetTarget(weight: weight, reps: $0.reps) },
                        isCautionary: true
                    )
                }
            }
        }

        // 3. Fatiga elevada: mantener.
        if let fatigue = last.fatigue, fatigue >= highFatigueThreshold {
            return ProgressionSuggestion(
                action: .hold,
                title: L10n("Mantén la carga", "Hold the load"),
                reasons: [
                    L10n("Registraste fatiga alta (\(fatigue)/5) en la última sesión.", "You logged high fatigue (\(fatigue)/5) last session."),
                    L10n("Repite \(format(weight)) kg; progresarás mejor cuando estés recuperado.", "Repeat \(format(weight)) kg; you will progress better once recovered.")
                ],
                targets: sameTargets,
                isCautionary: true
            )
        }

        // 4. Por debajo del rango objetivo: la carga es demasiado alta.
        let belowRange = lastReps.filter { $0 < config.repMin }.count
        if belowRange * 2 > lastReps.count {
            let reduced = roundToIncrement(weight - config.increment, increment: config.increment)
            if reduced > 0, reduced < weight {
                return ProgressionSuggestion(
                    action: .reduceWeight,
                    title: L10n("Ajusta la carga al rango", "Fit the load to your range"),
                    reasons: [
                        L10n("La mayoría de tus series quedó por debajo de \(config.repMin) repeticiones.", "Most of your sets fell below \(config.repMin) reps."),
                        L10n("Con \(format(reduced)) kg podrás trabajar dentro de \(config.repMin)–\(config.repMax).", "At \(format(reduced)) kg you can work inside \(config.repMin)–\(config.repMax).")
                    ],
                    targets: lastReps.map { _ in SetTarget(weight: reduced, reps: config.repMin) }
                )
            }
        }

        // 5. Todas las series en el límite superior.
        let allAtTop = lastSets.count >= min(config.targetSets, 2) && lastReps.allSatisfy { $0 >= config.repMax }
        if allAtTop {
            let rirOK = averageRIR.map { $0 >= config.targetRIR - 0.5 } ?? true
            if rirOK {
                let next = roundToIncrement(weight + config.increment, increment: config.increment)
                var reasons = [
                    L10n("Completaste \(lastSets.count) series de \(config.repMax)+ repeticiones con \(format(weight)) kg.",
                         "You completed \(lastSets.count) sets of \(config.repMax)+ reps at \(format(weight)) kg.")
                ]
                if let averageRIR {
                    reasons.append(L10n("RIR medio \(format(averageRIR)), dentro del objetivo (\(format(config.targetRIR))).",
                                        "Average RIR \(format(averageRIR)), on target (\(format(config.targetRIR)))."))
                }
                reasons.append(L10n("Sube \(format(config.increment)) kg y vuelve a construir desde \(config.repMin) repeticiones.",
                                    "Add \(format(config.increment)) kg and rebuild from \(config.repMin) reps."))
                return ProgressionSuggestion(
                    action: .increaseWeight,
                    title: L10n("Sube a \(format(next)) kg", "Go up to \(format(next)) kg"),
                    reasons: reasons,
                    targets: lastReps.map { _ in SetTarget(weight: next, reps: config.repMin) }
                )
            }
            return ProgressionSuggestion(
                action: .improveRIR,
                title: L10n("Mismo peso, más margen", "Same weight, more in the tank"),
                reasons: [
                    L10n("Llegaste al límite superior, pero con RIR medio \(format(averageRIR ?? 0)) (objetivo \(format(config.targetRIR))).",
                         "You hit the top of the range, but at average RIR \(format(averageRIR ?? 0)) (target \(format(config.targetRIR)))."),
                    L10n("Repite \(format(weight)) kg buscando terminar más lejos del fallo antes de subir.",
                         "Repeat \(format(weight)) kg aiming to finish further from failure before adding load.")
                ],
                targets: sameTargets
            )
        }

        // 6. Estancamiento: mismas repeticiones y peso durante varias sesiones.
        let recentSameWeight = sessions.prefix(stallSessions).filter { abs(workingWeight(of: $0.workSets) - weight) < 0.01 }
        if recentSameWeight.count == stallSessions {
            let totals = recentSameWeight.map { session in
                session.workSets.filter { abs($0.weight - weight) < 0.01 }.reduce(0) { $0 + $1.reps }
            }
            let stalled = totals.allSatisfy { $0 <= totalReps } && totals.last.map { $0 >= totalReps } ?? false
            let frequencyOK = weeklyFrequency.map { $0 <= 3 } ?? true
            if stalled, lastSets.count < config.maxSets, frequencyOK {
                var targets = sameTargets
                targets.append(SetTarget(weight: weight, reps: max(config.repMin, lastReps.last ?? config.repMin)))
                return ProgressionSuggestion(
                    action: .addSet,
                    title: L10n("Añade una serie", "Add a set"),
                    reasons: [
                        L10n("Llevas \(stallSessions) sesiones con \(format(weight)) kg sin sumar repeticiones.",
                             "You have spent \(stallSessions) sessions at \(format(weight)) kg without adding reps."),
                        L10n("Una serie adicional aumenta el estímulo sin tocar la carga.", "One extra set raises the stimulus without changing the load.")
                    ],
                    targets: targets
                )
            }
        }

        // 7. Dentro del rango: doble progresión, sumar repeticiones.
        var targets: [SetTarget] = []
        var added = false
        for reps in lastReps {
            if reps < config.repMax {
                targets.append(SetTarget(weight: weight, reps: reps + 1))
                added = true
            } else {
                targets.append(SetTarget(weight: weight, reps: reps))
            }
        }
        if added {
            return ProgressionSuggestion(
                action: .increaseReps,
                title: L10n("Suma repeticiones con \(format(weight)) kg", "Add reps at \(format(weight)) kg"),
                reasons: [
                    L10n("Estás dentro del rango \(config.repMin)–\(config.repMax) pero aún no en el límite superior en todas las series.",
                         "You are inside the \(config.repMin)–\(config.repMax) range but not yet at the top on every set."),
                    L10n("Intenta una repetición más por serie; cuando todas lleguen a \(config.repMax), subirás \(format(config.increment)) kg.",
                         "Aim for one more rep per set; once all reach \(config.repMax), you will add \(format(config.increment)) kg.")
                ],
                targets: targets
            )
        }

        return ProgressionSuggestion(
            action: .hold,
            title: L10n("Mantén la carga", "Hold the load"),
            reasons: [L10n("Repite la sesión anterior y completa todas las series objetivo.", "Repeat the previous session and complete all target sets.")],
            targets: sameTargets
        )
    }
}
