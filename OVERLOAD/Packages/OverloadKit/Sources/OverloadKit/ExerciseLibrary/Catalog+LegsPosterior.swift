import Foundation

// MARK: - Piernas (isquiotibiales y glúteos)

extension ExerciseCatalog {
    static let legsB: [ExerciseDefinition] = [
        ExerciseDefinition(
            id: "romanian_deadlift",
            name: L10n("Peso muerto rumano", "Romanian Deadlift"),
            primary: .hamstrings,
            secondary: [.glutes, .lowerBack],
            equipment: .barbell,
            pattern: .hinge,
            difficulty: .intermediate,
            isCompound: true,
            summary: L10n("Bisagra de cadera con barra y rodillas semiflexionadas que carga isquiotibiales y glúteos en estiramiento.", "A barbell hip hinge with soft knees that loads the hamstrings and glutes in a stretched position."),
            technique: [
                L10n("De pie con la barra en las manos, pies a la anchura de las caderas y rodillas ligeramente flexionadas.", "Stand holding the bar, feet hip-width apart and knees slightly bent."),
                L10n("Lleva la cadera hacia atrás bajando la barra pegada a las piernas, con la espalda neutra, hasta notar estiramiento en los isquiotibiales.", "Push your hips back, sliding the bar down your legs with a neutral spine, until you feel the hamstrings stretch."),
                L10n("Vuelve a la vertical empujando la cadera hacia delante y contrayendo los glúteos.", "Return to standing by driving your hips forward and squeezing your glutes."),
            ],
            mistakes: [
                L10n("Redondear la espalda para bajar más la barra.", "Rounding the back to get the bar lower."),
                L10n("Flexionar demasiado las rodillas y convertirlo en una sentadilla.", "Bending the knees too much and turning it into a squat."),
            ],
            alternatives: ["dumbbell_romanian_deadlift", "good_morning", "lying_leg_curl"]
        ),
        ExerciseDefinition(
            id: "dumbbell_romanian_deadlift",
            name: L10n("Peso muerto rumano con mancuernas", "Dumbbell Romanian Deadlift"),
            primary: .hamstrings,
            secondary: [.glutes, .lowerBack],
            equipment: .dumbbell,
            pattern: .hinge,
            difficulty: .beginner,
            isCompound: true,
            summary: L10n("Peso muerto rumano con mancuernas, más accesible y con una trayectoria más libre.", "A Romanian deadlift with dumbbells, more accessible and with a freer path."),
            technique: [
                L10n("De pie con una mancuerna en cada mano delante de los muslos y las rodillas ligeramente flexionadas.", "Stand with a dumbbell in each hand in front of your thighs and knees slightly bent."),
                L10n("Lleva la cadera atrás bajando las mancuernas cerca de las piernas hasta media espinilla.", "Push your hips back, lowering the dumbbells close to your legs to mid-shin."),
                L10n("Sube extendiendo la cadera sin hiperextender la zona lumbar.", "Stand up by extending your hips without hyperextending the lower back."),
            ],
            mistakes: [
                L10n("Alejar las mancuernas del cuerpo.", "Letting the dumbbells drift away from the body."),
                L10n("Mirar al frente forzando el cuello durante la bajada.", "Looking forward and straining the neck on the way down."),
            ],
            alternatives: ["romanian_deadlift", "good_morning", "seated_leg_curl"]
        ),
        ExerciseDefinition(
            id: "good_morning",
            name: L10n("Buenos días con barra", "Good Morning"),
            primary: .hamstrings,
            secondary: [.glutes, .lowerBack],
            equipment: .barbell,
            pattern: .hinge,
            difficulty: .advanced,
            isCompound: true,
            summary: L10n("Bisagra de cadera con la barra sobre la espalda para isquiotibiales, glúteos y erectores espinales.", "A hip hinge with the bar on the back for the hamstrings, glutes and spinal erectors."),
            technique: [
                L10n("Coloca la barra sobre los trapecios con los pies a la anchura de las caderas y las rodillas algo flexionadas.", "Set the bar on your traps with feet hip-width apart and knees slightly bent."),
                L10n("Lleva la cadera hacia atrás inclinando el torso con la espalda neutra hasta casi la horizontal.", "Push your hips back, inclining your torso with a neutral spine until nearly horizontal."),
                L10n("Vuelve a la vertical extendiendo la cadera.", "Return to upright by extending your hips."),
            ],
            mistakes: [
                L10n("Empezar con demasiada carga.", "Starting with too much weight."),
                L10n("Redondear la zona lumbar en la parte baja.", "Rounding the lower back at the bottom."),
            ],
            alternatives: ["romanian_deadlift", "back_extension", "dumbbell_romanian_deadlift"]
        ),
        ExerciseDefinition(
            id: "lying_leg_curl",
            name: L10n("Curl femoral tumbado", "Lying Leg Curl"),
            primary: .hamstrings,
            secondary: [.calves],
            equipment: .machine,
            pattern: .kneeFlexion,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Flexión de rodilla tumbado boca abajo en máquina para los isquiotibiales.", "Knee flexion lying face down on a machine for the hamstrings."),
            technique: [
                L10n("Túmbate boca abajo con las rodillas justo fuera del banco y el rodillo sobre los tobillos.", "Lie face down with your knees just off the bench and the roller on your ankles."),
                L10n("Flexiona las rodillas llevando los talones hacia los glúteos sin levantar la cadera.", "Curl your heels toward your glutes without lifting your hips."),
                L10n("Baja lentamente hasta casi extender las piernas.", "Lower slowly until your legs are nearly straight."),
            ],
            mistakes: [
                L10n("Levantar la cadera del banco al flexionar.", "Lifting the hips off the bench as you curl."),
                L10n("Dejar caer el peso en la bajada.", "Letting the weight drop on the way down."),
            ],
            alternatives: ["seated_leg_curl", "nordic_curl", "romanian_deadlift"]
        ),
        ExerciseDefinition(
            id: "seated_leg_curl",
            name: L10n("Curl femoral sentado", "Seated Leg Curl"),
            primary: .hamstrings,
            secondary: [.calves],
            equipment: .machine,
            pattern: .kneeFlexion,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Flexión de rodilla sentado, con la cadera flexionada y los isquiotibiales en mayor estiramiento.", "Seated knee flexion, with the hips flexed and the hamstrings under a greater stretch."),
            technique: [
                L10n("Ajusta el respaldo para alinear las rodillas con el eje y fija el cojín sobre los muslos.", "Adjust the backrest to line your knees up with the pivot and lock the pad over your thighs."),
                L10n("Flexiona las rodillas llevando los talones hacia abajo y atrás todo lo posible.", "Curl your heels down and back as far as possible."),
                L10n("Extiende despacio hasta casi estirar las piernas.", "Extend slowly until your legs are nearly straight."),
            ],
            mistakes: [
                L10n("Despegar la cadera del asiento.", "Lifting the hips off the seat."),
                L10n("Recortar la extensión y perder el estiramiento.", "Cutting the extension short and losing the stretch."),
            ],
            alternatives: ["lying_leg_curl", "nordic_curl", "romanian_deadlift"]
        ),
        ExerciseDefinition(
            id: "nordic_curl",
            name: L10n("Curl nórdico", "Nordic Hamstring Curl"),
            primary: .hamstrings,
            secondary: [.calves],
            equipment: .bodyweight,
            pattern: .kneeFlexion,
            difficulty: .advanced,
            isCompound: false,
            summary: L10n("Flexión de rodilla excéntrica con el peso corporal, muy exigente para los isquiotibiales.", "An eccentric bodyweight knee flexion that is very demanding on the hamstrings."),
            technique: [
                L10n("Arrodíllate sobre una superficie acolchada con los tobillos fijados y el cuerpo recto de rodillas a cabeza.", "Kneel on a padded surface with your ankles anchored and your body straight from knees to head."),
                L10n("Déjate caer hacia delante lo más lento posible resistiendo con los isquiotibiales.", "Lower yourself forward as slowly as possible, resisting with your hamstrings."),
                L10n("Apóyate con las manos al final y vuelve arriba ayudándote lo justo con un empujón.", "Catch yourself with your hands at the bottom and return with as little push as needed."),
            ],
            mistakes: [
                L10n("Flexionar la cadera en lugar de mantener el cuerpo recto.", "Bending at the hips instead of keeping the body straight."),
                L10n("Dejarse caer sin controlar la fase excéntrica.", "Dropping without controlling the eccentric phase."),
            ],
            alternatives: ["lying_leg_curl", "seated_leg_curl", "romanian_deadlift"]
        ),
        ExerciseDefinition(
            id: "kettlebell_swing",
            name: L10n("Swing con kettlebell", "Kettlebell Swing"),
            primary: .glutes,
            secondary: [.hamstrings, .lowerBack],
            equipment: .kettlebell,
            pattern: .hinge,
            difficulty: .intermediate,
            isCompound: true,
            loadKind: .singleImplement,
            summary: L10n("Bisagra de cadera explosiva con kettlebell para la potencia de glúteos e isquiotibiales.", "An explosive kettlebell hip hinge for glute and hamstring power."),
            technique: [
                L10n("Con la kettlebell delante de ti, flexiona la cadera con la espalda neutra y sujétala con ambas manos.", "With the kettlebell in front of you, hinge at the hips with a neutral spine and grab it with both hands."),
                L10n("Llévala hacia atrás entre las piernas y extiende la cadera con fuerza para proyectarla hasta la altura del pecho.", "Hike it back between your legs and snap your hips forward to send it to chest height."),
                L10n("Deja que baje sola y absorbe con la cadera, sin flexionar las rodillas como en una sentadilla.", "Let it fall and absorb with your hips, without squatting the movement."),
            ],
            mistakes: [
                L10n("Levantar la kettlebell con los brazos y los hombros.", "Lifting the kettlebell with the arms and shoulders."),
                L10n("Hiperextender la zona lumbar arriba.", "Hyperextending the lower back at the top."),
            ],
            alternatives: ["cable_pull_through", "romanian_deadlift", "hip_thrust"]
        ),
        ExerciseDefinition(
            id: "hip_thrust",
            name: L10n("Hip thrust con barra", "Barbell Hip Thrust"),
            primary: .glutes,
            secondary: [.hamstrings],
            equipment: .barbell,
            pattern: .hinge,
            difficulty: .intermediate,
            isCompound: true,
            summary: L10n("Extensión de cadera con la espalda apoyada en un banco, el ejercicio principal para el glúteo mayor.", "Hip extension with the back supported on a bench, the main exercise for the gluteus maximus."),
            technique: [
                L10n("Apoya la parte alta de la espalda en un banco con la barra acolchada sobre la cadera y los pies a la anchura de los hombros.", "Rest your upper back on a bench with the padded bar over your hips and feet shoulder-width apart."),
                L10n("Empuja con los talones elevando la cadera hasta alinear rodillas, cadera y hombros, con la barbilla recogida.", "Drive through your heels, lifting your hips until knees, hips and shoulders are in line, chin tucked."),
                L10n("Aprieta los glúteos un segundo arriba y baja de forma controlada.", "Squeeze your glutes for a second at the top and lower under control."),
            ],
            mistakes: [
                L10n("Hiperextender la zona lumbar en lugar de extender la cadera.", "Hyperextending the lower back instead of extending the hips."),
                L10n("Colocar los pies demasiado lejos o demasiado cerca.", "Placing the feet too far away or too close."),
            ],
            alternatives: ["smith_hip_thrust", "glute_bridge", "cable_pull_through"]
        ),
        ExerciseDefinition(
            id: "smith_hip_thrust",
            name: L10n("Hip thrust en multipower", "Smith Machine Hip Thrust"),
            primary: .glutes,
            secondary: [.hamstrings],
            equipment: .smith,
            pattern: .hinge,
            difficulty: .beginner,
            isCompound: true,
            summary: L10n("Hip thrust en máquina Smith, con la barra guiada y más fácil de colocar.", "A hip thrust on the Smith machine, with a guided bar that is easier to set up."),
            technique: [
                L10n("Coloca un banco perpendicular a la barra y siéntate con la barra acolchada sobre la cadera.", "Set a bench perpendicular to the bar and sit with the padded bar over your hips."),
                L10n("Desbloquea la barra y eleva la cadera hasta la extensión completa.", "Unlock the bar and lift your hips to full extension."),
                L10n("Baja lentamente sin apoyar del todo y bloquea la barra al terminar.", "Lower slowly without fully resting and rack the bar when finished."),
            ],
            mistakes: [
                L10n("Situar el banco de modo que la barra no quede sobre la cadera.", "Positioning the bench so the bar does not sit over the hips."),
                L10n("Empujar con las puntas de los pies.", "Pushing through the toes."),
            ],
            alternatives: ["hip_thrust", "glute_bridge", "cable_glute_kickback"]
        ),
        ExerciseDefinition(
            id: "glute_bridge",
            name: L10n("Puente de glúteos", "Glute Bridge"),
            primary: .glutes,
            secondary: [.hamstrings],
            equipment: .bodyweight,
            pattern: .hinge,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Extensión de cadera tumbado en el suelo, la versión más sencilla del hip thrust.", "Hip extension lying on the floor, the simplest version of the hip thrust."),
            technique: [
                L10n("Túmbate boca arriba con las rodillas flexionadas y los pies apoyados cerca de los glúteos.", "Lie on your back with knees bent and feet flat near your glutes."),
                L10n("Eleva la cadera empujando con los talones hasta alinear rodillas, cadera y hombros.", "Lift your hips by pushing through your heels until knees, hips and shoulders are in line."),
                L10n("Mantén la contracción uno o dos segundos y baja despacio.", "Hold the contraction for one or two seconds and lower slowly."),
            ],
            mistakes: [
                L10n("Arquear la zona lumbar en la parte alta.", "Arching the lower back at the top."),
                L10n("Empujar con las puntas en lugar de con los talones.", "Pushing through the toes instead of the heels."),
            ],
            alternatives: ["hip_thrust", "smith_hip_thrust", "cable_pull_through"]
        ),
        ExerciseDefinition(
            id: "cable_glute_kickback",
            name: L10n("Patada de glúteo en polea", "Cable Glute Kickback"),
            primary: .glutes,
            secondary: [.hamstrings],
            equipment: .cable,
            pattern: .hinge,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Extensión de cadera unilateral en polea baja con tobillera para aislar el glúteo.", "Unilateral hip extension on the low pulley with an ankle strap to isolate the glute."),
            technique: [
                L10n("Colócate frente a la polea baja con la tobillera puesta, el torso algo inclinado y las manos en el soporte.", "Face the low pulley wearing the ankle strap, torso slightly inclined and hands on the frame."),
                L10n("Lleva la pierna hacia atrás extendiendo la cadera sin arquear la zona lumbar.", "Drive the leg back by extending the hip without arching your lower back."),
                L10n("Regresa de forma controlada hasta que la pierna quede bajo la cadera.", "Return under control until the leg is back under your hip."),
            ],
            mistakes: [
                L10n("Arquear la espalda para llevar la pierna más alto.", "Arching the back to get the leg higher."),
                L10n("Balancear la pierna con impulso.", "Swinging the leg with momentum."),
            ],
            alternatives: ["hip_thrust", "glute_bridge", "cable_pull_through"]
        ),
        ExerciseDefinition(
            id: "cable_pull_through",
            name: L10n("Pull-through en polea", "Cable Pull-Through"),
            primary: .glutes,
            secondary: [.hamstrings],
            equipment: .cable,
            pattern: .hinge,
            difficulty: .beginner,
            isCompound: true,
            summary: L10n("Bisagra de cadera con la polea entre las piernas, para glúteos e isquiotibiales con poca carga lumbar.", "A hip hinge with the cable between the legs, for the glutes and hamstrings with little lower-back load."),
            technique: [
                L10n("De espaldas a la polea baja, sujeta la cuerda entre las piernas y da unos pasos adelante.", "Facing away from the low pulley, hold the rope between your legs and take a few steps forward."),
                L10n("Lleva la cadera hacia atrás con la espalda neutra dejando que la cuerda pase entre las piernas.", "Push your hips back with a neutral spine, letting the rope travel between your legs."),
                L10n("Extiende la cadera con fuerza hasta quedar erguido y aprieta los glúteos.", "Drive your hips forward until you stand tall and squeeze your glutes."),
            ],
            mistakes: [
                L10n("Tirar de la cuerda con los brazos.", "Pulling the rope with the arms."),
                L10n("Convertir la bisagra en una sentadilla.", "Turning the hinge into a squat."),
            ],
            alternatives: ["kettlebell_swing", "hip_thrust", "romanian_deadlift"]
        ),
        ExerciseDefinition(
            id: "hip_abduction_machine",
            name: L10n("Abductores en máquina", "Hip Abduction Machine"),
            primary: .glutes,
            secondary: [],
            equipment: .machine,
            pattern: .hipAbduction,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Abducción de cadera sentado en máquina para el glúteo medio y menor.", "Seated hip abduction on a machine for the gluteus medius and minimus."),
            technique: [
                L10n("Siéntate con la espalda apoyada y la cara externa de los muslos contra los cojines.", "Sit with your back supported and the outsides of your thighs against the pads."),
                L10n("Separa las piernas todo lo posible empujando con la parte externa de las rodillas.", "Push your legs apart as far as possible through the outsides of your knees."),
                L10n("Cierra lentamente sin que las placas lleguen a apoyarse.", "Close slowly without letting the plates touch down."),
            ],
            mistakes: [
                L10n("Usar impulso y repeticiones cortas.", "Using momentum and short reps."),
                L10n("Arquear la zona lumbar despegándola del respaldo.", "Arching the lower back off the pad."),
            ],
            alternatives: ["band_lateral_walk", "cable_glute_kickback", "glute_bridge"]
        ),
        ExerciseDefinition(
            id: "band_lateral_walk",
            name: L10n("Pasos laterales con banda", "Band Lateral Walk"),
            primary: .glutes,
            secondary: [],
            equipment: .band,
            pattern: .hipAbduction,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Desplazamiento lateral con minibanda para activar y fortalecer el glúteo medio.", "A lateral shuffle with a mini band to activate and strengthen the gluteus medius."),
            technique: [
                L10n("Coloca una minibanda por encima de las rodillas o en los tobillos y adopta una semisentadilla.", "Place a mini band above your knees or around your ankles and drop into a quarter squat."),
                L10n("Da un paso lateral manteniendo la tensión de la banda y las puntas de los pies al frente.", "Step sideways, keeping band tension and your toes pointing forward."),
                L10n("Acerca la otra pierna sin juntar del todo los pies y repite en ambas direcciones.", "Bring the other leg in without letting your feet touch and repeat in both directions."),
            ],
            mistakes: [
                L10n("Dejar que las rodillas se hundan hacia dentro.", "Letting the knees cave inward."),
                L10n("Balancear el torso de lado a lado.", "Rocking the torso from side to side."),
            ],
            alternatives: ["hip_abduction_machine", "glute_bridge", "cable_glute_kickback"]
        ),
        ExerciseDefinition(
            id: "sumo_deadlift",
            name: L10n("Peso muerto sumo", "Sumo Deadlift"),
            primary: .glutes,
            secondary: [.quads, .adductors, .lowerBack],
            equipment: .barbell,
            pattern: .hinge,
            difficulty: .advanced,
            isCompound: true,
            summary: L10n("Peso muerto con postura amplia y agarre por dentro de las piernas, con el torso más vertical.", "A deadlift with a wide stance and the grip inside the legs, with a more upright torso."),
            technique: [
                L10n("Abre los pies bastante más que los hombros con las puntas hacia fuera y agarra la barra por dentro de las rodillas.", "Set your feet well outside shoulder width with toes out and grip the bar inside your knees."),
                L10n("Abre las rodillas, saca pecho con la espalda neutra y empuja el suelo hasta despegar la barra.", "Push your knees out, lift your chest with a neutral spine and push the floor to break the bar off the ground."),
                L10n("Extiende caderas y rodillas hasta quedar erguido y baja la barra controlada.", "Extend your hips and knees until you stand tall, then lower the bar under control."),
            ],
            mistakes: [
                L10n("Dejar que las rodillas se cierren al despegar.", "Letting the knees collapse inward off the floor."),
                L10n("Subir primero la cadera y terminar tirando con la espalda.", "Letting the hips shoot up first and finishing with the back."),
            ],
            alternatives: ["deadlift", "romanian_deadlift", "hip_thrust"]
        ),
    ]
}
