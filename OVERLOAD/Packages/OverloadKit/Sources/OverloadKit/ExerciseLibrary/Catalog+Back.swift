import Foundation

// MARK: - Espalda

extension ExerciseCatalog {
    static let back: [ExerciseDefinition] = [
        ExerciseDefinition(
            id: "pull_up",
            name: L10n("Dominadas", "Pull-Up"),
            primary: .lats,
            secondary: [.biceps, .rearDelts],
            equipment: .bodyweight,
            pattern: .verticalPull,
            difficulty: .intermediate,
            isCompound: true,
            summary: L10n("Tracción vertical con agarre prono y peso corporal, básica para el desarrollo del dorsal.", "A bodyweight vertical pull with an overhand grip, a staple for lat development."),
            technique: [
                L10n("Cuélgate de la barra con agarre prono algo más abierto que los hombros y los brazos extendidos.", "Hang from the bar with an overhand grip slightly wider than your shoulders and arms extended."),
                L10n("Inicia deprimiendo las escápulas y tira llevando los codos hacia las costillas hasta pasar la barbilla sobre la barra.", "Start by depressing your shoulder blades and pull your elbows toward your ribs until your chin clears the bar."),
                L10n("Desciende de forma controlada hasta extender por completo los brazos.", "Lower under control until your arms are fully extended."),
            ],
            mistakes: [
                L10n("Balancearse o impulsarse con las piernas.", "Swinging or kipping with the legs."),
                L10n("No extender los brazos abajo y hacer medio recorrido.", "Not extending the arms at the bottom and doing half reps."),
            ],
            alternatives: ["lat_pulldown", "chin_up", "band_lat_pulldown"]
        ),
        ExerciseDefinition(
            id: "chin_up",
            name: L10n("Dominadas supinas", "Chin-Up"),
            primary: .lats,
            secondary: [.biceps],
            equipment: .bodyweight,
            pattern: .verticalPull,
            difficulty: .intermediate,
            isCompound: true,
            summary: L10n("Dominada con agarre supino que añade mayor implicación del bíceps.", "A pull-up with an underhand grip that adds more biceps involvement."),
            technique: [
                L10n("Cuélgate con agarre supino a la anchura de los hombros y los brazos extendidos.", "Hang with an underhand, shoulder-width grip and arms extended."),
                L10n("Tira llevando los codos hacia abajo y atrás hasta que la barbilla supere la barra.", "Pull your elbows down and back until your chin clears the bar."),
                L10n("Baja lentamente hasta la extensión completa.", "Lower slowly to full extension."),
            ],
            mistakes: [
                L10n("Adelantar los hombros en la parte alta.", "Rolling the shoulders forward at the top."),
                L10n("Soltarse de golpe en la bajada.", "Dropping quickly on the way down."),
            ],
            alternatives: ["pull_up", "lat_pulldown", "neutral_grip_lat_pulldown"]
        ),
        ExerciseDefinition(
            id: "lat_pulldown",
            name: L10n("Jalón al pecho", "Lat Pulldown"),
            primary: .lats,
            secondary: [.biceps, .rearDelts],
            equipment: .cable,
            pattern: .verticalPull,
            difficulty: .beginner,
            isCompound: true,
            summary: L10n("Tracción vertical en polea alta para el dorsal, fácil de graduar en carga.", "A vertical pull on the high pulley for the lats that is easy to load progressively."),
            technique: [
                L10n("Siéntate con los muslos fijados, agarra la barra en pronación algo más abierto que los hombros.", "Sit with your thighs secured and take an overhand grip slightly wider than your shoulders."),
                L10n("Lleva la barra a la parte alta del pecho dirigiendo los codos hacia abajo, con el torso apenas inclinado atrás.", "Pull the bar to your upper chest, driving your elbows down with only a slight lean back."),
                L10n("Deja subir la barra de forma controlada hasta estirar por completo el dorsal.", "Let the bar rise under control until your lats are fully stretched."),
            ],
            mistakes: [
                L10n("Inclinarse mucho hacia atrás y tirar con impulso.", "Leaning far back and pulling with momentum."),
                L10n("Llevar la barra detrás de la nuca.", "Pulling the bar behind the neck."),
            ],
            alternatives: ["pull_up", "neutral_grip_lat_pulldown", "band_lat_pulldown"]
        ),
        ExerciseDefinition(
            id: "neutral_grip_lat_pulldown",
            name: L10n("Jalón al pecho con agarre neutro", "Neutral-Grip Lat Pulldown"),
            primary: .lats,
            secondary: [.biceps],
            equipment: .cable,
            pattern: .verticalPull,
            difficulty: .beginner,
            isCompound: true,
            summary: L10n("Jalón con agarre neutro cerrado, cómodo para hombros y codos y con gran recorrido del dorsal.", "A pulldown with a close neutral grip that is easy on the shoulders and elbows with a long lat range."),
            technique: [
                L10n("Coloca un agarre neutro en la polea alta y siéntate con los muslos fijados.", "Attach a neutral-grip handle to the high pulley and sit with your thighs secured."),
                L10n("Tira llevando los codos hacia las caderas hasta que el agarre llegue a la parte alta del pecho.", "Pull your elbows toward your hips until the handle reaches your upper chest."),
                L10n("Extiende los brazos despacio dejando que las escápulas se eleven.", "Extend your arms slowly, letting your shoulder blades rise."),
            ],
            mistakes: [
                L10n("Encorvar la espalda y cerrar el pecho al tirar.", "Rounding the back and collapsing the chest as you pull."),
                L10n("Recortar el estiramiento en la parte alta.", "Cutting the stretch short at the top."),
            ],
            alternatives: ["lat_pulldown", "chin_up", "straight_arm_pulldown"]
        ),
        ExerciseDefinition(
            id: "band_lat_pulldown",
            name: L10n("Jalón con banda", "Band Lat Pulldown"),
            primary: .lats,
            secondary: [.biceps],
            equipment: .band,
            pattern: .verticalPull,
            difficulty: .beginner,
            isCompound: true,
            summary: L10n("Jalón con banda elástica anclada en alto, alternativa sencilla sin máquinas.", "A pulldown with a band anchored overhead, a simple machine-free alternative."),
            technique: [
                L10n("Ancla la banda en un punto alto y arrodíllate sujetando los extremos con los brazos extendidos.", "Anchor the band high and kneel, holding the ends with your arms extended."),
                L10n("Tira llevando los codos hacia las costillas y junta las escápulas abajo.", "Pull your elbows toward your ribs and squeeze your shoulder blades down."),
                L10n("Vuelve lentamente hasta estirar por completo los brazos.", "Return slowly until your arms are fully stretched."),
            ],
            mistakes: [
                L10n("Colocarse demasiado cerca del anclaje y perder tensión.", "Setting up too close to the anchor and losing tension."),
                L10n("Tirar solo con los brazos sin mover las escápulas.", "Pulling only with the arms without moving the shoulder blades."),
            ],
            alternatives: ["lat_pulldown", "pull_up", "straight_arm_pulldown"]
        ),
        ExerciseDefinition(
            id: "straight_arm_pulldown",
            name: L10n("Pullover en polea alta", "Straight-Arm Pulldown"),
            primary: .lats,
            secondary: [],
            equipment: .cable,
            pattern: .verticalPull,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Extensión de hombro con brazos casi rectos que aísla el dorsal sin fatigar el bíceps.", "Shoulder extension with nearly straight arms that isolates the lats without tiring the biceps."),
            technique: [
                L10n("De pie frente a la polea alta, sujeta la barra o la cuerda con los brazos extendidos e inclina ligeramente el torso.", "Stand facing the high pulley, hold the bar or rope with arms extended and lean your torso slightly forward."),
                L10n("Lleva el agarre hacia los muslos describiendo un arco, sin flexionar más los codos.", "Sweep the handle down to your thighs in an arc without bending the elbows further."),
                L10n("Regresa de forma controlada hasta que las manos queden por encima de la cabeza.", "Return under control until your hands are above head height."),
            ],
            mistakes: [
                L10n("Flexionar los codos y convertirlo en una extensión de tríceps.", "Bending the elbows and turning it into a triceps pushdown."),
                L10n("Balancear el torso para mover la carga.", "Rocking the torso to move the weight."),
            ],
            alternatives: ["lat_pulldown", "neutral_grip_lat_pulldown", "band_lat_pulldown"]
        ),
        ExerciseDefinition(
            id: "barbell_row",
            name: L10n("Remo con barra", "Barbell Row"),
            primary: .lats,
            secondary: [.traps, .rearDelts, .biceps],
            equipment: .barbell,
            pattern: .horizontalPull,
            difficulty: .intermediate,
            isCompound: true,
            summary: L10n("Tracción horizontal con barra y torso inclinado para dar densidad a toda la espalda.", "A bent-over horizontal barbell pull that builds the whole back."),
            technique: [
                L10n("Con la barra en las manos, flexiona la cadera hasta inclinar el torso entre 30 y 45 grados respecto al suelo, espalda neutra.", "Holding the bar, hinge at the hips until your torso is about 30-45 degrees from the floor with a neutral spine."),
                L10n("Tira de la barra hacia el abdomen llevando los codos atrás y juntando las escápulas.", "Pull the bar to your abdomen, driving your elbows back and squeezing your shoulder blades."),
                L10n("Baja la barra controlada hasta extender los brazos sin perder la posición del torso.", "Lower the bar under control until your arms are extended without losing torso position."),
            ],
            mistakes: [
                L10n("Redondear la zona lumbar.", "Rounding the lower back."),
                L10n("Erguir el torso en cada repetición para ayudarse con impulso.", "Standing up on every rep to cheat with momentum."),
            ],
            alternatives: ["t_bar_row", "chest_supported_row", "seated_cable_row"]
        ),
        ExerciseDefinition(
            id: "dumbbell_row",
            name: L10n("Remo con mancuerna a una mano", "One-Arm Dumbbell Row"),
            primary: .lats,
            secondary: [.traps, .rearDelts, .biceps],
            equipment: .dumbbell,
            pattern: .horizontalPull,
            difficulty: .beginner,
            isCompound: true,
            loadKind: .singleImplement,
            summary: L10n("Remo unilateral con apoyo en banco que permite gran recorrido y corregir desequilibrios.", "A unilateral row supported on a bench that allows a long range and helps fix imbalances."),
            technique: [
                L10n("Apoya una mano y la rodilla del mismo lado en el banco, con la espalda neutra y paralela al suelo.", "Place one hand and the same-side knee on the bench with a neutral back parallel to the floor."),
                L10n("Tira de la mancuerna hacia la cadera manteniendo el codo cerca del cuerpo.", "Pull the dumbbell toward your hip, keeping your elbow close to your body."),
                L10n("Baja hasta extender el brazo y dejar que la escápula se estire.", "Lower until your arm is extended and your shoulder blade stretches forward."),
            ],
            mistakes: [
                L10n("Rotar el torso para subir la mancuerna.", "Twisting the torso to lift the dumbbell."),
                L10n("Tirar hacia el hombro en lugar de hacia la cadera.", "Pulling toward the shoulder instead of the hip."),
            ],
            alternatives: ["kettlebell_row", "seated_cable_row", "chest_supported_row"]
        ),
        ExerciseDefinition(
            id: "kettlebell_row",
            name: L10n("Remo con kettlebell a una mano", "One-Arm Kettlebell Row"),
            primary: .lats,
            secondary: [.traps, .rearDelts, .biceps],
            equipment: .kettlebell,
            pattern: .horizontalPull,
            difficulty: .beginner,
            isCompound: true,
            loadKind: .singleImplement,
            summary: L10n("Remo unilateral con kettlebell, con el centro de masa por debajo de la mano.", "A unilateral kettlebell row, with the center of mass hanging below the hand."),
            technique: [
                L10n("Adopta una postura de zancada con el torso inclinado y la mano libre apoyada en el muslo o en un banco.", "Take a staggered stance with your torso inclined and your free hand on your thigh or a bench."),
                L10n("Tira de la kettlebell hacia la cadera llevando el codo atrás.", "Pull the kettlebell toward your hip, driving your elbow back."),
                L10n("Desciende controlando hasta extender el brazo por completo.", "Lower under control until your arm is fully extended."),
            ],
            mistakes: [
                L10n("Encoger el hombro hacia la oreja al tirar.", "Shrugging the shoulder toward the ear as you pull."),
                L10n("Perder la espalda neutra al final de la serie.", "Losing the neutral spine late in the set."),
            ],
            alternatives: ["dumbbell_row", "seated_cable_row", "inverted_row"]
        ),
        ExerciseDefinition(
            id: "seated_cable_row",
            name: L10n("Remo sentado en polea baja", "Seated Cable Row"),
            primary: .lats,
            secondary: [.traps, .rearDelts, .biceps],
            equipment: .cable,
            pattern: .horizontalPull,
            difficulty: .beginner,
            isCompound: true,
            summary: L10n("Remo horizontal en polea con tensión constante para dorsal y zona media de la espalda.", "A horizontal cable row with constant tension for the lats and mid back."),
            technique: [
                L10n("Siéntate con los pies en la plataforma, rodillas ligeramente flexionadas y espalda erguida.", "Sit with your feet on the platform, knees slightly bent and back upright."),
                L10n("Tira del agarre hacia el abdomen llevando los codos atrás y juntando las escápulas.", "Pull the handle to your abdomen, driving your elbows back and squeezing your shoulder blades."),
                L10n("Extiende los brazos despacio dejando que las escápulas se separen sin redondear la zona lumbar.", "Extend your arms slowly, letting your shoulder blades spread without rounding the lower back."),
            ],
            mistakes: [
                L10n("Balancear el torso adelante y atrás para mover más peso.", "Rocking the torso back and forth to move more weight."),
                L10n("Encoger los hombros al final del recorrido.", "Shrugging the shoulders at the end of the pull."),
            ],
            alternatives: ["barbell_row", "chest_supported_row", "dumbbell_row"]
        ),
        ExerciseDefinition(
            id: "t_bar_row",
            name: L10n("Remo en barra T", "T-Bar Row"),
            primary: .lats,
            secondary: [.traps, .rearDelts, .biceps],
            equipment: .barbell,
            pattern: .horizontalPull,
            difficulty: .intermediate,
            isCompound: true,
            summary: L10n("Remo con barra anclada por un extremo que permite cargas altas con agarre neutro.", "A row with the bar anchored at one end that allows heavy loads with a neutral grip."),
            technique: [
                L10n("Colócate a horcajadas sobre la barra, flexiona la cadera con la espalda neutra y sujeta el agarre.", "Straddle the bar, hinge at the hips with a neutral spine and take the handle."),
                L10n("Tira hacia la parte baja del pecho llevando los codos atrás.", "Pull toward your lower chest, driving your elbows back."),
                L10n("Baja controlando hasta extender los brazos sin apoyar los discos.", "Lower under control until your arms are extended without resting the plates."),
            ],
            mistakes: [
                L10n("Redondear la espalda al bajar la carga.", "Rounding the back as the weight lowers."),
                L10n("Usar discos muy grandes que recortan el recorrido.", "Using very large plates that shorten the range of motion."),
            ],
            alternatives: ["barbell_row", "chest_supported_row", "seated_cable_row"]
        ),
        ExerciseDefinition(
            id: "chest_supported_row",
            name: L10n("Remo con apoyo en el pecho", "Chest-Supported Row"),
            primary: .lats,
            secondary: [.traps, .rearDelts, .biceps],
            equipment: .dumbbell,
            pattern: .horizontalPull,
            difficulty: .beginner,
            isCompound: true,
            summary: L10n("Remo con mancuernas tumbado boca abajo en banco inclinado, sin carga sobre la zona lumbar.", "A dumbbell row lying face down on an incline bench that takes the lower back out of the lift."),
            technique: [
                L10n("Túmbate boca abajo en un banco a unos 30-45 grados con una mancuerna en cada mano y los brazos colgando.", "Lie face down on a bench set to about 30-45 degrees with a dumbbell in each hand and arms hanging."),
                L10n("Tira de las mancuernas hacia las caderas juntando las escápulas.", "Pull the dumbbells toward your hips, squeezing your shoulder blades together."),
                L10n("Baja lentamente hasta el estiramiento completo sin despegar el pecho del banco.", "Lower slowly to a full stretch without lifting your chest off the bench."),
            ],
            mistakes: [
                L10n("Despegar el pecho del banco para ganar impulso.", "Lifting the chest off the bench to gain momentum."),
                L10n("Extender el cuello mirando al frente durante toda la serie.", "Cranking the neck up to look forward throughout the set."),
            ],
            alternatives: ["seated_cable_row", "t_bar_row", "dumbbell_row"]
        ),
        ExerciseDefinition(
            id: "smith_row",
            name: L10n("Remo en multipower", "Smith Machine Row"),
            primary: .lats,
            secondary: [.traps, .rearDelts, .biceps],
            equipment: .smith,
            pattern: .horizontalPull,
            difficulty: .beginner,
            isCompound: true,
            summary: L10n("Remo inclinado en máquina Smith con trayectoria fija que reduce la exigencia de estabilidad.", "A bent-over row on the Smith machine with a fixed path that lowers the stability demand."),
            technique: [
                L10n("Colócate con la barra sobre el mediopié e inclina el torso con la espalda neutra.", "Stand with the bar over your midfoot and incline your torso with a neutral spine."),
                L10n("Tira de la barra hacia el abdomen llevando los codos atrás.", "Pull the bar to your abdomen, driving your elbows back."),
                L10n("Baja de forma controlada hasta extender los brazos.", "Lower under control until your arms are extended."),
            ],
            mistakes: [
                L10n("Situarse demasiado lejos de la barra y cargar la zona lumbar.", "Standing too far from the bar and loading the lower back."),
                L10n("Tirar con sacudidas del torso.", "Jerking the torso to pull."),
            ],
            alternatives: ["barbell_row", "t_bar_row", "seated_cable_row"]
        ),
        ExerciseDefinition(
            id: "inverted_row",
            name: L10n("Remo invertido", "Inverted Row"),
            primary: .lats,
            secondary: [.traps, .rearDelts, .biceps],
            equipment: .bodyweight,
            pattern: .horizontalPull,
            difficulty: .beginner,
            isCompound: true,
            summary: L10n("Remo con el peso corporal bajo una barra fija, fácil de graduar cambiando la inclinación.", "A bodyweight row under a fixed bar, easily scaled by changing your body angle."),
            technique: [
                L10n("Colócate bajo una barra a la altura de la cintura, agárrala y mantén el cuerpo recto con los talones apoyados.", "Get under a waist-high bar, grip it and keep your body straight with heels on the floor."),
                L10n("Tira del pecho hacia la barra juntando las escápulas.", "Pull your chest to the bar, squeezing your shoulder blades together."),
                L10n("Desciende controlando hasta extender los brazos por completo.", "Lower under control until your arms are fully extended."),
            ],
            mistakes: [
                L10n("Dejar caer la cadera durante el tirón.", "Letting the hips sag during the pull."),
                L10n("Adelantar la barbilla en vez de acercar el pecho a la barra.", "Reaching with the chin instead of bringing the chest to the bar."),
            ],
            alternatives: ["seated_cable_row", "dumbbell_row", "chest_supported_row"]
        ),
        ExerciseDefinition(
            id: "barbell_shrug",
            name: L10n("Encogimientos con barra", "Barbell Shrug"),
            primary: .traps,
            secondary: [.forearms],
            equipment: .barbell,
            pattern: .shoulderRaise,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Elevación escapular con barra para el trapecio superior.", "Scapular elevation with a barbell for the upper traps."),
            technique: [
                L10n("De pie, sujeta la barra con los brazos extendidos y agarre a la anchura de los hombros.", "Stand holding the bar with arms extended and a shoulder-width grip."),
                L10n("Eleva los hombros en vertical hacia las orejas y mantén un segundo arriba.", "Raise your shoulders straight up toward your ears and hold for a second at the top."),
                L10n("Baja lentamente hasta estirar por completo el trapecio.", "Lower slowly until the traps are fully stretched."),
            ],
            mistakes: [
                L10n("Girar los hombros en círculos.", "Rolling the shoulders in circles."),
                L10n("Flexionar los codos para ayudar a subir la barra.", "Bending the elbows to help lift the bar."),
            ],
            alternatives: ["dumbbell_shrug", "smith_shrug", "farmers_walk"]
        ),
        ExerciseDefinition(
            id: "dumbbell_shrug",
            name: L10n("Encogimientos con mancuernas", "Dumbbell Shrug"),
            primary: .traps,
            secondary: [.forearms],
            equipment: .dumbbell,
            pattern: .shoulderRaise,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Encogimientos con mancuernas a los lados, con una trayectoria más natural que con barra.", "Shrugs with dumbbells at your sides, with a more natural path than the barbell."),
            technique: [
                L10n("De pie, sujeta una mancuerna en cada mano con las palmas hacia el cuerpo.", "Stand holding a dumbbell in each hand with palms facing your body."),
                L10n("Eleva los hombros lo más alto posible sin flexionar los codos.", "Raise your shoulders as high as possible without bending your elbows."),
                L10n("Haz una breve pausa arriba y baja de forma controlada.", "Pause briefly at the top and lower under control."),
            ],
            mistakes: [
                L10n("Adelantar la cabeza al subir.", "Jutting the head forward as you shrug."),
                L10n("Usar tanto peso que el recorrido se reduce a unos centímetros.", "Using so much weight that the range shrinks to a few centimeters."),
            ],
            alternatives: ["barbell_shrug", "smith_shrug", "farmers_walk"]
        ),
        ExerciseDefinition(
            id: "smith_shrug",
            name: L10n("Encogimientos en multipower", "Smith Machine Shrug"),
            primary: .traps,
            secondary: [.forearms],
            equipment: .smith,
            pattern: .shoulderRaise,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Encogimientos en máquina Smith, con la barra guiada y fácil de cargar y descargar.", "Shrugs on the Smith machine, with a guided bar that is easy to load and rack."),
            technique: [
                L10n("Coloca la barra a la altura de medio muslo y sujétala con agarre a la anchura de los hombros.", "Set the bar at mid-thigh height and grip it at shoulder width."),
                L10n("Desbloquea la barra y eleva los hombros en vertical.", "Unlock the bar and raise your shoulders straight up."),
                L10n("Mantén un segundo la contracción y baja despacio.", "Hold the contraction for a second and lower slowly."),
            ],
            mistakes: [
                L10n("Inclinar el torso hacia atrás para subir la carga.", "Leaning the torso back to lift the load."),
                L10n("Rebotar abajo sin control.", "Bouncing at the bottom without control."),
            ],
            alternatives: ["barbell_shrug", "dumbbell_shrug", "upright_row"]
        ),
        ExerciseDefinition(
            id: "deadlift",
            name: L10n("Peso muerto convencional", "Conventional Deadlift"),
            primary: .glutes,
            secondary: [.hamstrings, .lowerBack, .traps],
            equipment: .barbell,
            pattern: .hinge,
            difficulty: .advanced,
            isCompound: true,
            summary: L10n("Levantamiento básico desde el suelo que trabaja toda la cadena posterior con cargas altas.", "The fundamental lift from the floor that trains the entire posterior chain with heavy loads."),
            technique: [
                L10n("Coloca los pies a la anchura de las caderas con la barra sobre el mediopié y agárrala por fuera de las piernas.", "Set your feet hip-width apart with the bar over your midfoot and grip it just outside your legs."),
                L10n("Tensa los dorsales, saca pecho con la espalda neutra y empuja el suelo con las piernas manteniendo la barra pegada al cuerpo.", "Tighten your lats, lift your chest with a neutral spine and push the floor away, keeping the bar against your body."),
                L10n("Extiende caderas y rodillas a la vez hasta quedar erguido y baja la barra controlada por el mismo camino.", "Extend your hips and knees together until you stand tall, then lower the bar along the same path."),
            ],
            mistakes: [
                L10n("Redondear la zona lumbar al despegar la barra.", "Rounding the lower back as the bar leaves the floor."),
                L10n("Dejar que la barra se aleje de las piernas.", "Letting the bar drift away from the legs."),
            ],
            alternatives: ["romanian_deadlift", "sumo_deadlift", "back_extension"]
        ),
        ExerciseDefinition(
            id: "back_extension",
            name: L10n("Extensiones lumbares", "Back Extension"),
            primary: .lowerBack,
            secondary: [.glutes, .hamstrings],
            equipment: .bodyweight,
            pattern: .hinge,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Extensión de tronco en banco romano para fortalecer los erectores espinales, glúteos e isquiotibiales.", "Trunk extension on a Roman chair to strengthen the spinal erectors, glutes and hamstrings."),
            technique: [
                L10n("Ajusta el apoyo justo por debajo de la cresta de la cadera y fija los talones.", "Set the pad just below your hip crease and lock in your heels."),
                L10n("Desciende flexionando la cadera con la espalda neutra hasta notar estiramiento en los isquiotibiales.", "Lower by hinging at the hips with a neutral spine until you feel a hamstring stretch."),
                L10n("Sube hasta alinear torso y piernas, sin hiperextender la zona lumbar.", "Rise until your torso and legs are in line without hyperextending the lower back."),
            ],
            mistakes: [
                L10n("Hiperextender la columna en la parte alta.", "Hyperextending the spine at the top."),
                L10n("Subir con un impulso brusco.", "Jerking up with momentum."),
            ],
            alternatives: ["machine_back_extension", "superman", "good_morning"]
        ),
        ExerciseDefinition(
            id: "superman",
            name: L10n("Superman", "Superman"),
            primary: .lowerBack,
            secondary: [.glutes],
            equipment: .bodyweight,
            pattern: .core,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Extensión de tronco tumbado boca abajo para activar los erectores espinales sin material.", "A prone trunk extension to work the spinal erectors with no equipment."),
            technique: [
                L10n("Túmbate boca abajo con los brazos extendidos por delante y las piernas estiradas.", "Lie face down with your arms extended in front and legs straight."),
                L10n("Eleva a la vez brazos, pecho y piernas unos centímetros del suelo contrayendo lumbares y glúteos.", "Lift your arms, chest and legs a few centimeters off the floor together, squeezing your lower back and glutes."),
                L10n("Mantén uno o dos segundos y baja lentamente.", "Hold for one or two seconds and lower slowly."),
            ],
            mistakes: [
                L10n("Extender el cuello mirando al frente.", "Cranking the neck to look forward."),
                L10n("Subir con sacudidas en lugar de con control.", "Jerking up instead of lifting with control."),
            ],
            alternatives: ["back_extension", "machine_back_extension", "plank"]
        ),
        ExerciseDefinition(
            id: "machine_back_extension",
            name: L10n("Extensión lumbar en máquina", "Machine Back Extension"),
            primary: .lowerBack,
            secondary: [.glutes],
            equipment: .machine,
            pattern: .hinge,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Extensión de tronco sentado en máquina con resistencia graduable para los erectores espinales.", "A seated machine trunk extension with adjustable resistance for the spinal erectors."),
            technique: [
                L10n("Siéntate con la parte alta de la espalda contra el rodillo y los pies firmes en la plataforma.", "Sit with your upper back against the roller pad and feet firmly on the platform."),
                L10n("Extiende el tronco hacia atrás de forma controlada hasta quedar ligeramente reclinado.", "Extend your trunk backward under control until you are slightly reclined."),
                L10n("Vuelve despacio a la posición inicial sin dejar caer las placas.", "Return slowly to the start without letting the plates drop."),
            ],
            mistakes: [
                L10n("Usar demasiada carga y moverla con impulso.", "Using too much weight and moving it with momentum."),
                L10n("Forzar un rango de extensión excesivo.", "Forcing an excessive range of extension."),
            ],
            alternatives: ["back_extension", "superman", "good_morning"]
        ),
    ]
}
