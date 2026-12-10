import Foundation

// MARK: - Pecho

extension ExerciseCatalog {
    static let chest: [ExerciseDefinition] = [
        ExerciseDefinition(
            id: "barbell_bench_press",
            name: L10n("Press banca con barra", "Barbell Bench Press"),
            primary: .chest,
            secondary: [.frontDelts, .triceps],
            equipment: .barbell,
            pattern: .horizontalPush,
            difficulty: .intermediate,
            isCompound: true,
            summary: L10n("Empuje horizontal básico con barra para desarrollar el pectoral, con ayuda del deltoides anterior y el tríceps.", "The staple horizontal barbell press for building the chest, assisted by the front delts and triceps."),
            technique: [
                L10n("Túmbate con los ojos bajo la barra, retrae y deprime las escápulas y apoya firmemente los pies.", "Lie with your eyes under the bar, retract and depress your shoulder blades and plant your feet."),
                L10n("Baja la barra de forma controlada hasta la parte media del pecho con los codos a unos 45-70 grados del torso.", "Lower the bar under control to your mid chest with elbows about 45-70 degrees from your torso."),
                L10n("Empuja la barra hacia arriba y ligeramente hacia atrás hasta extender los codos sin perder la posición escapular.", "Press the bar up and slightly back until your elbows are extended without losing scapular position."),
            ],
            mistakes: [
                L10n("Rebotar la barra en el pecho o levantar los glúteos del banco.", "Bouncing the bar off the chest or lifting the glutes off the bench."),
                L10n("Abrir los codos a 90 grados y perder la retracción escapular.", "Flaring the elbows to 90 degrees and losing scapular retraction."),
            ],
            alternatives: ["dumbbell_bench_press", "machine_chest_press", "smith_bench_press"]
        ),
        ExerciseDefinition(
            id: "incline_barbell_press",
            name: L10n("Press inclinado con barra", "Incline Barbell Press"),
            primary: .chest,
            secondary: [.frontDelts, .triceps],
            equipment: .barbell,
            pattern: .horizontalPush,
            difficulty: .intermediate,
            isCompound: true,
            summary: L10n("Press en banco inclinado que enfatiza la porción clavicular del pectoral.", "An incline bench press that emphasizes the clavicular (upper) portion of the chest."),
            technique: [
                L10n("Ajusta el banco a 30-45 grados, retrae las escápulas y agarra la barra algo más abierto que los hombros.", "Set the bench to 30-45 degrees, retract your shoulder blades and grip the bar slightly wider than shoulder width."),
                L10n("Baja la barra controlada hasta la parte alta del pecho, cerca de las clavículas.", "Lower the bar under control to your upper chest, near the collarbones."),
                L10n("Empuja en vertical hasta extender los codos manteniendo el pecho alto.", "Press straight up until your elbows are extended, keeping your chest high."),
            ],
            mistakes: [
                L10n("Usar una inclinación excesiva que convierte el ejercicio en un press de hombros.", "Using too steep an incline, which turns the lift into a shoulder press."),
                L10n("Acortar el recorrido sin llegar al pecho.", "Cutting the range of motion short of the chest."),
            ],
            alternatives: ["incline_dumbbell_press", "smith_incline_press", "incline_machine_press"]
        ),
        ExerciseDefinition(
            id: "decline_barbell_press",
            name: L10n("Press declinado con barra", "Decline Barbell Press"),
            primary: .chest,
            secondary: [.triceps, .frontDelts],
            equipment: .barbell,
            pattern: .horizontalPush,
            difficulty: .intermediate,
            isCompound: true,
            summary: L10n("Press en banco declinado que enfatiza la porción esternocostal inferior del pectoral.", "A decline bench press that emphasizes the lower sternocostal portion of the chest."),
            technique: [
                L10n("Fija las piernas en el banco declinado y retrae las escápulas antes de sacar la barra.", "Lock your legs into the decline bench and retract your shoulder blades before unracking."),
                L10n("Baja la barra controlada hasta la parte baja del pecho.", "Lower the bar under control to your lower chest."),
                L10n("Empuja hasta extender los codos sin bloquearlos con brusquedad.", "Press until your elbows are extended without slamming into lockout."),
            ],
            mistakes: [
                L10n("Bajar la barra hacia el cuello en lugar de hacia la parte baja del pecho.", "Lowering the bar toward the neck instead of the lower chest."),
                L10n("Entrenar sin ayudante o sin topes de seguridad con cargas altas.", "Training without a spotter or safeties when using heavy loads."),
            ],
            alternatives: ["barbell_bench_press", "dips", "dumbbell_bench_press"]
        ),
        ExerciseDefinition(
            id: "dumbbell_bench_press",
            name: L10n("Press banca con mancuernas", "Dumbbell Bench Press"),
            primary: .chest,
            secondary: [.frontDelts, .triceps],
            equipment: .dumbbell,
            pattern: .horizontalPush,
            difficulty: .beginner,
            isCompound: true,
            summary: L10n("Press horizontal con mancuernas que permite mayor recorrido y trabajo independiente de cada brazo.", "A horizontal dumbbell press that allows a longer range of motion and independent work for each arm."),
            technique: [
                L10n("Túmbate con las mancuernas a la altura del pecho, escápulas retraídas y pies firmes.", "Lie back with the dumbbells at chest level, shoulder blades retracted and feet planted."),
                L10n("Empuja las mancuernas hacia arriba acercándolas ligeramente sin que choquen.", "Press the dumbbells up, bringing them slightly together without clanking them."),
                L10n("Baja de forma controlada hasta sentir estiramiento en el pectoral, con los codos por debajo del nivel del banco.", "Lower under control until you feel a stretch in the chest, elbows dipping just below bench level."),
            ],
            mistakes: [
                L10n("Recortar la bajada y perder el estiramiento del pectoral.", "Shortening the descent and losing the stretch on the chest."),
                L10n("Dejar que las muñecas se doblen hacia atrás bajo la carga.", "Letting the wrists bend backward under the load."),
            ],
            alternatives: ["barbell_bench_press", "machine_chest_press", "push_up"]
        ),
        ExerciseDefinition(
            id: "incline_dumbbell_press",
            name: L10n("Press inclinado con mancuernas", "Incline Dumbbell Press"),
            primary: .chest,
            secondary: [.frontDelts, .triceps],
            equipment: .dumbbell,
            pattern: .horizontalPush,
            difficulty: .beginner,
            isCompound: true,
            summary: L10n("Press inclinado con mancuernas para la parte superior del pectoral con gran recorrido.", "An incline dumbbell press for the upper chest with a long range of motion."),
            technique: [
                L10n("Coloca el banco a 30-45 grados y sube las mancuernas a los hombros con las escápulas retraídas.", "Set the bench to 30-45 degrees and bring the dumbbells to your shoulders with shoulder blades retracted."),
                L10n("Empuja hacia arriba hasta casi extender los codos, sin perder el pecho alto.", "Press up until your elbows are nearly extended, keeping your chest high."),
                L10n("Baja lentamente hasta que las mancuernas queden a los lados de la parte alta del pecho.", "Lower slowly until the dumbbells sit beside your upper chest."),
            ],
            mistakes: [
                L10n("Inclinar demasiado el banco y trasladar el trabajo al deltoides.", "Setting the bench too steep and shifting the work to the delts."),
                L10n("Arquear en exceso la zona lumbar para convertirlo en un press plano.", "Over-arching the lower back to turn it into a flat press."),
            ],
            alternatives: ["incline_barbell_press", "smith_incline_press", "low_to_high_cable_fly"]
        ),
        ExerciseDefinition(
            id: "machine_chest_press",
            name: L10n("Press de pecho en máquina", "Machine Chest Press"),
            primary: .chest,
            secondary: [.frontDelts, .triceps],
            equipment: .machine,
            pattern: .horizontalPush,
            difficulty: .beginner,
            isCompound: true,
            summary: L10n("Press guiado en máquina que permite acercarse al fallo con seguridad y estabilidad.", "A guided machine press that lets you train close to failure safely and with stability."),
            technique: [
                L10n("Ajusta el asiento para que los agarres queden a la altura de la parte media del pecho.", "Adjust the seat so the handles line up with your mid chest."),
                L10n("Con la espalda apoyada y las escápulas retraídas, empuja hasta extender los codos.", "With your back against the pad and shoulder blades retracted, press until your elbows are extended."),
                L10n("Vuelve despacio hasta notar estiramiento en el pectoral sin apoyar las placas.", "Return slowly until you feel a chest stretch without letting the plates rest."),
            ],
            mistakes: [
                L10n("Colocar el asiento demasiado bajo, con los agarres a la altura de los hombros.", "Setting the seat too low so the handles sit at shoulder height."),
                L10n("Despegar los hombros del respaldo al empujar.", "Rolling the shoulders off the pad as you press."),
            ],
            alternatives: ["barbell_bench_press", "dumbbell_bench_press", "smith_bench_press"]
        ),
        ExerciseDefinition(
            id: "incline_machine_press",
            name: L10n("Press inclinado en máquina", "Incline Machine Press"),
            primary: .chest,
            secondary: [.frontDelts, .triceps],
            equipment: .machine,
            pattern: .horizontalPush,
            difficulty: .beginner,
            isCompound: true,
            summary: L10n("Press inclinado guiado para la parte superior del pectoral con mucha estabilidad.", "A guided incline press for the upper chest with high stability."),
            technique: [
                L10n("Ajusta el asiento para que los agarres queden a la altura de la parte alta del pecho.", "Adjust the seat so the handles line up with your upper chest."),
                L10n("Empuja siguiendo la trayectoria de la máquina hasta extender los codos.", "Press along the machine path until your elbows are extended."),
                L10n("Regresa de forma controlada buscando el máximo estiramiento cómodo.", "Return under control to the deepest comfortable stretch."),
            ],
            mistakes: [
                L10n("Encoger los hombros hacia las orejas durante el empuje.", "Shrugging the shoulders toward the ears while pressing."),
                L10n("Hacer repeticiones parciales con demasiada carga.", "Doing partial reps with too much weight."),
            ],
            alternatives: ["incline_dumbbell_press", "incline_barbell_press", "smith_incline_press"]
        ),
        ExerciseDefinition(
            id: "smith_bench_press",
            name: L10n("Press banca en multipower", "Smith Machine Bench Press"),
            primary: .chest,
            secondary: [.frontDelts, .triceps],
            equipment: .smith,
            pattern: .horizontalPush,
            difficulty: .beginner,
            isCompound: true,
            summary: L10n("Press banca en máquina Smith con trayectoria guiada, útil para entrenar cerca del fallo sin ayudante.", "A bench press on the Smith machine with a guided path, useful for training near failure without a spotter."),
            technique: [
                L10n("Coloca el banco de modo que la barra baje a la parte media del pecho.", "Position the bench so the bar comes down to your mid chest."),
                L10n("Retrae las escápulas, desbloquea la barra y bájala de forma controlada.", "Retract your shoulder blades, unlock the bar and lower it under control."),
                L10n("Empuja hasta extender los codos y gira la barra para bloquearla al terminar.", "Press until your elbows are extended and rotate the bar to rack it when finished."),
            ],
            mistakes: [
                L10n("Colocar mal el banco y bajar la barra hacia el cuello.", "Misplacing the bench so the bar descends toward the neck."),
                L10n("No ajustar los topes de seguridad.", "Not setting the safety stops."),
            ],
            alternatives: ["barbell_bench_press", "machine_chest_press", "dumbbell_bench_press"]
        ),
        ExerciseDefinition(
            id: "smith_incline_press",
            name: L10n("Press inclinado en multipower", "Smith Machine Incline Press"),
            primary: .chest,
            secondary: [.frontDelts, .triceps],
            equipment: .smith,
            pattern: .horizontalPush,
            difficulty: .beginner,
            isCompound: true,
            summary: L10n("Press inclinado en máquina Smith para la parte superior del pectoral con trayectoria estable.", "An incline press on the Smith machine for the upper chest with a stable bar path."),
            technique: [
                L10n("Ajusta el banco a 30-45 grados de modo que la barra baje a la parte alta del pecho.", "Set the bench to 30-45 degrees so the bar comes down to your upper chest."),
                L10n("Baja la barra controlada con los codos ligeramente por delante de la línea de los hombros.", "Lower the bar under control with your elbows slightly in front of the shoulder line."),
                L10n("Empuja hasta extender los codos manteniendo las escápulas retraídas.", "Press until your elbows are extended, keeping the shoulder blades retracted."),
            ],
            mistakes: [
                L10n("Situar el banco demasiado adelantado o atrasado respecto a la barra.", "Placing the bench too far forward or back relative to the bar."),
                L10n("Perder el pecho alto y adelantar los hombros al empujar.", "Losing the high chest and rolling the shoulders forward as you press."),
            ],
            alternatives: ["incline_barbell_press", "incline_dumbbell_press", "incline_machine_press"]
        ),
        ExerciseDefinition(
            id: "cable_fly",
            name: L10n("Cruce de poleas", "Cable Fly"),
            primary: .chest,
            secondary: [],
            equipment: .cable,
            pattern: .horizontalPush,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Aducción horizontal del hombro en poleas con tensión constante sobre el pectoral.", "Horizontal shoulder adduction on cables with constant tension on the chest."),
            technique: [
                L10n("Coloca las poleas a la altura de los hombros, da un paso adelante y mantén los codos ligeramente flexionados.", "Set the pulleys at shoulder height, step forward and keep a slight bend in your elbows."),
                L10n("Junta las manos delante del pecho describiendo un arco, sin cambiar el ángulo del codo.", "Bring your hands together in front of your chest in an arc without changing the elbow angle."),
                L10n("Abre los brazos de forma controlada hasta sentir estiramiento en el pectoral.", "Open your arms under control until you feel a stretch across the chest."),
            ],
            mistakes: [
                L10n("Flexionar y extender los codos convirtiendo el gesto en un press.", "Bending and extending the elbows, turning the movement into a press."),
                L10n("Usar demasiado peso e impulsarse con el torso.", "Using too much weight and heaving with the torso."),
            ],
            alternatives: ["pec_deck", "dumbbell_fly", "low_to_high_cable_fly"]
        ),
        ExerciseDefinition(
            id: "low_to_high_cable_fly",
            name: L10n("Cruce de poleas de abajo arriba", "Low-to-High Cable Fly"),
            primary: .chest,
            secondary: [.frontDelts],
            equipment: .cable,
            pattern: .horizontalPush,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Cruce desde polea baja que enfatiza la porción clavicular del pectoral.", "A fly from the low pulleys that emphasizes the clavicular portion of the chest."),
            technique: [
                L10n("Coloca las poleas en la posición más baja y sujeta los agarres con las palmas hacia delante.", "Set the pulleys to the lowest position and hold the handles with palms facing forward."),
                L10n("Eleva las manos en arco hasta juntarlas a la altura de la barbilla, con los codos ligeramente flexionados.", "Sweep your hands up in an arc until they meet at chin height, elbows slightly bent."),
                L10n("Desciende lentamente hasta que las manos queden junto a las caderas.", "Lower slowly until your hands are beside your hips."),
            ],
            mistakes: [
                L10n("Encoger los hombros al elevar los brazos.", "Shrugging the shoulders as the arms rise."),
                L10n("Tirar con los bíceps flexionando los codos.", "Pulling with the biceps by bending the elbows."),
            ],
            alternatives: ["incline_dumbbell_press", "cable_fly", "pec_deck"]
        ),
        ExerciseDefinition(
            id: "pec_deck",
            name: L10n("Contractora de pecho", "Pec Deck Fly"),
            primary: .chest,
            secondary: [],
            equipment: .machine,
            pattern: .horizontalPush,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Aperturas guiadas en máquina que aíslan el pectoral con una resistencia estable.", "Guided machine flyes that isolate the chest with stable resistance."),
            technique: [
                L10n("Ajusta el asiento para que los agarres queden a la altura del pecho y los codos ligeramente flexionados.", "Adjust the seat so the handles are at chest height with elbows slightly bent."),
                L10n("Junta los brazos por delante del pecho apretando el pectoral un instante.", "Bring your arms together in front of your chest, squeezing the pecs briefly."),
                L10n("Abre de forma controlada hasta un estiramiento cómodo sin que las placas se apoyen.", "Open under control to a comfortable stretch without letting the plates touch down."),
            ],
            mistakes: [
                L10n("Adelantar los hombros y despegar la espalda del respaldo.", "Rolling the shoulders forward and coming off the back pad."),
                L10n("Abrir más allá del rango cómodo del hombro.", "Opening beyond the comfortable range of the shoulder."),
            ],
            alternatives: ["cable_fly", "dumbbell_fly", "low_to_high_cable_fly"]
        ),
        ExerciseDefinition(
            id: "dumbbell_fly",
            name: L10n("Aperturas con mancuernas", "Dumbbell Fly"),
            primary: .chest,
            secondary: [],
            equipment: .dumbbell,
            pattern: .horizontalPush,
            difficulty: .intermediate,
            isCompound: false,
            summary: L10n("Aperturas en banco con mancuernas que cargan el pectoral en posición de estiramiento.", "Bench flyes with dumbbells that load the chest in the stretched position."),
            technique: [
                L10n("Túmbate con las mancuernas sobre el pecho, palmas enfrentadas y codos ligeramente flexionados.", "Lie with the dumbbells over your chest, palms facing each other and elbows slightly bent."),
                L10n("Abre los brazos en arco hasta notar un estiramiento claro en el pectoral.", "Open your arms in an arc until you feel a clear stretch in the chest."),
                L10n("Vuelve a subir por el mismo arco sin que las mancuernas lleguen a tocarse.", "Return along the same arc without letting the dumbbells touch."),
            ],
            mistakes: [
                L10n("Bajar demasiado con cargas altas y forzar la articulación del hombro.", "Going too deep with heavy loads and straining the shoulder joint."),
                L10n("Estirar por completo los codos durante la bajada.", "Fully straightening the elbows on the way down."),
            ],
            alternatives: ["cable_fly", "pec_deck", "dumbbell_bench_press"]
        ),
        ExerciseDefinition(
            id: "dips",
            name: L10n("Fondos en paralelas", "Dips"),
            primary: .chest,
            secondary: [.triceps, .frontDelts],
            equipment: .bodyweight,
            pattern: .verticalPush,
            difficulty: .intermediate,
            isCompound: true,
            summary: L10n("Empuje con el peso corporal en paralelas para la parte baja del pectoral y el tríceps.", "A bodyweight press on parallel bars for the lower chest and triceps."),
            technique: [
                L10n("Sujétate en las paralelas con los brazos extendidos e inclina el torso ligeramente hacia delante.", "Support yourself on the bars with arms extended and lean your torso slightly forward."),
                L10n("Desciende flexionando los codos hasta que los hombros queden a la altura de los codos o algo por debajo.", "Lower by bending your elbows until your shoulders are level with or just below your elbows."),
                L10n("Empuja hasta extender los codos sin encoger los hombros.", "Press up until your elbows are extended without shrugging your shoulders."),
            ],
            mistakes: [
                L10n("Bajar más de lo que permite la movilidad del hombro.", "Descending deeper than your shoulder mobility allows."),
                L10n("Balancear las piernas para ganar impulso.", "Swinging the legs to gain momentum."),
            ],
            alternatives: ["decline_barbell_press", "close_grip_bench_press", "push_up"]
        ),
        ExerciseDefinition(
            id: "push_up",
            name: L10n("Flexiones", "Push-Up"),
            primary: .chest,
            secondary: [.triceps, .frontDelts],
            equipment: .bodyweight,
            pattern: .horizontalPush,
            difficulty: .beginner,
            isCompound: true,
            summary: L10n("Empuje horizontal con el peso corporal que trabaja pectoral, tríceps y deltoides anterior.", "A bodyweight horizontal press that works the chest, triceps and front delts."),
            technique: [
                L10n("Apoya las manos algo más abiertas que los hombros y forma una línea recta de cabeza a talones.", "Place your hands slightly wider than your shoulders and form a straight line from head to heels."),
                L10n("Baja el pecho hasta casi tocar el suelo con los codos a unos 45 grados del torso.", "Lower your chest until it nearly touches the floor with elbows about 45 degrees from your torso."),
                L10n("Empuja el suelo hasta extender los codos manteniendo el abdomen firme.", "Push the floor away until your elbows are extended, keeping your abs braced."),
            ],
            mistakes: [
                L10n("Dejar caer la cadera o elevar los glúteos.", "Letting the hips sag or piking the glutes up."),
                L10n("Hacer medio recorrido sin acercar el pecho al suelo.", "Doing half reps without bringing the chest near the floor."),
            ],
            alternatives: ["dumbbell_bench_press", "machine_chest_press", "band_chest_press"]
        ),
        ExerciseDefinition(
            id: "band_chest_press",
            name: L10n("Press de pecho con banda", "Band Chest Press"),
            primary: .chest,
            secondary: [.frontDelts, .triceps],
            equipment: .band,
            pattern: .horizontalPush,
            difficulty: .beginner,
            isCompound: true,
            summary: L10n("Press horizontal con banda elástica, práctico para casa, viajes o calentamiento.", "A horizontal press with a resistance band, handy for home, travel or warm-ups."),
            technique: [
                L10n("Ancla la banda detrás de ti a la altura del pecho y sujeta un extremo en cada mano.", "Anchor the band behind you at chest height and hold one end in each hand."),
                L10n("Empuja hacia delante hasta extender los codos, con una pierna adelantada para ganar estabilidad.", "Press forward until your elbows are extended, with one leg forward for stability."),
                L10n("Regresa despacio resistiendo la tensión de la banda.", "Return slowly, resisting the band tension."),
            ],
            mistakes: [
                L10n("Dejar que la banda devuelva las manos de golpe.", "Letting the band snap your hands back."),
                L10n("Colocarse demasiado cerca del anclaje y quedarse sin tensión al inicio.", "Standing too close to the anchor and having no tension at the start."),
            ],
            alternatives: ["push_up", "cable_fly", "machine_chest_press"]
        ),
        ExerciseDefinition(
            id: "kettlebell_floor_press",
            name: L10n("Press de suelo con kettlebells", "Kettlebell Floor Press"),
            primary: .chest,
            secondary: [.triceps, .frontDelts],
            equipment: .kettlebell,
            pattern: .horizontalPush,
            difficulty: .beginner,
            isCompound: true,
            summary: L10n("Press tumbado en el suelo con kettlebells, con recorrido limitado y amable con los hombros.", "A press lying on the floor with kettlebells, with a limited range that is easy on the shoulders."),
            technique: [
                L10n("Túmbate en el suelo con las rodillas flexionadas y una kettlebell en cada mano apoyada sobre el antebrazo.", "Lie on the floor with knees bent and a kettlebell in each hand resting on the forearm."),
                L10n("Empuja hacia arriba hasta extender los codos manteniendo las muñecas rectas.", "Press up until your elbows are extended, keeping your wrists straight."),
                L10n("Baja hasta que los tríceps toquen suavemente el suelo y haz una breve pausa.", "Lower until your triceps lightly touch the floor and pause briefly."),
            ],
            mistakes: [
                L10n("Dejar caer los codos contra el suelo.", "Dropping the elbows onto the floor."),
                L10n("Doblar las muñecas hacia atrás por el peso de la kettlebell.", "Letting the wrists bend back under the kettlebell."),
            ],
            alternatives: ["dumbbell_bench_press", "push_up", "close_grip_bench_press"]
        ),
    ]
}
