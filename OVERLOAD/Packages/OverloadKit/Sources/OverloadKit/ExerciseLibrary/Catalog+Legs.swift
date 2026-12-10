import Foundation

// MARK: - Piernas (cuádriceps, aductores y gemelos)

extension ExerciseCatalog {
    static let legsA: [ExerciseDefinition] = [
        ExerciseDefinition(
            id: "back_squat",
            name: L10n("Sentadilla trasera con barra", "Back Squat"),
            primary: .quads,
            secondary: [.glutes, .adductors, .lowerBack],
            equipment: .barbell,
            pattern: .squat,
            difficulty: .intermediate,
            isCompound: true,
            summary: L10n("Sentadilla con la barra sobre la espalda alta, el ejercicio básico para el tren inferior.", "A squat with the bar on the upper back, the fundamental lower-body lift."),
            technique: [
                L10n("Coloca la barra sobre los trapecios, saca la barra y sitúa los pies a la anchura de los hombros con las puntas algo abiertas.", "Set the bar on your traps, unrack it and place your feet shoulder-width apart with toes slightly out."),
                L10n("Toma aire, contrae el abdomen y baja flexionando caderas y rodillas hasta que la cadera quede a la altura de las rodillas o por debajo.", "Take a breath, brace and descend by bending hips and knees until your hip crease is at or below knee level."),
                L10n("Sube empujando el suelo con todo el pie y manteniendo las rodillas alineadas con las puntas.", "Stand up by driving through the whole foot, keeping your knees tracking over your toes."),
            ],
            mistakes: [
                L10n("Dejar que las rodillas se hundan hacia dentro al subir.", "Letting the knees cave inward on the way up."),
                L10n("Redondear la zona lumbar o levantar los talones en la parte baja.", "Rounding the lower back or lifting the heels at the bottom."),
            ],
            alternatives: ["front_squat", "hack_squat", "smith_squat"]
        ),
        ExerciseDefinition(
            id: "front_squat",
            name: L10n("Sentadilla frontal con barra", "Front Squat"),
            primary: .quads,
            secondary: [.glutes, .lowerBack],
            equipment: .barbell,
            pattern: .squat,
            difficulty: .advanced,
            isCompound: true,
            summary: L10n("Sentadilla con la barra sobre los deltoides anteriores, con el torso más vertical y mayor énfasis en el cuádriceps.", "A squat with the bar on the front delts, with a more upright torso and greater quad emphasis."),
            technique: [
                L10n("Apoya la barra sobre los deltoides con los codos altos y los pies a la anchura de los hombros.", "Rest the bar on your delts with elbows high and feet shoulder-width apart."),
                L10n("Baja manteniendo el torso erguido y los codos arriba hasta superar la paralela.", "Descend keeping your torso upright and elbows up until you pass parallel."),
                L10n("Sube empujando el suelo sin dejar caer los codos.", "Stand up by pushing the floor without letting your elbows drop."),
            ],
            mistakes: [
                L10n("Dejar caer los codos y redondear la parte alta de la espalda.", "Dropping the elbows and rounding the upper back."),
                L10n("Sujetar la barra con las manos en lugar de apoyarla en los hombros.", "Holding the bar in the hands instead of resting it on the shoulders."),
            ],
            alternatives: ["back_squat", "goblet_squat", "hack_squat"]
        ),
        ExerciseDefinition(
            id: "hack_squat",
            name: L10n("Sentadilla hack", "Hack Squat"),
            primary: .quads,
            secondary: [.glutes],
            equipment: .machine,
            pattern: .squat,
            difficulty: .beginner,
            isCompound: true,
            summary: L10n("Sentadilla guiada en máquina inclinada con gran estabilidad y énfasis en el cuádriceps.", "A guided squat on an angled machine with high stability and quad emphasis."),
            technique: [
                L10n("Apoya la espalda y los hombros en los cojines y coloca los pies en la plataforma a la anchura de los hombros.", "Set your back and shoulders against the pads and place your feet shoulder-width on the platform."),
                L10n("Desbloquea la máquina y baja de forma controlada hasta una flexión profunda de rodillas.", "Unlock the machine and lower under control into deep knee flexion."),
                L10n("Empuja la plataforma hasta casi extender las rodillas sin bloquearlas.", "Push the platform until your knees are nearly extended without locking them."),
            ],
            mistakes: [
                L10n("Despegar los talones de la plataforma.", "Lifting the heels off the platform."),
                L10n("Recortar la profundidad para mover más carga.", "Cutting depth short to move more weight."),
            ],
            alternatives: ["leg_press", "back_squat", "smith_squat"]
        ),
        ExerciseDefinition(
            id: "leg_press",
            name: L10n("Prensa de piernas", "Leg Press"),
            primary: .quads,
            secondary: [.glutes, .adductors],
            equipment: .machine,
            pattern: .squat,
            difficulty: .beginner,
            isCompound: true,
            summary: L10n("Empuje de piernas en máquina que permite cargas altas sin exigir a la espalda.", "A machine leg push that allows heavy loads without taxing the back."),
            technique: [
                L10n("Siéntate con la espalda y la cadera bien apoyadas y los pies en el centro de la plataforma a la anchura de los hombros.", "Sit with your back and hips firmly against the pad and feet shoulder-width in the middle of the platform."),
                L10n("Baja la plataforma flexionando las rodillas hacia el pecho sin que la pelvis se despegue del asiento.", "Lower the platform by bending your knees toward your chest without your pelvis lifting off the seat."),
                L10n("Empuja hasta casi extender las rodillas sin bloquearlas.", "Push until your knees are nearly extended without locking them."),
            ],
            mistakes: [
                L10n("Despegar la cadera y redondear la zona lumbar en la parte baja.", "Lifting the hips and rounding the lower back at the bottom."),
                L10n("Bloquear las rodillas con brusquedad arriba.", "Snapping the knees into lockout at the top."),
            ],
            alternatives: ["hack_squat", "back_squat", "smith_squat"]
        ),
        ExerciseDefinition(
            id: "smith_squat",
            name: L10n("Sentadilla en multipower", "Smith Machine Squat"),
            primary: .quads,
            secondary: [.glutes, .adductors],
            equipment: .smith,
            pattern: .squat,
            difficulty: .beginner,
            isCompound: true,
            summary: L10n("Sentadilla en máquina Smith con trayectoria guiada y menor exigencia de equilibrio.", "A squat on the Smith machine with a guided path and lower balance demand."),
            technique: [
                L10n("Coloca la barra sobre los trapecios y adelanta ligeramente los pies respecto a la barra.", "Set the bar on your traps and place your feet slightly in front of the bar."),
                L10n("Desbloquea la barra y baja hasta que los muslos queden paralelos al suelo o por debajo.", "Unlock the bar and lower until your thighs are parallel to the floor or below."),
                L10n("Sube empujando con todo el pie y bloquea la barra al terminar.", "Stand up by pushing through the whole foot and rack the bar when finished."),
            ],
            mistakes: [
                L10n("Colocar los pies demasiado atrás y levantar los talones.", "Placing the feet too far back and lifting the heels."),
                L10n("No ajustar los topes de seguridad.", "Not setting the safety stops."),
            ],
            alternatives: ["back_squat", "hack_squat", "leg_press"]
        ),
        ExerciseDefinition(
            id: "goblet_squat",
            name: L10n("Sentadilla goblet", "Goblet Squat"),
            primary: .quads,
            secondary: [.glutes, .adductors],
            equipment: .kettlebell,
            pattern: .squat,
            difficulty: .beginner,
            isCompound: true,
            loadKind: .singleImplement,
            summary: L10n("Sentadilla sujetando una kettlebell o mancuerna contra el pecho, ideal para aprender el patrón.", "A squat holding a kettlebell or dumbbell against the chest, ideal for learning the pattern."),
            technique: [
                L10n("Sujeta la kettlebell por las asas contra el pecho con los codos hacia abajo.", "Hold the kettlebell by the horns against your chest with your elbows pointing down."),
                L10n("Baja entre las piernas con el torso erguido hasta que los codos queden por dentro de las rodillas.", "Sit down between your legs with an upright torso until your elbows are inside your knees."),
                L10n("Sube empujando el suelo y manteniendo la kettlebell pegada al pecho.", "Stand up by pushing the floor, keeping the kettlebell against your chest."),
            ],
            mistakes: [
                L10n("Dejar que el peso tire del torso hacia delante.", "Letting the weight pull the torso forward."),
                L10n("Hundir las rodillas hacia dentro.", "Letting the knees cave inward."),
            ],
            alternatives: ["bodyweight_squat", "front_squat", "leg_press"]
        ),
        ExerciseDefinition(
            id: "bulgarian_split_squat",
            name: L10n("Sentadilla búlgara", "Bulgarian Split Squat"),
            primary: .quads,
            secondary: [.glutes, .adductors],
            equipment: .dumbbell,
            pattern: .lunge,
            difficulty: .intermediate,
            isCompound: true,
            summary: L10n("Sentadilla a una pierna con el pie trasero elevado, muy exigente para cuádriceps y glúteo.", "A single-leg squat with the rear foot elevated, highly demanding for the quads and glutes."),
            technique: [
                L10n("Con una mancuerna en cada mano, apoya el empeine del pie trasero en un banco y adelanta la otra pierna.", "With a dumbbell in each hand, place the top of your rear foot on a bench and step the other leg forward."),
                L10n("Baja en vertical flexionando la rodilla delantera hasta que el muslo quede paralelo al suelo.", "Drop straight down by bending your front knee until your thigh is parallel to the floor."),
                L10n("Empuja con el pie delantero hasta casi extender la rodilla.", "Push through your front foot until the knee is nearly extended."),
            ],
            mistakes: [
                L10n("Colocar el pie delantero demasiado cerca del banco.", "Placing the front foot too close to the bench."),
                L10n("Impulsarse con la pierna trasera.", "Pushing off with the rear leg."),
            ],
            alternatives: ["walking_lunge", "reverse_lunge", "step_up"]
        ),
        ExerciseDefinition(
            id: "walking_lunge",
            name: L10n("Zancadas caminando", "Walking Lunge"),
            primary: .quads,
            secondary: [.glutes, .adductors],
            equipment: .dumbbell,
            pattern: .lunge,
            difficulty: .beginner,
            isCompound: true,
            summary: L10n("Zancadas alternas avanzando con mancuernas para cuádriceps y glúteos.", "Alternating forward lunges with dumbbells for the quads and glutes."),
            technique: [
                L10n("De pie con una mancuerna en cada mano, da un paso largo hacia delante.", "Stand with a dumbbell in each hand and take a long step forward."),
                L10n("Baja hasta que la rodilla trasera casi toque el suelo, con el torso erguido.", "Lower until your back knee almost touches the floor, with your torso upright."),
                L10n("Empuja con la pierna delantera y avanza con la otra pierna a la siguiente zancada.", "Drive through your front leg and bring the other leg through into the next step."),
            ],
            mistakes: [
                L10n("Dar pasos demasiado cortos y levantar el talón delantero.", "Taking steps too short and lifting the front heel."),
                L10n("Dejar que la rodilla delantera se hunda hacia dentro.", "Letting the front knee cave inward."),
            ],
            alternatives: ["reverse_lunge", "bulgarian_split_squat", "step_up"]
        ),
        ExerciseDefinition(
            id: "reverse_lunge",
            name: L10n("Zancada atrás con mancuernas", "Dumbbell Reverse Lunge"),
            primary: .quads,
            secondary: [.glutes, .adductors],
            equipment: .dumbbell,
            pattern: .lunge,
            difficulty: .beginner,
            isCompound: true,
            summary: L10n("Zancada dando el paso hacia atrás, más estable y amable con las rodillas.", "A lunge stepping backward, more stable and easier on the knees."),
            technique: [
                L10n("De pie con una mancuerna en cada mano, da un paso largo hacia atrás apoyando la punta del pie.", "Stand with a dumbbell in each hand and take a long step back onto the ball of your foot."),
                L10n("Baja hasta que la rodilla trasera casi toque el suelo, con el peso en el pie delantero.", "Lower until your back knee almost touches the floor, with your weight on the front foot."),
                L10n("Empuja con la pierna delantera para volver a la posición inicial.", "Push through your front leg to return to the start."),
            ],
            mistakes: [
                L10n("Impulsarse con la pierna trasera.", "Pushing off with the rear leg."),
                L10n("Inclinar demasiado el torso y perder el equilibrio.", "Leaning the torso too far and losing balance."),
            ],
            alternatives: ["walking_lunge", "bulgarian_split_squat", "step_up"]
        ),
        ExerciseDefinition(
            id: "step_up",
            name: L10n("Subida al cajón con mancuernas", "Dumbbell Step-Up"),
            primary: .quads,
            secondary: [.glutes],
            equipment: .dumbbell,
            pattern: .lunge,
            difficulty: .beginner,
            isCompound: true,
            summary: L10n("Subida a un cajón o banco a una pierna para cuádriceps y glúteo.", "Stepping up onto a box or bench on one leg for the quads and glutes."),
            technique: [
                L10n("Coloca un pie completo sobre un cajón a la altura de la rodilla, con una mancuerna en cada mano.", "Place one whole foot on a knee-high box with a dumbbell in each hand."),
                L10n("Sube extendiendo la pierna apoyada sin impulsarte con la de abajo.", "Step up by extending the working leg without pushing off the lower one."),
                L10n("Baja lentamente controlando el descenso con la misma pierna.", "Lower slowly, controlling the descent with the same leg."),
            ],
            mistakes: [
                L10n("Impulsarse con el pie que queda en el suelo.", "Pushing off the foot on the floor."),
                L10n("Dejarse caer en la bajada.", "Dropping down on the descent."),
            ],
            alternatives: ["bulgarian_split_squat", "reverse_lunge", "walking_lunge"]
        ),
        ExerciseDefinition(
            id: "leg_extension",
            name: L10n("Extensión de cuádriceps en máquina", "Leg Extension"),
            primary: .quads,
            secondary: [],
            equipment: .machine,
            pattern: .kneeExtension,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Extensión de rodilla en máquina que aísla el cuádriceps.", "Knee extension on a machine that isolates the quads."),
            technique: [
                L10n("Ajusta el respaldo para alinear la rodilla con el eje de la máquina y el rodillo sobre los tobillos.", "Adjust the backrest so your knees line up with the machine pivot and the roller sits on your ankles."),
                L10n("Extiende las rodillas hasta estirar las piernas y contrae el cuádriceps un instante.", "Extend your knees until your legs are straight and squeeze the quads briefly."),
                L10n("Baja lentamente hasta una flexión completa sin apoyar las placas.", "Lower slowly into full flexion without letting the plates touch down."),
            ],
            mistakes: [
                L10n("Levantar la cadera del asiento al extender.", "Lifting the hips off the seat as you extend."),
                L10n("Lanzar el peso con impulso y dejarlo caer.", "Kicking the weight up and letting it drop."),
            ],
            alternatives: ["hack_squat", "leg_press", "bodyweight_squat"]
        ),
        ExerciseDefinition(
            id: "bodyweight_squat",
            name: L10n("Sentadilla con peso corporal", "Bodyweight Squat"),
            primary: .quads,
            secondary: [.glutes],
            equipment: .bodyweight,
            pattern: .squat,
            difficulty: .beginner,
            isCompound: true,
            summary: L10n("Sentadilla sin carga externa para aprender el patrón, calentar o trabajar a altas repeticiones.", "A squat without external load for learning the pattern, warming up or high-rep work."),
            technique: [
                L10n("De pie con los pies a la anchura de los hombros y los brazos al frente.", "Stand with your feet shoulder-width apart and arms in front."),
                L10n("Baja flexionando caderas y rodillas hasta superar la paralela con los talones apoyados.", "Descend by bending hips and knees until you pass parallel with your heels down."),
                L10n("Sube empujando el suelo hasta extender caderas y rodillas.", "Stand up by pushing the floor until your hips and knees are extended."),
            ],
            mistakes: [
                L10n("Levantar los talones del suelo.", "Lifting the heels off the floor."),
                L10n("Dejar caer el pecho y redondear la espalda.", "Dropping the chest and rounding the back."),
            ],
            alternatives: ["goblet_squat", "leg_press", "walking_lunge"]
        ),
        ExerciseDefinition(
            id: "hip_adduction_machine",
            name: L10n("Aductores en máquina", "Hip Adduction Machine"),
            primary: .adductors,
            secondary: [],
            equipment: .machine,
            pattern: .hipAdduction,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Aducción de cadera sentado en máquina que aísla los aductores.", "Seated hip adduction on a machine that isolates the adductors."),
            technique: [
                L10n("Siéntate con la espalda apoyada y las piernas abiertas contra los cojines, en un rango cómodo.", "Sit with your back supported and legs open against the pads at a comfortable range."),
                L10n("Junta las piernas apretando los aductores hasta que los cojines se toquen.", "Bring your legs together, squeezing the adductors until the pads meet."),
                L10n("Abre lentamente hasta notar estiramiento en la cara interna del muslo.", "Open slowly until you feel a stretch along the inner thigh."),
            ],
            mistakes: [
                L10n("Abrir más de lo que permite la movilidad y forzar la ingle.", "Opening beyond your mobility and straining the groin."),
                L10n("Dejar que las placas golpeen entre repeticiones.", "Letting the plates slam between reps."),
            ],
            alternatives: ["cable_hip_adduction", "copenhagen_plank", "sumo_deadlift"]
        ),
        ExerciseDefinition(
            id: "cable_hip_adduction",
            name: L10n("Aducción de cadera en polea", "Cable Hip Adduction"),
            primary: .adductors,
            secondary: [],
            equipment: .cable,
            pattern: .hipAdduction,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Aducción de cadera de pie en polea baja con tobillera, trabajando una pierna cada vez.", "Standing hip adduction on the low pulley with an ankle strap, one leg at a time."),
            technique: [
                L10n("Colócate de lado junto a la polea baja con la tobillera en la pierna más cercana a la máquina.", "Stand side-on to the low pulley with the ankle strap on the leg nearest the machine."),
                L10n("Cruza la pierna por delante de la de apoyo con la rodilla extendida.", "Sweep the leg across in front of your standing leg with the knee straight."),
                L10n("Regresa despacio dejando que la pierna se abra hacia la polea.", "Return slowly, letting the leg open back toward the pulley."),
            ],
            mistakes: [
                L10n("Inclinar el torso para ayudar al movimiento.", "Leaning the torso to help the movement."),
                L10n("Rotar la cadera en lugar de mover la pierna en el plano lateral.", "Rotating the hips instead of moving the leg in the side plane."),
            ],
            alternatives: ["hip_adduction_machine", "copenhagen_plank", "sumo_deadlift"]
        ),
        ExerciseDefinition(
            id: "copenhagen_plank",
            name: L10n("Plancha Copenhague", "Copenhagen Plank"),
            primary: .adductors,
            secondary: [.abs],
            equipment: .bodyweight,
            pattern: .hipAdduction,
            difficulty: .advanced,
            isCompound: false,
            summary: L10n("Plancha lateral con la pierna superior apoyada en un banco, muy exigente para los aductores.", "A side plank with the top leg supported on a bench, very demanding for the adductors."),
            technique: [
                L10n("Túmbate de lado con el antebrazo en el suelo y la cara interna de la pierna superior sobre un banco.", "Lie on your side with your forearm on the floor and the inside of your top leg on a bench."),
                L10n("Eleva la cadera hasta alinear el cuerpo apretando la pierna superior contra el banco.", "Lift your hips until your body is in line, pressing the top leg into the bench."),
                L10n("Mantén la posición el tiempo previsto o sube y baja la cadera de forma controlada.", "Hold for the planned time or raise and lower your hips under control."),
            ],
            mistakes: [
                L10n("Dejar caer la cadera hacia el suelo.", "Letting the hips drop toward the floor."),
                L10n("Empezar con la palanca larga sin haber dominado el apoyo en la rodilla.", "Starting with the long lever before mastering the knee-supported version."),
            ],
            alternatives: ["hip_adduction_machine", "cable_hip_adduction", "side_plank"]
        ),
        ExerciseDefinition(
            id: "standing_calf_raise",
            name: L10n("Elevación de talones de pie en máquina", "Standing Calf Raise"),
            primary: .calves,
            secondary: [],
            equipment: .machine,
            pattern: .calfRaise,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Flexión plantar de pie con las rodillas extendidas, que enfatiza los gemelos.", "Standing plantar flexion with straight knees, emphasizing the gastrocnemius."),
            technique: [
                L10n("Apoya los hombros bajo los cojines y la parte delantera de los pies en el borde de la plataforma.", "Set your shoulders under the pads and the balls of your feet on the edge of the platform."),
                L10n("Baja los talones hasta notar un estiramiento profundo y haz una breve pausa.", "Lower your heels to a deep stretch and pause briefly."),
                L10n("Sube de puntillas lo más alto posible y aprieta arriba.", "Rise onto your toes as high as possible and squeeze at the top."),
            ],
            mistakes: [
                L10n("Rebotar en la parte baja usando el tendón de Aquiles.", "Bouncing at the bottom off the Achilles tendon."),
                L10n("Flexionar las rodillas para ayudarse.", "Bending the knees to assist."),
            ],
            alternatives: ["leg_press_calf_raise", "single_leg_calf_raise", "seated_calf_raise"]
        ),
        ExerciseDefinition(
            id: "seated_calf_raise",
            name: L10n("Elevación de talones sentado", "Seated Calf Raise"),
            primary: .calves,
            secondary: [],
            equipment: .machine,
            pattern: .calfRaise,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Flexión plantar sentado con las rodillas flexionadas, que enfatiza el sóleo.", "Seated plantar flexion with bent knees, emphasizing the soleus."),
            technique: [
                L10n("Siéntate con los cojines sobre la parte baja de los muslos y las puntas de los pies en la plataforma.", "Sit with the pads on your lower thighs and the balls of your feet on the platform."),
                L10n("Baja los talones hasta el máximo estiramiento y haz una pausa.", "Lower your heels to a full stretch and pause."),
                L10n("Eleva los talones lo más alto posible y contrae un segundo.", "Raise your heels as high as possible and squeeze for a second."),
            ],
            mistakes: [
                L10n("Hacer repeticiones cortas y rápidas.", "Doing short, fast reps."),
                L10n("Ayudarse tirando con los brazos de los agarres.", "Helping by pulling on the handles with the arms."),
            ],
            alternatives: ["standing_calf_raise", "leg_press_calf_raise", "single_leg_calf_raise"]
        ),
        ExerciseDefinition(
            id: "leg_press_calf_raise",
            name: L10n("Elevación de talones en prensa", "Leg Press Calf Raise"),
            primary: .calves,
            secondary: [],
            equipment: .machine,
            pattern: .calfRaise,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Flexión plantar en la prensa de piernas con las rodillas extendidas.", "Plantar flexion on the leg press with the knees extended."),
            technique: [
                L10n("Siéntate en la prensa y apoya solo la parte delantera de los pies en el borde inferior de la plataforma.", "Sit in the leg press and place only the balls of your feet on the lower edge of the platform."),
                L10n("Con las rodillas casi extendidas, deja que la plataforma lleve las puntas hacia ti hasta estirar los gemelos.", "With knees nearly straight, let the platform bring your toes toward you until the calves stretch."),
                L10n("Empuja con las puntas hasta la máxima flexión plantar.", "Push through the balls of your feet to full plantar flexion."),
            ],
            mistakes: [
                L10n("Quitar los seguros de la prensa y perder el apoyo de los pies.", "Releasing the safeties and letting the feet slip off the platform."),
                L10n("Flexionar y extender las rodillas en lugar de mover los tobillos.", "Bending and extending the knees instead of moving the ankles."),
            ],
            alternatives: ["standing_calf_raise", "seated_calf_raise", "single_leg_calf_raise"]
        ),
        ExerciseDefinition(
            id: "single_leg_calf_raise",
            name: L10n("Elevación de talón a una pierna", "Single-Leg Calf Raise"),
            primary: .calves,
            secondary: [],
            equipment: .bodyweight,
            pattern: .calfRaise,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Flexión plantar a una pierna sobre un escalón con el peso corporal.", "Single-leg plantar flexion on a step using body weight."),
            technique: [
                L10n("Apoya la parte delantera de un pie en un escalón y sujétate ligeramente para mantener el equilibrio.", "Place the ball of one foot on a step and hold on lightly for balance."),
                L10n("Baja el talón por debajo del escalón hasta estirar el gemelo.", "Lower your heel below the step until the calf stretches."),
                L10n("Sube de puntillas lo más alto posible y haz una pausa arriba.", "Rise onto your toes as high as possible and pause at the top."),
            ],
            mistakes: [
                L10n("Tirar con los brazos del apoyo para subir.", "Pulling on the support with the arms to get up."),
                L10n("Recortar el recorrido arriba y abajo.", "Cutting the range short at the top and bottom."),
            ],
            alternatives: ["standing_calf_raise", "seated_calf_raise", "leg_press_calf_raise"]
        ),
    ]

    /// Catálogo completo de piernas (dos archivos para aligerar el type checker).
    static let legs: [ExerciseDefinition] = legsA + legsB
}
