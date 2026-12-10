import Foundation

// MARK: - Hombros

extension ExerciseCatalog {
    static let shoulders: [ExerciseDefinition] = [
        ExerciseDefinition(
            id: "overhead_press",
            name: L10n("Press militar con barra", "Overhead Press"),
            primary: .frontDelts,
            secondary: [.sideDelts, .triceps],
            equipment: .barbell,
            pattern: .verticalPush,
            difficulty: .intermediate,
            isCompound: true,
            summary: L10n("Empuje vertical de pie con barra, básico para la fuerza y el tamaño de los hombros.", "A standing vertical barbell press, a staple for shoulder strength and size."),
            technique: [
                L10n("De pie, sujeta la barra sobre la parte alta del pecho con agarre algo más abierto que los hombros y los glúteos contraídos.", "Stand with the bar on your upper chest, grip slightly wider than your shoulders and glutes tight."),
                L10n("Empuja la barra en vertical apartando la cabeza y pasándola bajo la barra al superarla.", "Press the bar straight up, moving your head back and then through once the bar clears it."),
                L10n("Extiende los codos arriba y baja controlando hasta la parte alta del pecho.", "Lock out overhead and lower under control to your upper chest."),
            ],
            mistakes: [
                L10n("Arquear en exceso la zona lumbar para empujar.", "Over-arching the lower back to press."),
                L10n("Ayudarse con un impulso de piernas.", "Using leg drive to cheat the bar up."),
            ],
            alternatives: ["dumbbell_shoulder_press", "machine_shoulder_press", "smith_shoulder_press"]
        ),
        ExerciseDefinition(
            id: "dumbbell_shoulder_press",
            name: L10n("Press de hombros con mancuernas", "Dumbbell Shoulder Press"),
            primary: .frontDelts,
            secondary: [.sideDelts, .triceps],
            equipment: .dumbbell,
            pattern: .verticalPush,
            difficulty: .beginner,
            isCompound: true,
            summary: L10n("Press vertical sentado con mancuernas que permite una trayectoria natural para el hombro.", "A seated vertical dumbbell press that allows a natural path for the shoulder."),
            technique: [
                L10n("Siéntate con el respaldo casi vertical y las mancuernas a la altura de las orejas, codos bajo las muñecas.", "Sit with the backrest nearly upright and the dumbbells at ear level, elbows under your wrists."),
                L10n("Empuja hacia arriba hasta casi extender los codos sin chocar las mancuernas.", "Press up until your elbows are nearly extended without clanking the dumbbells."),
                L10n("Baja de forma controlada hasta que las mancuernas queden a la altura de las orejas o algo por debajo.", "Lower under control until the dumbbells are at or slightly below ear level."),
            ],
            mistakes: [
                L10n("Recortar la bajada y trabajar solo la mitad superior.", "Cutting the descent short and working only the top half."),
                L10n("Despegar la espalda del respaldo arqueando la zona lumbar.", "Arching the lower back off the backrest."),
            ],
            alternatives: ["overhead_press", "machine_shoulder_press", "arnold_press"]
        ),
        ExerciseDefinition(
            id: "arnold_press",
            name: L10n("Press Arnold", "Arnold Press"),
            primary: .frontDelts,
            secondary: [.sideDelts, .triceps],
            equipment: .dumbbell,
            pattern: .verticalPush,
            difficulty: .intermediate,
            isCompound: true,
            summary: L10n("Press con mancuernas con rotación que alarga el recorrido del deltoides anterior.", "A dumbbell press with rotation that lengthens the range for the front delts."),
            technique: [
                L10n("Siéntate con las mancuernas delante de los hombros y las palmas hacia ti.", "Sit with the dumbbells in front of your shoulders and palms facing you."),
                L10n("Empuja hacia arriba mientras giras las palmas hacia delante hasta extender los codos.", "Press up while rotating your palms forward until your elbows are extended."),
                L10n("Baja invirtiendo el giro hasta volver a la posición inicial.", "Lower by reversing the rotation back to the start."),
            ],
            mistakes: [
                L10n("Girar demasiado pronto o demasiado rápido sin control.", "Rotating too early or too fast without control."),
                L10n("Usar la misma carga que en el press convencional y perder técnica.", "Using the same load as a regular press and losing form."),
            ],
            alternatives: ["dumbbell_shoulder_press", "overhead_press", "machine_shoulder_press"]
        ),
        ExerciseDefinition(
            id: "machine_shoulder_press",
            name: L10n("Press de hombros en máquina", "Machine Shoulder Press"),
            primary: .frontDelts,
            secondary: [.sideDelts, .triceps],
            equipment: .machine,
            pattern: .verticalPush,
            difficulty: .beginner,
            isCompound: true,
            summary: L10n("Press vertical guiado que permite cargar los hombros con estabilidad y seguridad.", "A guided vertical press that lets you load the shoulders with stability and safety."),
            technique: [
                L10n("Ajusta el asiento para que los agarres queden a la altura de los hombros.", "Adjust the seat so the handles start at shoulder height."),
                L10n("Empuja hacia arriba hasta extender los codos con la espalda apoyada en el respaldo.", "Press up until your elbows are extended with your back against the pad."),
                L10n("Baja lentamente sin que las placas lleguen a apoyarse.", "Lower slowly without letting the plates touch down."),
            ],
            mistakes: [
                L10n("Colocar el asiento demasiado alto y recortar el recorrido.", "Setting the seat too high and shortening the range of motion."),
                L10n("Encoger los hombros al empujar.", "Shrugging the shoulders as you press."),
            ],
            alternatives: ["dumbbell_shoulder_press", "overhead_press", "smith_shoulder_press"]
        ),
        ExerciseDefinition(
            id: "smith_shoulder_press",
            name: L10n("Press de hombros en multipower", "Smith Machine Shoulder Press"),
            primary: .frontDelts,
            secondary: [.sideDelts, .triceps],
            equipment: .smith,
            pattern: .verticalPush,
            difficulty: .beginner,
            isCompound: true,
            summary: L10n("Press vertical sentado en máquina Smith con trayectoria guiada.", "A seated vertical press on the Smith machine with a guided bar path."),
            technique: [
                L10n("Coloca el banco casi vertical de modo que la barra baje justo por delante de la cara.", "Set the bench nearly upright so the bar travels just in front of your face."),
                L10n("Desbloquea la barra y bájala controlada hasta la altura de la barbilla o la parte alta del pecho.", "Unlock the bar and lower it under control to chin or upper chest level."),
                L10n("Empuja hasta extender los codos sin despegar la espalda del respaldo.", "Press until your elbows are extended without coming off the backrest."),
            ],
            mistakes: [
                L10n("Bajar la barra detrás de la nuca.", "Lowering the bar behind the neck."),
                L10n("Situar el banco demasiado atrás y forzar la posición del hombro.", "Placing the bench too far back and forcing the shoulder position."),
            ],
            alternatives: ["overhead_press", "machine_shoulder_press", "dumbbell_shoulder_press"]
        ),
        ExerciseDefinition(
            id: "kettlebell_press",
            name: L10n("Press de hombro con kettlebell a una mano", "Single-Arm Kettlebell Press"),
            primary: .frontDelts,
            secondary: [.sideDelts, .triceps],
            equipment: .kettlebell,
            pattern: .verticalPush,
            difficulty: .intermediate,
            isCompound: true,
            loadKind: .singleImplement,
            summary: L10n("Press vertical unilateral con kettlebell que exige estabilidad del hombro y del tronco.", "A unilateral vertical kettlebell press that demands shoulder and trunk stability."),
            technique: [
                L10n("Lleva la kettlebell a la posición de rack, con la muñeca recta y el codo pegado al torso.", "Bring the kettlebell to the rack position with a straight wrist and your elbow tucked to your torso."),
                L10n("Empuja hacia arriba hasta extender el brazo junto a la oreja, con glúteos y abdomen firmes.", "Press up until your arm is extended beside your ear, with glutes and abs braced."),
                L10n("Baja de forma controlada hasta la posición de rack.", "Lower under control back to the rack position."),
            ],
            mistakes: [
                L10n("Inclinar el torso hacia el lado contrario para subir el peso.", "Leaning the torso away to get the weight up."),
                L10n("Dejar que la muñeca se doble hacia atrás.", "Letting the wrist bend backward."),
            ],
            alternatives: ["dumbbell_shoulder_press", "landmine_press", "overhead_press"]
        ),
        ExerciseDefinition(
            id: "landmine_press",
            name: L10n("Press landmine", "Landmine Press"),
            primary: .frontDelts,
            secondary: [.chest, .triceps],
            equipment: .barbell,
            pattern: .verticalPush,
            difficulty: .beginner,
            isCompound: true,
            summary: L10n("Press en diagonal con la barra anclada por un extremo, amable con hombros de movilidad limitada.", "A diagonal press with the bar anchored at one end, friendly to shoulders with limited mobility."),
            technique: [
                L10n("Sujeta el extremo de la barra con una mano a la altura del hombro, en postura de zancada o de rodillas.", "Hold the end of the bar in one hand at shoulder height, in a staggered or half-kneeling stance."),
                L10n("Empuja la barra hacia arriba y adelante hasta extender el codo.", "Press the bar up and forward until your elbow is extended."),
                L10n("Regresa controlando hasta que la mano vuelva al hombro.", "Return under control until your hand is back at your shoulder."),
            ],
            mistakes: [
                L10n("Rotar el torso para ayudar al empuje.", "Rotating the torso to assist the press."),
                L10n("Arquear la zona lumbar al final del recorrido.", "Arching the lower back at the end of the press."),
            ],
            alternatives: ["kettlebell_press", "dumbbell_shoulder_press", "incline_dumbbell_press"]
        ),
        ExerciseDefinition(
            id: "dumbbell_front_raise",
            name: L10n("Elevaciones frontales con mancuernas", "Dumbbell Front Raise"),
            primary: .frontDelts,
            secondary: [],
            equipment: .dumbbell,
            pattern: .shoulderRaise,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Flexión de hombro con mancuernas que aísla el deltoides anterior.", "Shoulder flexion with dumbbells that isolates the front delts."),
            technique: [
                L10n("De pie, sujeta las mancuernas delante de los muslos con los codos ligeramente flexionados.", "Stand holding the dumbbells in front of your thighs with elbows slightly bent."),
                L10n("Eleva los brazos al frente hasta la altura de los hombros.", "Raise your arms forward to shoulder height."),
                L10n("Baja lentamente sin apoyar las mancuernas en los muslos.", "Lower slowly without resting the dumbbells on your thighs."),
            ],
            mistakes: [
                L10n("Balancear el torso para subir las mancuernas.", "Swinging the torso to lift the dumbbells."),
                L10n("Elevar muy por encima de los hombros encogiendo el trapecio.", "Raising far above shoulder height and shrugging the traps."),
            ],
            alternatives: ["overhead_press", "landmine_press", "arnold_press"]
        ),
        ExerciseDefinition(
            id: "dumbbell_lateral_raise",
            name: L10n("Elevaciones laterales con mancuernas", "Dumbbell Lateral Raise"),
            primary: .sideDelts,
            secondary: [],
            equipment: .dumbbell,
            pattern: .shoulderRaise,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Abducción de hombro con mancuernas, el ejercicio clave para la anchura de los hombros.", "Shoulder abduction with dumbbells, the key exercise for shoulder width."),
            technique: [
                L10n("De pie, con las mancuernas a los lados, los codos ligeramente flexionados y el torso apenas inclinado adelante.", "Stand with the dumbbells at your sides, elbows slightly bent and torso leaning just slightly forward."),
                L10n("Eleva los brazos hacia los lados hasta la altura de los hombros, guiando con los codos.", "Raise your arms out to the sides to shoulder height, leading with your elbows."),
                L10n("Baja de forma controlada en dos o tres segundos.", "Lower under control over two to three seconds."),
            ],
            mistakes: [
                L10n("Impulsarse con las piernas o el torso.", "Using the legs or torso for momentum."),
                L10n("Encoger los hombros y subir con el trapecio.", "Shrugging and lifting with the traps."),
            ],
            alternatives: ["cable_lateral_raise", "machine_lateral_raise", "band_lateral_raise"]
        ),
        ExerciseDefinition(
            id: "cable_lateral_raise",
            name: L10n("Elevaciones laterales en polea", "Cable Lateral Raise"),
            primary: .sideDelts,
            secondary: [],
            equipment: .cable,
            pattern: .shoulderRaise,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Elevación lateral unilateral en polea baja con tensión constante desde el inicio del recorrido.", "A unilateral lateral raise on the low pulley with constant tension from the start of the range."),
            technique: [
                L10n("Colócate de lado junto a la polea baja y sujeta el agarre con la mano más alejada, cruzando el cable por delante o por detrás.", "Stand side-on to the low pulley and hold the handle in your far hand, with the cable crossing in front or behind."),
                L10n("Eleva el brazo hacia el lado hasta la altura del hombro con el codo ligeramente flexionado.", "Raise your arm out to the side to shoulder height with your elbow slightly bent."),
                L10n("Desciende despacio manteniendo la tensión del cable.", "Lower slowly, keeping tension on the cable."),
            ],
            mistakes: [
                L10n("Inclinar el torso hacia el lado contrario para ayudarse.", "Leaning the torso away to help the lift."),
                L10n("Tirar con la mano por delante del codo, rotando el hombro.", "Leading with the hand ahead of the elbow and rotating the shoulder."),
            ],
            alternatives: ["dumbbell_lateral_raise", "machine_lateral_raise", "band_lateral_raise"]
        ),
        ExerciseDefinition(
            id: "machine_lateral_raise",
            name: L10n("Elevaciones laterales en máquina", "Machine Lateral Raise"),
            primary: .sideDelts,
            secondary: [],
            equipment: .machine,
            pattern: .shoulderRaise,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Elevación lateral guiada que aísla el deltoides lateral con una resistencia estable.", "A guided lateral raise that isolates the side delts with stable resistance."),
            technique: [
                L10n("Ajusta el asiento para que el eje de la máquina coincida con la articulación del hombro.", "Adjust the seat so the machine pivot lines up with your shoulder joint."),
                L10n("Empuja los rodillos con los brazos hacia los lados hasta la altura de los hombros.", "Push the pads out with your arms until they reach shoulder height."),
                L10n("Baja lentamente sin dejar que las placas se apoyen.", "Lower slowly without letting the plates touch down."),
            ],
            mistakes: [
                L10n("Encoger los hombros al elevar.", "Shrugging the shoulders as you raise."),
                L10n("Usar un rebote abajo para iniciar cada repetición.", "Bouncing at the bottom to start each rep."),
            ],
            alternatives: ["dumbbell_lateral_raise", "cable_lateral_raise", "band_lateral_raise"]
        ),
        ExerciseDefinition(
            id: "band_lateral_raise",
            name: L10n("Elevaciones laterales con banda", "Band Lateral Raise"),
            primary: .sideDelts,
            secondary: [],
            equipment: .band,
            pattern: .shoulderRaise,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Elevación lateral con banda elástica, con mayor resistencia en la parte alta del recorrido.", "A lateral raise with a resistance band, with more resistance at the top of the range."),
            technique: [
                L10n("Pisa la banda con uno o ambos pies y sujeta los extremos a los lados del cuerpo.", "Stand on the band with one or both feet and hold the ends at your sides."),
                L10n("Eleva los brazos hacia los lados hasta la altura de los hombros.", "Raise your arms out to the sides to shoulder height."),
                L10n("Baja controlando la tensión de la banda.", "Lower while controlling the band tension."),
            ],
            mistakes: [
                L10n("Dejar que la banda baje los brazos de golpe.", "Letting the band snap your arms down."),
                L10n("Elegir una banda demasiado dura y recortar el recorrido.", "Choosing too heavy a band and cutting the range short."),
            ],
            alternatives: ["dumbbell_lateral_raise", "cable_lateral_raise", "machine_lateral_raise"]
        ),
        ExerciseDefinition(
            id: "upright_row",
            name: L10n("Remo al mentón con barra", "Barbell Upright Row"),
            primary: .sideDelts,
            secondary: [.traps, .biceps],
            equipment: .barbell,
            pattern: .shoulderRaise,
            difficulty: .intermediate,
            isCompound: true,
            summary: L10n("Tracción vertical de la barra pegada al cuerpo para el deltoides lateral y el trapecio.", "A vertical pull of the bar close to the body for the side delts and traps."),
            technique: [
                L10n("De pie, sujeta la barra con agarre prono algo más abierto que los hombros.", "Stand holding the bar with an overhand grip slightly wider than your shoulders."),
                L10n("Sube la barra pegada al cuerpo llevando los codos hacia fuera hasta la altura de los hombros.", "Pull the bar up close to your body, leading your elbows out to shoulder height."),
                L10n("Baja de forma controlada hasta extender los brazos.", "Lower under control until your arms are extended."),
            ],
            mistakes: [
                L10n("Usar un agarre muy cerrado y subir los codos por encima de los hombros.", "Using a very narrow grip and raising the elbows above the shoulders."),
                L10n("Balancear el torso para mover la carga.", "Swinging the torso to move the weight."),
            ],
            alternatives: ["dumbbell_lateral_raise", "cable_lateral_raise", "face_pull"]
        ),
        ExerciseDefinition(
            id: "reverse_pec_deck",
            name: L10n("Pájaros en máquina", "Reverse Pec Deck"),
            primary: .rearDelts,
            secondary: [.traps],
            equipment: .machine,
            pattern: .shoulderRaise,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Abducción horizontal en máquina contractora invertida para el deltoides posterior.", "Horizontal abduction on the reverse pec deck for the rear delts."),
            technique: [
                L10n("Siéntate de cara al respaldo con los agarres a la altura de los hombros y los brazos casi extendidos.", "Sit facing the pad with the handles at shoulder height and arms nearly straight."),
                L10n("Abre los brazos hacia atrás hasta alinearlos con los hombros.", "Sweep your arms back until they are in line with your shoulders."),
                L10n("Regresa lentamente sin que las placas se apoyen.", "Return slowly without letting the plates touch down."),
            ],
            mistakes: [
                L10n("Juntar en exceso las escápulas y trasladar el trabajo al trapecio.", "Over-squeezing the shoulder blades and shifting the work to the traps."),
                L10n("Flexionar los codos y tirar como en un remo.", "Bending the elbows and pulling as in a row."),
            ],
            alternatives: ["dumbbell_rear_delt_fly", "cable_rear_delt_fly", "face_pull"]
        ),
        ExerciseDefinition(
            id: "face_pull",
            name: L10n("Face pull en polea", "Face Pull"),
            primary: .rearDelts,
            secondary: [.traps],
            equipment: .cable,
            pattern: .horizontalPull,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Tirón hacia la cara con cuerda que trabaja el deltoides posterior y los rotadores externos.", "A rope pull toward the face that works the rear delts and external rotators."),
            technique: [
                L10n("Coloca la cuerda en una polea a la altura de la cara y sujétala con los pulgares hacia ti.", "Set the rope on a pulley at face height and hold it with your thumbs pointing toward you."),
                L10n("Tira hacia la cara separando las manos y llevando los codos altos y hacia atrás.", "Pull toward your face, spreading your hands and driving your elbows high and back."),
                L10n("Termina con las manos junto a las orejas y vuelve despacio.", "Finish with your hands beside your ears and return slowly."),
            ],
            mistakes: [
                L10n("Usar demasiado peso e inclinarse hacia atrás.", "Using too much weight and leaning back."),
                L10n("Bajar los codos y convertirlo en un remo.", "Dropping the elbows and turning it into a row."),
            ],
            alternatives: ["reverse_pec_deck", "band_pull_apart", "cable_rear_delt_fly"]
        ),
        ExerciseDefinition(
            id: "dumbbell_rear_delt_fly",
            name: L10n("Pájaros con mancuernas", "Dumbbell Rear Delt Fly"),
            primary: .rearDelts,
            secondary: [.traps],
            equipment: .dumbbell,
            pattern: .shoulderRaise,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Aperturas con el torso inclinado para aislar el deltoides posterior.", "Bent-over flyes to isolate the rear delts."),
            technique: [
                L10n("Inclina el torso casi paralelo al suelo con la espalda neutra y las mancuernas colgando bajo los hombros.", "Hinge your torso nearly parallel to the floor with a neutral spine and the dumbbells hanging under your shoulders."),
                L10n("Abre los brazos hacia los lados con los codos ligeramente flexionados hasta la altura de los hombros.", "Raise your arms out to the sides with elbows slightly bent until they reach shoulder height."),
                L10n("Baja lentamente sin perder la inclinación del torso.", "Lower slowly without losing your torso angle."),
            ],
            mistakes: [
                L10n("Erguir el torso al subir las mancuernas.", "Standing up as the dumbbells rise."),
                L10n("Usar demasiada carga y tirar con el trapecio.", "Using too much weight and pulling with the traps."),
            ],
            alternatives: ["reverse_pec_deck", "cable_rear_delt_fly", "face_pull"]
        ),
        ExerciseDefinition(
            id: "band_pull_apart",
            name: L10n("Aperturas con banda", "Band Pull-Apart"),
            primary: .rearDelts,
            secondary: [.traps],
            equipment: .band,
            pattern: .horizontalPull,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Separación de banda a la altura del pecho para el deltoides posterior y la zona escapular.", "Pulling a band apart at chest height for the rear delts and scapular muscles."),
            technique: [
                L10n("Sujeta la banda con los brazos extendidos al frente a la altura de los hombros.", "Hold the band with your arms extended in front at shoulder height."),
                L10n("Separa las manos hasta que la banda toque el pecho, con los brazos casi rectos.", "Pull your hands apart until the band touches your chest, arms nearly straight."),
                L10n("Vuelve de forma controlada a la posición inicial.", "Return under control to the start."),
            ],
            mistakes: [
                L10n("Arquear la zona lumbar y sacar las costillas.", "Arching the lower back and flaring the ribs."),
                L10n("Encoger los hombros durante la apertura.", "Shrugging the shoulders during the pull."),
            ],
            alternatives: ["face_pull", "reverse_pec_deck", "dumbbell_rear_delt_fly"]
        ),
        ExerciseDefinition(
            id: "cable_rear_delt_fly",
            name: L10n("Pájaros en polea", "Cable Rear Delt Fly"),
            primary: .rearDelts,
            secondary: [.traps],
            equipment: .cable,
            pattern: .shoulderRaise,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Abducción horizontal con poleas cruzadas que mantiene tensión constante en el deltoides posterior.", "Horizontal abduction with crossed cables that keeps constant tension on the rear delts."),
            technique: [
                L10n("Coloca las poleas a la altura de los hombros y sujeta cada cable con la mano contraria, sin agarres.", "Set the pulleys at shoulder height and hold each cable with the opposite hand, without handles."),
                L10n("Abre los brazos hacia los lados y atrás con los codos casi extendidos.", "Sweep your arms out and back with elbows nearly straight."),
                L10n("Regresa despacio hasta que las manos se crucen delante del pecho.", "Return slowly until your hands cross in front of your chest."),
            ],
            mistakes: [
                L10n("Tirar con las escápulas en lugar de con el brazo.", "Pulling with the shoulder blades instead of the arm."),
                L10n("Inclinar el torso hacia atrás para mover más peso.", "Leaning the torso back to move more weight."),
            ],
            alternatives: ["reverse_pec_deck", "dumbbell_rear_delt_fly", "face_pull"]
        ),
    ]
}
