import Foundation

// MARK: - Core

extension ExerciseCatalog {
    static let core: [ExerciseDefinition] = [
        ExerciseDefinition(
            id: "cable_crunch",
            name: L10n("Crunch en polea alta", "Cable Crunch"),
            primary: .abs,
            secondary: [],
            equipment: .cable,
            pattern: .core,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Flexión de tronco de rodillas en polea alta, que permite sobrecargar el recto abdominal.", "A kneeling trunk flexion on the high pulley that lets you overload the rectus abdominis."),
            technique: [
                L10n("Arrodíllate frente a la polea alta sujetando la cuerda a los lados de la cabeza.", "Kneel facing the high pulley, holding the rope beside your head."),
                L10n("Flexiona la columna llevando los codos hacia las rodillas, sin mover la cadera.", "Flex your spine, bringing your elbows toward your knees without moving your hips."),
                L10n("Vuelve lentamente hasta estirar el abdomen sin soltar la tensión.", "Return slowly until your abs are stretched without releasing tension."),
            ],
            mistakes: [
                L10n("Tirar con los brazos o sentarse hacia los talones.", "Pulling with the arms or sitting back toward the heels."),
                L10n("Mantener la espalda recta y moverse solo desde la cadera.", "Keeping the back straight and moving only from the hips."),
            ],
            alternatives: ["machine_crunch", "crunch", "ab_wheel_rollout"]
        ),
        ExerciseDefinition(
            id: "hanging_leg_raise",
            name: L10n("Elevación de piernas colgado", "Hanging Leg Raise"),
            primary: .abs,
            secondary: [],
            equipment: .bodyweight,
            pattern: .core,
            difficulty: .intermediate,
            isCompound: false,
            summary: L10n("Elevación de piernas colgado de una barra para el recto abdominal y los flexores de cadera.", "Raising the legs while hanging from a bar for the rectus abdominis and hip flexors."),
            technique: [
                L10n("Cuélgate de una barra con los brazos extendidos y el cuerpo quieto.", "Hang from a bar with your arms extended and your body still."),
                L10n("Eleva las piernas hasta la horizontal o más, basculando la pelvis hacia arriba.", "Raise your legs to horizontal or higher, tilting your pelvis upward."),
                L10n("Baja de forma controlada sin balancearte.", "Lower under control without swinging."),
            ],
            mistakes: [
                L10n("Balancearse para ganar impulso.", "Swinging to gain momentum."),
                L10n("Subir solo las piernas sin enrollar la pelvis.", "Lifting only the legs without curling the pelvis."),
            ],
            alternatives: ["reverse_crunch", "cable_crunch", "ab_wheel_rollout"]
        ),
        ExerciseDefinition(
            id: "plank",
            name: L10n("Plancha abdominal", "Plank"),
            primary: .abs,
            secondary: [],
            equipment: .bodyweight,
            pattern: .core,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Isométrico en apoyo de antebrazos que entrena la estabilidad del tronco.", "A forearm-supported isometric that trains trunk stability."),
            technique: [
                L10n("Apoya los antebrazos y las puntas de los pies con los codos bajo los hombros.", "Support yourself on your forearms and toes with elbows under your shoulders."),
                L10n("Forma una línea recta de cabeza a talones contrayendo abdomen y glúteos.", "Form a straight line from head to heels, bracing your abs and glutes."),
                L10n("Mantén la posición respirando con normalidad durante el tiempo previsto.", "Hold the position while breathing normally for the planned time."),
            ],
            mistakes: [
                L10n("Dejar caer la cadera y arquear la zona lumbar.", "Letting the hips sag and the lower back arch."),
                L10n("Elevar los glúteos para descansar.", "Piking the hips up to rest."),
            ],
            alternatives: ["side_plank", "ab_wheel_rollout", "band_pallof_press"]
        ),
        ExerciseDefinition(
            id: "ab_wheel_rollout",
            name: L10n("Rueda abdominal", "Ab Wheel Rollout"),
            primary: .abs,
            secondary: [.lats],
            equipment: .bodyweight,
            pattern: .core,
            difficulty: .advanced,
            isCompound: false,
            summary: L10n("Extensión controlada con rueda que exige al abdomen resistir la extensión de la columna.", "A controlled rollout with a wheel that challenges the abs to resist spinal extension."),
            technique: [
                L10n("Arrodíllate con la rueda bajo los hombros y la pelvis en ligera retroversión.", "Kneel with the wheel under your shoulders and your pelvis slightly tucked."),
                L10n("Rueda hacia delante extendiendo el cuerpo hasta donde puedas sin arquear la zona lumbar.", "Roll forward, extending your body as far as you can without arching your lower back."),
                L10n("Vuelve a la posición inicial tirando con el abdomen y los dorsales.", "Return to the start by pulling with your abs and lats."),
            ],
            mistakes: [
                L10n("Dejar caer la cadera y arquear la zona lumbar.", "Letting the hips drop and the lower back arch."),
                L10n("Avanzar más de lo que se puede controlar.", "Rolling out farther than you can control."),
            ],
            alternatives: ["plank", "cable_crunch", "hanging_leg_raise"]
        ),
        ExerciseDefinition(
            id: "crunch",
            name: L10n("Crunch abdominal", "Crunch"),
            primary: .abs,
            secondary: [],
            equipment: .bodyweight,
            pattern: .core,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Flexión parcial de tronco en el suelo para el recto abdominal.", "A partial trunk flexion on the floor for the rectus abdominis."),
            technique: [
                L10n("Túmbate boca arriba con las rodillas flexionadas y las manos junto a las sienes o sobre el pecho.", "Lie on your back with knees bent and hands by your temples or on your chest."),
                L10n("Despega los omóplatos del suelo acercando las costillas a la pelvis.", "Lift your shoulder blades off the floor, bringing your ribs toward your pelvis."),
                L10n("Baja lentamente sin apoyar del todo la cabeza.", "Lower slowly without fully resting your head."),
            ],
            mistakes: [
                L10n("Tirar del cuello con las manos.", "Pulling on the neck with the hands."),
                L10n("Subir con impulso hasta sentarse.", "Using momentum to sit all the way up."),
            ],
            alternatives: ["cable_crunch", "machine_crunch", "reverse_crunch"]
        ),
        ExerciseDefinition(
            id: "reverse_crunch",
            name: L10n("Crunch inverso", "Reverse Crunch"),
            primary: .abs,
            secondary: [],
            equipment: .bodyweight,
            pattern: .core,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Flexión de tronco llevando la pelvis hacia el pecho, con énfasis en la parte baja del abdomen.", "Trunk flexion bringing the pelvis toward the chest, emphasizing the lower abs."),
            technique: [
                L10n("Túmbate boca arriba con las caderas y las rodillas a 90 grados y las manos a los lados.", "Lie on your back with hips and knees at 90 degrees and hands at your sides."),
                L10n("Enrolla la pelvis despegando la cadera del suelo y acercando las rodillas al pecho.", "Curl your pelvis, lifting your hips off the floor and bringing your knees toward your chest."),
                L10n("Baja de forma controlada hasta volver a apoyar la cadera.", "Lower under control until your hips are back on the floor."),
            ],
            mistakes: [
                L10n("Balancear las piernas con impulso.", "Swinging the legs with momentum."),
                L10n("Arquear la zona lumbar al bajar las piernas.", "Arching the lower back as the legs lower."),
            ],
            alternatives: ["hanging_leg_raise", "crunch", "cable_crunch"]
        ),
        ExerciseDefinition(
            id: "machine_crunch",
            name: L10n("Crunch en máquina", "Machine Crunch"),
            primary: .abs,
            secondary: [],
            equipment: .machine,
            pattern: .core,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Flexión de tronco en máquina con resistencia graduable para el recto abdominal.", "Trunk flexion on a machine with adjustable resistance for the rectus abdominis."),
            technique: [
                L10n("Ajusta el asiento, sujeta los agarres y fija los pies bajo los rodillos.", "Adjust the seat, hold the handles and hook your feet under the rollers."),
                L10n("Flexiona el tronco acercando las costillas a la pelvis.", "Flex your trunk, bringing your ribs toward your pelvis."),
                L10n("Vuelve despacio sin dejar que las placas se apoyen.", "Return slowly without letting the plates touch down."),
            ],
            mistakes: [
                L10n("Tirar con los brazos en lugar de con el abdomen.", "Pulling with the arms instead of the abs."),
                L10n("Usar demasiada carga y recortar el recorrido.", "Using too much weight and cutting the range short."),
            ],
            alternatives: ["cable_crunch", "crunch", "reverse_crunch"]
        ),
        ExerciseDefinition(
            id: "band_pallof_press",
            name: L10n("Press Pallof con banda", "Band Pallof Press"),
            primary: .abs,
            secondary: [],
            equipment: .band,
            pattern: .core,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Ejercicio antirrotación con banda que entrena los oblicuos y la estabilidad del tronco.", "An anti-rotation band exercise that trains the obliques and trunk stability."),
            technique: [
                L10n("Ancla la banda a la altura del pecho, colócate de lado y sujétala con ambas manos junto al esternón.", "Anchor the band at chest height, stand side-on and hold it with both hands at your sternum."),
                L10n("Extiende los brazos al frente resistiendo la rotación que provoca la banda.", "Press your arms straight out, resisting the rotation the band creates."),
                L10n("Mantén uno o dos segundos y vuelve al pecho de forma controlada.", "Hold for one or two seconds and return to your chest under control."),
            ],
            mistakes: [
                L10n("Dejar que el torso gire hacia el anclaje.", "Letting the torso rotate toward the anchor."),
                L10n("Colocarse demasiado cerca del anclaje, sin tensión suficiente.", "Standing too close to the anchor without enough tension."),
            ],
            alternatives: ["cable_woodchop", "side_plank", "plank"]
        ),
        ExerciseDefinition(
            id: "side_plank",
            name: L10n("Plancha lateral", "Side Plank"),
            primary: .abs,
            secondary: [],
            equipment: .bodyweight,
            pattern: .core,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Isométrico lateral que trabaja los oblicuos y la estabilidad lateral del tronco.", "A lateral isometric that works the obliques and lateral trunk stability."),
            technique: [
                L10n("Túmbate de lado con el antebrazo en el suelo y el codo bajo el hombro.", "Lie on your side with your forearm on the floor and elbow under your shoulder."),
                L10n("Eleva la cadera hasta formar una línea recta de cabeza a pies.", "Lift your hips until you form a straight line from head to feet."),
                L10n("Mantén la posición sin dejar caer la cadera y repite con el otro lado.", "Hold without letting the hips drop and repeat on the other side."),
            ],
            mistakes: [
                L10n("Dejar caer la cadera hacia el suelo.", "Letting the hips drop toward the floor."),
                L10n("Rotar el torso hacia delante.", "Rotating the torso forward."),
            ],
            alternatives: ["plank", "band_pallof_press", "kettlebell_suitcase_carry"]
        ),
        ExerciseDefinition(
            id: "cable_woodchop",
            name: L10n("Leñador en polea", "Cable Woodchop"),
            primary: .abs,
            secondary: [],
            equipment: .cable,
            pattern: .core,
            difficulty: .beginner,
            isCompound: false,
            summary: L10n("Rotación de tronco en diagonal con polea para los oblicuos.", "A diagonal trunk rotation on the cable for the obliques."),
            technique: [
                L10n("Coloca la polea alta, sitúate de lado y sujeta el agarre con ambas manos y los brazos casi extendidos.", "Set the pulley high, stand side-on and hold the handle with both hands and arms nearly straight."),
                L10n("Tira en diagonal hacia la cadera contraria rotando el tronco y pivotando el pie trasero.", "Pull diagonally toward the opposite hip, rotating your trunk and pivoting your back foot."),
                L10n("Vuelve lentamente a la posición inicial controlando la rotación.", "Return slowly to the start, controlling the rotation."),
            ],
            mistakes: [
                L10n("Tirar solo con los brazos sin rotar el tronco.", "Pulling only with the arms without rotating the trunk."),
                L10n("Girar la zona lumbar con brusquedad y demasiada carga.", "Twisting the lower back abruptly with too much weight."),
            ],
            alternatives: ["band_pallof_press", "side_plank", "cable_crunch"]
        ),
        ExerciseDefinition(
            id: "kettlebell_suitcase_carry",
            name: L10n("Paseo de maleta con kettlebell", "Kettlebell Suitcase Carry"),
            primary: .abs,
            secondary: [.forearms, .traps],
            equipment: .kettlebell,
            pattern: .carry,
            difficulty: .beginner,
            isCompound: true,
            loadKind: .singleImplement,
            summary: L10n("Transporte unilateral con kettlebell que obliga a los oblicuos a resistir la inclinación lateral.", "A unilateral kettlebell carry that forces the obliques to resist side bending."),
            technique: [
                L10n("Levanta una kettlebell con una mano manteniendo los hombros nivelados.", "Pick up a kettlebell in one hand, keeping your shoulders level."),
                L10n("Camina erguido con pasos cortos sin inclinarte hacia ningún lado.", "Walk tall with short steps without leaning to either side."),
                L10n("Completa la distancia prevista y repite con la otra mano.", "Cover the planned distance and repeat with the other hand."),
            ],
            mistakes: [
                L10n("Inclinar el torso hacia el lado contrario a la carga.", "Leaning the torso away from the load."),
                L10n("Dejar que la kettlebell se apoye y golpee contra la pierna.", "Letting the kettlebell rest and bump against the leg."),
            ],
            alternatives: ["farmers_walk", "side_plank", "band_pallof_press"]
        ),
    ]
}
