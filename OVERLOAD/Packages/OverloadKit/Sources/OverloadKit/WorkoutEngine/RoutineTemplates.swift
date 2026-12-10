import Foundation

/// Plantilla de rutina predefinida, independiente de la persistencia.
public struct RoutineTemplate: Identifiable, Hashable, Sendable {
    public struct Item: Hashable, Sendable {
        public let exerciseID: String
        public let sets: Int
        public let repMin: Int
        public let repMax: Int
        public let rir: Double
        public let restSeconds: Int

        public init(_ exerciseID: String, _ sets: Int, _ repMin: Int, _ repMax: Int, rir: Double = 2, rest: Int = 120) {
            self.exerciseID = exerciseID
            self.sets = sets
            self.repMin = repMin
            self.repMax = repMax
            self.rir = rir
            self.restSeconds = rest
        }
    }

    public struct Day: Hashable, Sendable {
        public let name: L10n
        /// Día de la semana (1 = domingo … 7 = sábado).
        public let weekday: Int
        public let items: [Item]

        public init(_ name: L10n, weekday: Int, items: [Item]) {
            self.name = name
            self.weekday = weekday
            self.items = items
        }
    }

    public let id: String
    public let name: L10n
    public let summary: L10n
    public let weeks: Int
    /// Semanas de descarga (1 = primera semana).
    public let deloadWeeks: [Int]
    public let days: [Day]

    public var daysPerWeek: Int { days.count }
}

public enum RoutineTemplates {
    public static let all: [RoutineTemplate] = [sixDay, pushPullLegs, upperLower, fullBody, arnold, torsoLeg, strength, hypertrophy]

    // MARK: Bloques reutilizables

    static let pushItems: [RoutineTemplate.Item] = [
        .init("barbell_bench_press", 4, 6, 10, rest: 180),
        .init("incline_dumbbell_press", 3, 8, 12, rest: 150),
        .init("dumbbell_shoulder_press", 3, 8, 12, rest: 150),
        .init("dumbbell_lateral_raise", 4, 12, 20, rir: 1, rest: 75),
        .init("cable_fly", 3, 12, 15, rir: 1, rest: 90),
        .init("triceps_pushdown", 3, 10, 15, rir: 1, rest: 90),
        .init("overhead_cable_triceps_extension", 3, 10, 15, rir: 1, rest: 90)
    ]

    static let pullItems: [RoutineTemplate.Item] = [
        .init("pull_up", 4, 6, 10, rest: 150),
        .init("barbell_row", 4, 8, 10, rest: 150),
        .init("lat_pulldown", 3, 10, 12, rest: 120),
        .init("seated_cable_row", 3, 10, 12, rest: 120),
        .init("face_pull", 3, 12, 20, rir: 1, rest: 75),
        .init("barbell_curl", 3, 8, 12, rir: 1, rest: 90),
        .init("hammer_curl", 3, 10, 15, rir: 1, rest: 90)
    ]

    static let legItems: [RoutineTemplate.Item] = [
        .init("back_squat", 4, 6, 10, rest: 210),
        .init("romanian_deadlift", 3, 8, 12, rest: 180),
        .init("leg_press", 3, 10, 15, rest: 150),
        .init("lying_leg_curl", 3, 10, 15, rir: 1, rest: 90),
        .init("leg_extension", 3, 12, 15, rir: 1, rest: 90),
        .init("standing_calf_raise", 4, 10, 15, rir: 1, rest: 75),
        .init("cable_crunch", 3, 12, 15, rir: 1, rest: 75)
    ]

    static let legItemsB: [RoutineTemplate.Item] = [
        .init("hack_squat", 4, 8, 12, rest: 180),
        .init("hip_thrust", 4, 8, 12, rest: 150),
        .init("bulgarian_split_squat", 3, 8, 12, rest: 120),
        .init("seated_leg_curl", 3, 10, 15, rir: 1, rest: 90),
        .init("hip_adduction_machine", 3, 12, 15, rir: 1, rest: 75),
        .init("seated_calf_raise", 4, 12, 20, rir: 1, rest: 75),
        .init("hanging_leg_raise", 3, 10, 15, rir: 1, rest: 75)
    ]

    static let upperItems: [RoutineTemplate.Item] = [
        .init("barbell_bench_press", 4, 6, 10, rest: 180),
        .init("barbell_row", 4, 8, 10, rest: 150),
        .init("dumbbell_shoulder_press", 3, 8, 12, rest: 150),
        .init("lat_pulldown", 3, 10, 12, rest: 120),
        .init("dumbbell_lateral_raise", 3, 12, 20, rir: 1, rest: 75),
        .init("barbell_curl", 3, 10, 12, rir: 1, rest: 90),
        .init("triceps_pushdown", 3, 10, 15, rir: 1, rest: 90)
    ]

    static let upperItemsB: [RoutineTemplate.Item] = [
        .init("incline_barbell_press", 4, 8, 10, rest: 180),
        .init("chest_supported_row", 4, 8, 12, rest: 150),
        .init("machine_chest_press", 3, 10, 12, rest: 120),
        .init("pull_up", 3, 6, 10, rest: 150),
        .init("cable_lateral_raise", 3, 12, 20, rir: 1, rest: 75),
        .init("reverse_pec_deck", 3, 12, 20, rir: 1, rest: 75),
        .init("incline_dumbbell_curl", 3, 10, 12, rir: 1, rest: 90),
        .init("skull_crusher", 3, 10, 12, rir: 1, rest: 90)
    ]

    static let armItems: [RoutineTemplate.Item] = [
        .init("close_grip_bench_press", 3, 8, 10, rest: 150),
        .init("barbell_curl", 4, 8, 12, rir: 1, rest: 90),
        .init("skull_crusher", 3, 10, 12, rir: 1, rest: 90),
        .init("incline_dumbbell_curl", 3, 10, 12, rir: 1, rest: 90),
        .init("triceps_pushdown", 3, 12, 15, rir: 1, rest: 75),
        .init("hammer_curl", 3, 10, 15, rir: 1, rest: 75),
        .init("dumbbell_lateral_raise", 4, 12, 20, rir: 1, rest: 60),
        .init("wrist_curl", 3, 12, 20, rir: 1, rest: 60)
    ]

    // MARK: Plantillas

    /// Rutina de ejemplo de seis días solicitada como referencia.
    public static let sixDay = RoutineTemplate(
        id: "six_day",
        name: L10n("OVERLOAD 6 días", "OVERLOAD 6-day"),
        summary: L10n("Pecho-hombro-tríceps, piernas, espalda-bíceps, torso, brazos y piernas. Domingo de descanso.",
                      "Chest-shoulders-triceps, legs, back-biceps, upper, arms and legs. Sunday off."),
        weeks: 8,
        deloadWeeks: [8],
        days: [
            .init(L10n("Pectoral, hombros y tríceps", "Chest, shoulders & triceps"), weekday: 2, items: pushItems),
            .init(L10n("Piernas", "Legs"), weekday: 3, items: legItems),
            .init(L10n("Espalda, deltoides posterior y bíceps", "Back, rear delts & biceps"), weekday: 4, items: [
                .init("lat_pulldown", 4, 8, 12, rest: 150),
                .init("barbell_row", 4, 8, 10, rest: 150),
                .init("seated_cable_row", 3, 10, 12, rest: 120),
                .init("straight_arm_pulldown", 3, 12, 15, rir: 1, rest: 90),
                .init("reverse_pec_deck", 4, 12, 20, rir: 1, rest: 75),
                .init("barbell_curl", 3, 8, 12, rir: 1, rest: 90),
                .init("incline_dumbbell_curl", 3, 10, 12, rir: 1, rest: 90)
            ]),
            .init(L10n("Torso", "Upper body"), weekday: 5, items: upperItemsB),
            .init(L10n("Brazos", "Arms"), weekday: 6, items: armItems),
            .init(L10n("Piernas", "Legs"), weekday: 7, items: legItemsB)
        ]
    )

    public static let pushPullLegs = RoutineTemplate(
        id: "ppl",
        name: L10n("Push / Pull / Legs", "Push / Pull / Legs"),
        summary: L10n("Tres días que puedes repetir dos veces por semana.", "Three days you can run twice a week."),
        weeks: 6,
        deloadWeeks: [],
        days: [
            .init(L10n("Push", "Push"), weekday: 2, items: pushItems),
            .init(L10n("Pull", "Pull"), weekday: 4, items: pullItems),
            .init(L10n("Legs", "Legs"), weekday: 6, items: legItems)
        ]
    )

    public static let upperLower = RoutineTemplate(
        id: "upper_lower",
        name: L10n("Upper / Lower", "Upper / Lower"),
        summary: L10n("Cuatro días alternando tren superior e inferior.", "Four days alternating upper and lower body."),
        weeks: 6,
        deloadWeeks: [],
        days: [
            .init(L10n("Upper A", "Upper A"), weekday: 2, items: upperItems),
            .init(L10n("Lower A", "Lower A"), weekday: 3, items: legItems),
            .init(L10n("Upper B", "Upper B"), weekday: 5, items: upperItemsB),
            .init(L10n("Lower B", "Lower B"), weekday: 6, items: legItemsB)
        ]
    )

    public static let fullBody = RoutineTemplate(
        id: "full_body",
        name: L10n("Full Body", "Full Body"),
        summary: L10n("Tres sesiones de cuerpo completo, ideal para empezar.", "Three full-body sessions, ideal to get started."),
        weeks: 6,
        deloadWeeks: [],
        days: [
            .init(L10n("Full Body A", "Full Body A"), weekday: 2, items: [
                .init("back_squat", 3, 6, 10, rest: 180),
                .init("barbell_bench_press", 3, 6, 10, rest: 180),
                .init("barbell_row", 3, 8, 10, rest: 150),
                .init("dumbbell_lateral_raise", 3, 12, 20, rir: 1, rest: 75),
                .init("triceps_pushdown", 2, 10, 15, rir: 1, rest: 75),
                .init("plank", 3, 30, 60, rir: 1, rest: 60)
            ]),
            .init(L10n("Full Body B", "Full Body B"), weekday: 4, items: [
                .init("romanian_deadlift", 3, 8, 12, rest: 180),
                .init("overhead_press", 3, 6, 10, rest: 150),
                .init("lat_pulldown", 3, 10, 12, rest: 120),
                .init("leg_press", 3, 10, 15, rest: 150),
                .init("dumbbell_curl", 2, 10, 15, rir: 1, rest: 75),
                .init("cable_crunch", 3, 12, 15, rir: 1, rest: 60)
            ]),
            .init(L10n("Full Body C", "Full Body C"), weekday: 6, items: [
                .init("front_squat", 3, 6, 10, rest: 180),
                .init("incline_dumbbell_press", 3, 8, 12, rest: 150),
                .init("seated_cable_row", 3, 10, 12, rest: 120),
                .init("hip_thrust", 3, 8, 12, rest: 150),
                .init("face_pull", 3, 12, 20, rir: 1, rest: 75),
                .init("standing_calf_raise", 3, 10, 15, rir: 1, rest: 60)
            ])
        ]
    )

    public static let arnold = RoutineTemplate(
        id: "arnold",
        name: L10n("Arnold Split", "Arnold Split"),
        summary: L10n("Pecho y espalda, hombros y brazos, piernas.", "Chest & back, shoulders & arms, legs."),
        weeks: 6,
        deloadWeeks: [],
        days: [
            .init(L10n("Pecho y espalda", "Chest & back"), weekday: 2, items: [
                .init("barbell_bench_press", 4, 6, 10, rest: 180),
                .init("pull_up", 4, 6, 10, rest: 150),
                .init("incline_dumbbell_press", 3, 8, 12, rest: 150),
                .init("barbell_row", 3, 8, 10, rest: 150),
                .init("cable_fly", 3, 12, 15, rir: 1, rest: 90),
                .init("straight_arm_pulldown", 3, 12, 15, rir: 1, rest: 90)
            ]),
            .init(L10n("Hombros y brazos", "Shoulders & arms"), weekday: 3, items: [
                .init("overhead_press", 4, 6, 10, rest: 150),
                .init("dumbbell_lateral_raise", 4, 12, 20, rir: 1, rest: 75),
                .init("reverse_pec_deck", 3, 12, 20, rir: 1, rest: 75),
                .init("barbell_curl", 3, 8, 12, rir: 1, rest: 90),
                .init("skull_crusher", 3, 10, 12, rir: 1, rest: 90),
                .init("hammer_curl", 3, 10, 15, rir: 1, rest: 75),
                .init("triceps_pushdown", 3, 12, 15, rir: 1, rest: 75)
            ]),
            .init(L10n("Piernas", "Legs"), weekday: 4, items: legItems)
        ]
    )

    public static let torsoLeg = RoutineTemplate(
        id: "torso_pierna",
        name: L10n("Torso / Pierna", "Torso / Legs"),
        summary: L10n("Clásica división de cuatro días con énfasis en básicos.", "Classic four-day split built around the basics."),
        weeks: 6,
        deloadWeeks: [],
        days: [
            .init(L10n("Torso A", "Torso A"), weekday: 2, items: upperItems),
            .init(L10n("Pierna A", "Legs A"), weekday: 3, items: legItems),
            .init(L10n("Torso B", "Torso B"), weekday: 5, items: upperItemsB),
            .init(L10n("Pierna B", "Legs B"), weekday: 6, items: legItemsB)
        ]
    )

    public static let strength = RoutineTemplate(
        id: "strength",
        name: L10n("Fuerza básica", "Base strength"),
        summary: L10n("Tres días centrados en sentadilla, press banca, peso muerto y press militar con repeticiones bajas.",
                      "Three days centred on squat, bench, deadlift and overhead press with low reps."),
        weeks: 8,
        deloadWeeks: [4, 8],
        days: [
            .init(L10n("Fuerza A", "Strength A"), weekday: 2, items: [
                .init("back_squat", 5, 3, 5, rir: 2, rest: 240),
                .init("barbell_bench_press", 5, 3, 5, rir: 2, rest: 240),
                .init("barbell_row", 4, 5, 8, rest: 180),
                .init("plank", 3, 30, 60, rir: 1, rest: 60)
            ]),
            .init(L10n("Fuerza B", "Strength B"), weekday: 4, items: [
                .init("deadlift", 4, 2, 5, rir: 2, rest: 300),
                .init("overhead_press", 5, 3, 5, rir: 2, rest: 210),
                .init("pull_up", 4, 5, 8, rest: 180),
                .init("back_extension", 3, 8, 12, rest: 90)
            ]),
            .init(L10n("Fuerza C", "Strength C"), weekday: 6, items: [
                .init("front_squat", 4, 4, 6, rir: 2, rest: 210),
                .init("close_grip_bench_press", 4, 5, 8, rest: 180),
                .init("romanian_deadlift", 3, 6, 8, rest: 180),
                .init("barbell_curl", 3, 8, 12, rir: 1, rest: 90)
            ])
        ]
    )

    public static let hypertrophy = RoutineTemplate(
        id: "hypertrophy_12",
        name: L10n("Hipertrofia 12 semanas", "12-week hypertrophy"),
        summary: L10n("Cinco días con volumen moderado-alto y descargas en las semanas 6 y 12.",
                      "Five days of moderate-high volume with deloads on weeks 6 and 12."),
        weeks: 12,
        deloadWeeks: [6, 12],
        days: [
            .init(L10n("Push", "Push"), weekday: 2, items: pushItems),
            .init(L10n("Pull", "Pull"), weekday: 3, items: pullItems),
            .init(L10n("Piernas", "Legs"), weekday: 4, items: legItems),
            .init(L10n("Torso", "Upper body"), weekday: 6, items: upperItemsB),
            .init(L10n("Piernas y glúteos", "Legs & glutes"), weekday: 7, items: legItemsB)
        ]
    )
}
