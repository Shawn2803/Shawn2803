import Foundation

// MARK: - Brazos y antebrazos

extension ExerciseCatalog {
    static let arms: [ExerciseDefinition] = [
        ExerciseDefinition(
            id: "barbell_curl",
            name: L10n("Curl de bíceps con barra", "Barbell Curl"),
            primary: .biceps,
            secondary: [.forearms],
            equipment: .barbell,
            pattern: .elbowFlexion,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Flexión de codo con barra recta, básica para el bíceps y fácil de progresar en carga.", "Elbow flexion with a straight bar, a biceps staple that is easy to load progressively."),
            technique: [
                L10n("De pie, sujeta la barra con agarre supino a la anchura de los hombros y los codos pegados al torso.", "Stand holding the bar with an underhand shoulder-width grip and elbows tucked to your torso."),
                L10n("Flexiona los codos subiendo la barra hasta la altura de los hombros sin adelantar los codos.", "Curl the bar up to shoulder height without letting your elbows drift forward."),
                L10n("Baja lentamente hasta extender casi por completo los brazos.", "Lower slowly until your arms are almost fully extended."),
            ],
            mistakes: [
                L10n("Balancear el torso hacia atrás para subir la barra.", "Swinging the torso back to lift the bar."),
                L10n("Recortar la bajada sin extender los codos.", "Cutting the descent short without extending the elbows."),
            ],
            alternatives: ["ez_bar_curl", "dumbbell_curl", "cable_curl"]
        ),
        ExerciseDefinition(
            id: "ez_bar_curl",
            name: L10n("Curl de bíceps con barra Z", "EZ-Bar Curl"),
            primary: .biceps,
            secondary: [.forearms],
            equipment: .barbell,
            pattern: .elbowFlexion,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Curl con barra Z, cuyo agarre semisupino reduce la tensión en muñecas y codos.", "A curl with the EZ bar, whose semi-supinated grip reduces wrist and elbow strain."),
            technique: [
                L10n("Sujeta la barra Z por las zonas inclinadas interiores con los codos junto al torso.", "Grip the EZ bar on the inner angled sections with your elbows by your torso."),
                L10n("Flexiona los codos hasta que la barra llegue a la altura de los hombros.", "Curl until the bar reaches shoulder height."),
                L10n("Desciende de forma controlada hasta la extensión casi completa.", "Lower under control to near full extension."),
            ],
            mistakes: [
                L10n("Separar los codos del cuerpo.", "Letting the elbows flare away from the body."),
                L10n("Usar impulso de cadera.", "Using hip momentum."),
            ],
            alternatives: ["barbell_curl", "preacher_curl", "dumbbell_curl"]
        ),
        ExerciseDefinition(
            id: "dumbbell_curl",
            name: L10n("Curl de bíceps con mancuernas", "Dumbbell Curl"),
            primary: .biceps,
            secondary: [.forearms],
            equipment: .dumbbell,
            pattern: .elbowFlexion,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Curl con mancuernas con supinación, que trabaja cada brazo de forma independiente.", "A dumbbell curl with supination that works each arm independently."),
            technique: [
                L10n("De pie o sentado, sujeta las mancuernas a los lados con las palmas hacia el cuerpo.", "Standing or seated, hold the dumbbells at your sides with palms facing your body."),
                L10n("Flexiona los codos girando las palmas hacia arriba durante la subida.", "Curl while rotating your palms up on the way."),
                L10n("Baja lentamente invirtiendo el giro hasta extender los brazos.", "Lower slowly, reversing the rotation until your arms are extended."),
            ],
            mistakes: [
                L10n("Adelantar los codos y encoger los hombros arriba.", "Letting the elbows drift forward and shrugging at the top."),
                L10n("Subir con balanceo del torso.", "Swinging the torso to lift."),
            ],
            alternatives: ["barbell_curl", "incline_dumbbell_curl", "cable_curl"]
        ),
        ExerciseDefinition(
            id: "incline_dumbbell_curl",
            name: L10n("Curl inclinado con mancuernas", "Incline Dumbbell Curl"),
            primary: .biceps,
            secondary: [],
            equipment: .dumbbell,
            pattern: .elbowFlexion,
            difficulty: .intermediate,
            isCompound: false,
            summary: L10n("Curl en banco inclinado que carga el bíceps en posición de estiramiento.", "A curl on an incline bench that loads the biceps in the stretched position."),
            technique: [
                L10n("Recuéstate en un banco a 45-60 grados con los brazos colgando por detrás del torso.", "Lie back on a bench set to 45-60 degrees with your arms hanging behind your torso."),
                L10n("Flexiona los codos con las palmas hacia arriba sin adelantar los hombros.", "Curl with palms up without letting your shoulders roll forward."),
                L10n("Baja despacio hasta la extensión completa notando el estiramiento.", "Lower slowly to full extension, feeling the stretch."),
            ],
            mistakes: [
                L10n("Llevar los codos hacia delante durante la subida.", "Bringing the elbows forward during the curl."),
                L10n("Despegar la cabeza y los hombros del banco.", "Lifting the head and shoulders off the bench."),
            ],
            alternatives: ["dumbbell_curl", "preacher_curl", "cable_curl"]
        ),
        ExerciseDefinition(
            id: "hammer_curl",
            name: L10n("Curl martillo", "Hammer Curl"),
            primary: .biceps,
            secondary: [.forearms],
            equipment: .dumbbell,
            pattern: .elbowFlexion,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Curl con agarre neutro que enfatiza el braquial y el braquiorradial.", "A neutral-grip curl that emphasizes the brachialis and brachioradialis."),
            technique: [
                L10n("De pie, sujeta las mancuernas a los lados con las palmas enfrentadas.", "Stand holding the dumbbells at your sides with palms facing each other."),
                L10n("Flexiona los codos manteniendo el agarre neutro hasta la altura de los hombros.", "Curl to shoulder height while keeping the neutral grip."),
                L10n("Baja de forma controlada hasta extender los brazos.", "Lower under control until your arms are extended."),
            ],
            mistakes: [
                L10n("Balancear las mancuernas con impulso.", "Swinging the dumbbells with momentum."),
                L10n("Separar los codos del torso.", "Letting the elbows drift away from the torso."),
            ],
            alternatives: ["reverse_curl", "dumbbell_curl", "cable_curl"]
        ),
        ExerciseDefinition(
            id: "preacher_curl",
            name: L10n("Curl en banco Scott", "Preacher Curl"),
            primary: .biceps,
            secondary: [.forearms],
            equipment: .barbell,
            pattern: .elbowFlexion,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Curl con los brazos apoyados en el banco Scott, que elimina el impulso y exige en el estiramiento.", "A curl with the arms braced on the preacher bench, removing momentum and challenging the stretch."),
            technique: [
                L10n("Apoya la parte posterior de los brazos en el cojín y sujeta la barra Z con agarre supino.", "Rest the backs of your upper arms on the pad and grip the EZ bar underhand."),
                L10n("Flexiona los codos hasta que los antebrazos queden casi verticales.", "Curl until your forearms are nearly vertical."),
                L10n("Baja lentamente hasta casi extender los codos, sin bloquearlos de golpe.", "Lower slowly until your elbows are almost extended, without snapping into lockout."),
            ],
            mistakes: [
                L10n("Despegar los brazos del cojín al subir.", "Lifting the arms off the pad as you curl."),
                L10n("Dejar caer la barra abajo e hiperextender los codos.", "Dropping the bar at the bottom and hyperextending the elbows."),
            ],
            alternatives: ["machine_preacher_curl", "ez_bar_curl", "incline_dumbbell_curl"]
        ),
        ExerciseDefinition(
            id: "machine_preacher_curl",
            name: L10n("Curl de bíceps en máquina", "Machine Preacher Curl"),
            primary: .biceps,
            secondary: [.forearms],
            equipment: .machine,
            pattern: .elbowFlexion,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Curl guiado en máquina con apoyo de brazos y resistencia estable en todo el recorrido.", "A guided machine curl with arm support and stable resistance through the whole range."),
            technique: [
                L10n("Ajusta el asiento para que los brazos queden bien apoyados y el codo alineado con el eje de la máquina.", "Adjust the seat so your arms are fully supported and your elbows line up with the machine pivot."),
                L10n("Flexiona los codos llevando los agarres hacia los hombros.", "Curl the handles toward your shoulders."),
                L10n("Extiende despacio sin que las placas lleguen a apoyarse.", "Extend slowly without letting the plates touch down."),
            ],
            mistakes: [
                L10n("Levantarse del asiento para ayudarse con el cuerpo.", "Rising off the seat to help with body weight."),
                L10n("Hacer repeticiones rápidas sin controlar la bajada.", "Doing fast reps without controlling the descent."),
            ],
            alternatives: ["preacher_curl", "cable_curl", "ez_bar_curl"]
        ),
        ExerciseDefinition(
            id: "cable_curl",
            name: L10n("Curl de bíceps en polea baja", "Cable Curl"),
            primary: .biceps,
            secondary: [.forearms],
            equipment: .cable,
            pattern: .elbowFlexion,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Curl en polea baja con tensión constante durante todo el recorrido.", "A curl on the low pulley with constant tension throughout the range."),
            technique: [
                L10n("De pie frente a la polea baja, sujeta la barra con agarre supino y los codos junto al torso.", "Stand facing the low pulley, hold the bar underhand with your elbows by your torso."),
                L10n("Flexiona los codos hasta llevar la barra a la altura de los hombros.", "Curl the bar up to shoulder height."),
                L10n("Baja lentamente manteniendo la tensión del cable.", "Lower slowly, keeping tension on the cable."),
            ],
            mistakes: [
                L10n("Inclinarse hacia atrás para mover más peso.", "Leaning back to move more weight."),
                L10n("Adelantar los codos al subir.", "Letting the elbows drift forward as you curl."),
            ],
            alternatives: ["barbell_curl", "dumbbell_curl", "band_curl"]
        ),
        ExerciseDefinition(
            id: "concentration_curl",
            name: L10n("Curl concentrado", "Concentration Curl"),
            primary: .biceps,
            secondary: [],
            equipment: .dumbbell,
            pattern: .elbowFlexion,
            difficulty: .beginner,
            isCompound: false,
            loadKind: .singleImplement,
            summary: L10n("Curl unilateral sentado con el brazo apoyado en el muslo para una contracción estricta.", "A seated unilateral curl with the arm braced on the thigh for a strict contraction."),
            technique: [
                L10n("Siéntate con las piernas abiertas y apoya la parte posterior del brazo en la cara interna del muslo.", "Sit with your legs apart and rest the back of your upper arm against your inner thigh."),
                L10n("Flexiona el codo llevando la mancuerna hacia el hombro sin mover el brazo.", "Curl the dumbbell toward your shoulder without moving your upper arm."),
                L10n("Baja lentamente hasta la extensión completa.", "Lower slowly to full extension."),
            ],
            mistakes: [
                L10n("Ayudarse empujando con el muslo o el torso.", "Helping by pushing with the thigh or torso."),
                L10n("Recortar el recorrido en la parte baja.", "Cutting the range short at the bottom."),
            ],
            alternatives: ["dumbbell_curl", "preacher_curl", "cable_curl"]
        ),
        ExerciseDefinition(
            id: "band_curl",
            name: L10n("Curl de bíceps con banda", "Band Curl"),
            primary: .biceps,
            secondary: [.forearms],
            equipment: .band,
            pattern: .elbowFlexion,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Curl con banda elástica, con resistencia creciente hacia la parte alta.", "A curl with a resistance band, with resistance increasing toward the top."),
            technique: [
                L10n("Pisa la banda con ambos pies y sujeta los extremos con agarre supino.", "Stand on the band with both feet and hold the ends with an underhand grip."),
                L10n("Flexiona los codos hasta la altura de los hombros manteniéndolos junto al torso.", "Curl to shoulder height, keeping your elbows by your torso."),
                L10n("Desciende resistiendo la tensión de la banda.", "Lower while resisting the band tension."),
            ],
            mistakes: [
                L10n("Dejar que la banda extienda los brazos de golpe.", "Letting the band snap your arms straight."),
                L10n("Empezar sin tensión en la banda.", "Starting with slack in the band."),
            ],
            alternatives: ["cable_curl", "dumbbell_curl", "hammer_curl"]
        ),
        ExerciseDefinition(
            id: "triceps_pushdown",
            name: L10n("Extensión de tríceps en polea alta", "Triceps Pushdown"),
            primary: .triceps,
            secondary: [],
            equipment: .cable,
            pattern: .elbowExtension,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Extensión de codo en polea alta con barra o cuerda, básica para el tríceps.", "Elbow extension on the high pulley with a bar or rope, a triceps staple."),
            technique: [
                L10n("De pie frente a la polea alta, sujeta el agarre con los codos pegados a los costados.", "Stand facing the high pulley and hold the attachment with your elbows pinned to your sides."),
                L10n("Extiende los codos hasta estirar por completo los brazos sin mover la parte superior del brazo.", "Extend your elbows until your arms are straight without moving your upper arms."),
                L10n("Vuelve de forma controlada hasta que los antebrazos superen la horizontal.", "Return under control until your forearms pass horizontal."),
            ],
            mistakes: [
                L10n("Adelantar los hombros y empujar con el peso del cuerpo.", "Rolling the shoulders forward and pushing with body weight."),
                L10n("Separar los codos del torso.", "Letting the elbows flare away from the torso."),
            ],
            alternatives: ["overhead_cable_triceps_extension", "skull_crusher", "bench_dips"]
        ),
        ExerciseDefinition(
            id: "overhead_cable_triceps_extension",
            name: L10n("Extensión de tríceps sobre la cabeza en polea", "Overhead Cable Triceps Extension"),
            primary: .triceps,
            secondary: [],
            equipment: .cable,
            pattern: .elbowExtension,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Extensión de codo por encima de la cabeza que trabaja la cabeza larga del tríceps en estiramiento.", "Elbow extension overhead that trains the long head of the triceps in a stretched position."),
            technique: [
                L10n("De espaldas a la polea, sujeta la cuerda por detrás de la cabeza con los codos apuntando al frente.", "Facing away from the pulley, hold the rope behind your head with your elbows pointing forward."),
                L10n("Extiende los codos hasta estirar los brazos sin mover la parte superior del brazo.", "Extend your elbows until your arms are straight without moving your upper arms."),
                L10n("Flexiona lentamente hasta notar un estiramiento profundo en el tríceps.", "Bend slowly until you feel a deep stretch in the triceps."),
            ],
            mistakes: [
                L10n("Abrir los codos hacia los lados.", "Flaring the elbows out to the sides."),
                L10n("Arquear la zona lumbar al extender.", "Arching the lower back as you extend."),
            ],
            alternatives: ["dumbbell_overhead_triceps_extension", "skull_crusher", "triceps_pushdown"]
        ),
        ExerciseDefinition(
            id: "skull_crusher",
            name: L10n("Press francés con barra Z", "Skull Crusher"),
            primary: .triceps,
            secondary: [],
            equipment: .barbell,
            pattern: .elbowExtension,
            difficulty: .intermediate,
            isCompound: false,
            summary: L10n("Extensión de codo tumbado con barra Z que carga intensamente las tres cabezas del tríceps.", "A lying elbow extension with the EZ bar that heavily loads all three triceps heads."),
            technique: [
                L10n("Túmbate en un banco con la barra Z sobre el pecho y los brazos extendidos, ligeramente inclinados hacia la cabeza.", "Lie on a bench with the EZ bar over your chest and arms extended, angled slightly toward your head."),
                L10n("Flexiona los codos bajando la barra hacia la frente o por detrás de la cabeza.", "Bend your elbows, lowering the bar toward your forehead or just behind your head."),
                L10n("Extiende los codos hasta volver a la posición inicial sin mover los hombros.", "Extend your elbows back to the start without moving your shoulders."),
            ],
            mistakes: [
                L10n("Abrir los codos durante la bajada.", "Flaring the elbows on the way down."),
                L10n("Convertir el movimiento en un pullover moviendo los hombros.", "Turning the movement into a pullover by moving the shoulders."),
            ],
            alternatives: ["overhead_cable_triceps_extension", "dumbbell_overhead_triceps_extension", "close_grip_bench_press"]
        ),
        ExerciseDefinition(
            id: "close_grip_bench_press",
            name: L10n("Press banca con agarre cerrado", "Close-Grip Bench Press"),
            primary: .triceps,
            secondary: [.chest, .frontDelts],
            equipment: .barbell,
            pattern: .horizontalPush,
            difficulty: .intermediate,
            isCompound: true,
            summary: L10n("Press banca con agarre a la anchura de los hombros para cargar el tríceps con peso alto.", "A bench press with a shoulder-width grip to load the triceps heavily."),
            technique: [
                L10n("Túmbate en el banco y agarra la barra a la anchura de los hombros con las escápulas retraídas.", "Lie on the bench and grip the bar at shoulder width with your shoulder blades retracted."),
                L10n("Baja la barra a la parte baja del pecho con los codos cerca del torso.", "Lower the bar to your lower chest with your elbows close to your torso."),
                L10n("Empuja hasta extender por completo los codos.", "Press until your elbows are fully extended."),
            ],
            mistakes: [
                L10n("Usar un agarre demasiado estrecho que fuerza las muñecas.", "Using a grip so narrow that it strains the wrists."),
                L10n("Abrir los codos como en un press banca convencional.", "Flaring the elbows as in a regular bench press."),
            ],
            alternatives: ["dips", "skull_crusher", "diamond_push_up"]
        ),
        ExerciseDefinition(
            id: "dumbbell_overhead_triceps_extension",
            name: L10n("Extensión de tríceps con mancuerna sobre la cabeza", "Dumbbell Overhead Triceps Extension"),
            primary: .triceps,
            secondary: [],
            equipment: .dumbbell,
            pattern: .elbowExtension,
            difficulty: .beginner,
            isCompound: false,
            loadKind: .singleImplement,
            summary: L10n("Extensión de codo por encima de la cabeza con una mancuerna sujeta con ambas manos.", "Elbow extension overhead with one dumbbell held in both hands."),
            technique: [
                L10n("Sentado o de pie, sujeta una mancuerna con las dos manos por encima de la cabeza.", "Seated or standing, hold one dumbbell with both hands above your head."),
                L10n("Flexiona los codos bajando la mancuerna por detrás de la cabeza, con los codos apuntando al frente.", "Bend your elbows to lower the dumbbell behind your head, keeping elbows pointing forward."),
                L10n("Extiende los codos hasta estirar los brazos por completo.", "Extend your elbows until your arms are fully straight."),
            ],
            mistakes: [
                L10n("Abrir demasiado los codos.", "Flaring the elbows too wide."),
                L10n("Arquear la zona lumbar para compensar la falta de movilidad.", "Arching the lower back to compensate for limited mobility."),
            ],
            alternatives: ["overhead_cable_triceps_extension", "skull_crusher", "triceps_pushdown"]
        ),
        ExerciseDefinition(
            id: "bench_dips",
            name: L10n("Fondos en banco", "Bench Dips"),
            primary: .triceps,
            secondary: [.chest, .frontDelts],
            equipment: .bodyweight,
            pattern: .elbowExtension,
            difficulty: .beginner,
            isCompound: true,
            summary: L10n("Fondos con las manos apoyadas en un banco, opción sencilla para el tríceps con el peso corporal.", "Dips with your hands on a bench, a simple bodyweight option for the triceps."),
            technique: [
                L10n("Apoya las manos en el borde del banco junto a las caderas y extiende las piernas al frente.", "Place your hands on the bench edge beside your hips and extend your legs in front."),
                L10n("Desciende flexionando los codos hasta unos 90 grados, con la espalda cerca del banco.", "Lower by bending your elbows to about 90 degrees, keeping your back close to the bench."),
                L10n("Empuja hasta extender los codos.", "Press up until your elbows are extended."),
            ],
            mistakes: [
                L10n("Bajar demasiado y forzar la parte anterior del hombro.", "Going too deep and stressing the front of the shoulder."),
                L10n("Alejar la cadera del banco.", "Letting the hips drift away from the bench."),
            ],
            alternatives: ["dips", "triceps_pushdown", "diamond_push_up"]
        ),
        ExerciseDefinition(
            id: "diamond_push_up",
            name: L10n("Flexiones diamante", "Diamond Push-Up"),
            primary: .triceps,
            secondary: [.chest, .frontDelts],
            equipment: .bodyweight,
            pattern: .horizontalPush,
            difficulty: .intermediate,
            isCompound: true,
            summary: L10n("Flexiones con las manos juntas que aumentan el trabajo del tríceps.", "Push-ups with the hands close together that increase triceps work."),
            technique: [
                L10n("Colócate en posición de flexión con las manos juntas bajo el pecho formando un rombo con índices y pulgares.", "Get into a push-up position with your hands together under your chest, index fingers and thumbs forming a diamond."),
                L10n("Baja el pecho hacia las manos manteniendo los codos cerca del cuerpo.", "Lower your chest toward your hands, keeping your elbows close to your body."),
                L10n("Empuja hasta extender los codos con el cuerpo en línea recta.", "Press up until your elbows are extended with your body in a straight line."),
            ],
            mistakes: [
                L10n("Dejar caer la cadera.", "Letting the hips sag."),
                L10n("Abrir los codos hacia los lados.", "Flaring the elbows out to the sides."),
            ],
            alternatives: ["close_grip_bench_press", "bench_dips", "push_up"]
        ),
        ExerciseDefinition(
            id: "triceps_kickback",
            name: L10n("Patada de tríceps con mancuerna", "Dumbbell Triceps Kickback"),
            primary: .triceps,
            secondary: [],
            equipment: .dumbbell,
            pattern: .elbowExtension,
            difficulty: .beginner,
            isCompound: false,
            loadKind: .singleImplement,
            summary: L10n("Extensión de codo unilateral con el torso inclinado, con máxima tensión en la contracción.", "A unilateral elbow extension with the torso inclined, with peak tension at the contraction."),
            technique: [
                L10n("Apoya una mano en el banco, inclina el torso y sube el brazo hasta dejarlo paralelo al suelo.", "Place one hand on a bench, incline your torso and raise your upper arm parallel to the floor."),
                L10n("Extiende el codo hasta estirar el brazo por completo sin bajar el codo.", "Extend your elbow until your arm is fully straight without dropping the elbow."),
                L10n("Flexiona lentamente hasta los 90 grados.", "Bend slowly back to 90 degrees."),
            ],
            mistakes: [
                L10n("Balancear el brazo desde el hombro.", "Swinging the arm from the shoulder."),
                L10n("Usar demasiado peso y no completar la extensión.", "Using too much weight and not finishing the extension."),
            ],
            alternatives: ["triceps_pushdown", "overhead_cable_triceps_extension", "bench_dips"]
        ),
        ExerciseDefinition(
            id: "wrist_curl",
            name: L10n("Curl de muñeca con barra", "Barbell Wrist Curl"),
            primary: .forearms,
            secondary: [],
            equipment: .barbell,
            pattern: .elbowFlexion,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Flexión de muñeca con barra para los flexores del antebrazo.", "Wrist flexion with a barbell for the forearm flexors."),
            technique: [
                L10n("Siéntate con los antebrazos apoyados en los muslos o en un banco, palmas hacia arriba y muñecas fuera del apoyo.", "Sit with your forearms resting on your thighs or a bench, palms up and wrists off the edge."),
                L10n("Deja bajar la barra extendiendo las muñecas y abriendo ligeramente los dedos.", "Let the bar lower by extending your wrists and slightly opening your fingers."),
                L10n("Flexiona las muñecas subiendo la barra lo más alto posible.", "Flex your wrists to raise the bar as high as possible."),
            ],
            mistakes: [
                L10n("Despegar los antebrazos del apoyo.", "Lifting the forearms off the support."),
                L10n("Hacer el movimiento rápido y con rebote.", "Doing the movement fast and bouncing."),
            ],
            alternatives: ["reverse_wrist_curl", "reverse_curl", "farmers_walk"]
        ),
        ExerciseDefinition(
            id: "reverse_curl",
            name: L10n("Curl invertido con barra", "Reverse Curl"),
            primary: .forearms,
            secondary: [.biceps],
            equipment: .barbell,
            pattern: .elbowFlexion,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Curl con agarre prono que trabaja el braquiorradial y los extensores del antebrazo.", "A curl with an overhand grip that works the brachioradialis and forearm extensors."),
            technique: [
                L10n("De pie, sujeta la barra con agarre prono a la anchura de los hombros.", "Stand holding the bar with an overhand shoulder-width grip."),
                L10n("Flexiona los codos hasta la altura de los hombros con las muñecas rectas.", "Curl to shoulder height while keeping your wrists straight."),
                L10n("Baja de forma controlada hasta extender los brazos.", "Lower under control until your arms are extended."),
            ],
            mistakes: [
                L10n("Dejar que las muñecas se doblen hacia abajo.", "Letting the wrists bend downward."),
                L10n("Usar la misma carga que en el curl convencional.", "Using the same load as in a regular curl."),
            ],
            alternatives: ["hammer_curl", "wrist_curl", "reverse_wrist_curl"]
        ),
        ExerciseDefinition(
            id: "reverse_wrist_curl",
            name: L10n("Curl de muñeca invertido con mancuernas", "Dumbbell Reverse Wrist Curl"),
            primary: .forearms,
            secondary: [],
            equipment: .dumbbell,
            pattern: .elbowFlexion,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Extensión de muñeca con mancuernas para los extensores del antebrazo.", "Wrist extension with dumbbells for the forearm extensors."),
            technique: [
                L10n("Apoya los antebrazos en los muslos o en un banco con las palmas hacia abajo y las muñecas fuera del apoyo.", "Rest your forearms on your thighs or a bench with palms down and wrists off the edge."),
                L10n("Eleva el dorso de las manos extendiendo las muñecas lo máximo posible.", "Raise the backs of your hands by extending your wrists as far as possible."),
                L10n("Baja lentamente hasta la flexión completa de muñeca.", "Lower slowly to full wrist flexion."),
            ],
            mistakes: [
                L10n("Mover los codos o despegar los antebrazos.", "Moving the elbows or lifting the forearms."),
                L10n("Usar una carga excesiva que impide el recorrido completo.", "Using a load too heavy to complete the range."),
            ],
            alternatives: ["wrist_curl", "reverse_curl", "hammer_curl"]
        ),
        ExerciseDefinition(
            id: "farmers_walk",
            name: L10n("Paseo del granjero", "Farmer's Walk"),
            primary: .forearms,
            secondary: [.traps, .abs],
            equipment: .dumbbell,
            pattern: .carry,
            difficulty: .beginner,
            isCompound: true,
            summary: L10n("Transporte de cargas pesadas a los lados que desarrolla el agarre, el trapecio y la estabilidad del tronco.", "Carrying heavy loads at your sides to build grip, traps and trunk stability."),
            technique: [
                L10n("Levanta una mancuerna pesada en cada mano con la espalda neutra, como en un peso muerto.", "Pick up a heavy dumbbell in each hand with a neutral spine, as in a deadlift."),
                L10n("Camina con pasos cortos y firmes, hombros atrás y abdomen contraído.", "Walk with short, steady steps, shoulders back and abs braced."),
                L10n("Recorre la distancia o el tiempo previstos y deja las mancuernas de forma controlada.", "Cover the planned distance or time and set the dumbbells down under control."),
            ],
            mistakes: [
                L10n("Encorvar los hombros hacia delante.", "Letting the shoulders round forward."),
                L10n("Inclinar el torso hacia los lados al caminar.", "Swaying the torso side to side while walking."),
            ],
            alternatives: ["kettlebell_suitcase_carry", "dumbbell_shrug", "wrist_curl"]
        ),
    ]
}
