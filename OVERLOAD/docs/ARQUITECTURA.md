# Arquitectura de OVERLOAD

## Visión general

```
OVERLOAD/
├── Overload.xcodeproj          Proyecto (generado por Tools/genproject.py; carpetas sincronizadas)
├── Packages/OverloadKit/       Núcleo en Swift puro: sin UI ni persistencia, con pruebas propias
│   └── Sources/OverloadKit/
│       ├── Domain/             Músculos, equipamiento, tipos de serie, unidades
│       ├── ExerciseLibrary/    Catálogo de 123 ejercicios (es/en)
│       ├── ProgressionEngine/  Sobrecarga progresiva
│       ├── Analytics/          Volumen, series efectivas, 1RM, récords, recuperación, calendario
│       ├── WorkoutEngine/      Temporizador de descanso, plantillas de rutina
│       └── Shared/             Tipos compartidos con widgets y reloj; geometría del mapa muscular
├── Overload/                   App iOS (SwiftUI + SwiftData)
│   ├── App/                    Punto de entrada y navegación de cinco pestañas
│   ├── Models/                 Modelos @Model de SwiftData
│   ├── Repositories/           Consultas a la base de datos
│   ├── Services/               WorkoutManager, StatsService, ajustes, servicios de plataforma
│   ├── DesignSystem/           Tokens, componentes, cuadrícula, mapa muscular
│   ├── HealthKit/              Integración con Apple Salud
│   ├── Social/                 Capa de comunidad (local + protocolo de backend)
│   ├── Views/                  Pantallas por sección
│   └── Resources/              Assets e idiomas
├── OverloadWidgets/            Extensión: widgets + Live Activity / Dynamic Island
├── OverloadWatch/              App de Apple Watch
├── OverloadTests/              Pruebas de la app (persistencia y flujo de registro)
├── Config/                     Info.plist parciales y entitlements
├── Tools/                      Generador del proyecto, mapa muscular, anotaciones de CI
├── docs/                       Documentación
└── marketing/                  Plan de lanzamiento, investigación, guiones
```

## Principios

1. **La lógica de entrenamiento no depende de la interfaz.** Todo lo que decide algo (cuánto volumen, si es récord, si toca subir peso) vive en `OverloadKit` y opera sobre valores simples (`SetRecord`, `ExerciseSessionRecord`, `SessionRecord`). Se prueba con `swift test` en segundos, sin simulador.
2. **Local primero.** SwiftData en el dispositivo; la app funciona sin conexión y sin cuenta.
3. **Guardado continuo.** `WorkoutManager` guarda tras cada cambio. Una sesión con `endedAt == nil` es una sesión en curso y se recupera al abrir la app.
4. **Los kilogramos son la unidad de almacenamiento.** La conversión a libras ocurre solo al mostrar o leer datos del usuario (`AppSettings.weightText`, `WeightUnit.toKilograms`).
5. **Los servicios de plataforma observan, no dirigen.** Live Activity, notificaciones, Apple Salud, widgets y reloj implementan `WorkoutObserver` a través de `ServiceHub`; el motor de entrenamiento no los conoce.

## Flujo de datos

```
Vista ──acción──▶ WorkoutManager ──muta──▶ modelos SwiftData ──save()──▶ disco
                        │
                        └─ notifica ─▶ ServiceHub ─▶ Live Activity · notificación de descanso
                                                    Apple Salud · widgets · Apple Watch

Vista ◀── TrainingSnapshot ◀── StatsService ◀── WorkoutRepository ◀── SwiftData
                                    │
                                    └── motores de OverloadKit (volumen, récords, recuperación…)
```

## Modelo de datos (SwiftData)

| Modelo | Contenido |
|---|---|
| `Program` → `RoutineDay` → `RoutineExercise` | Programas multisemana con semanas de descarga, días y ejercicios planificados |
| `WorkoutSession` → `WorkoutExercise` → `WorkoutSet` | Sesiones registradas; cada serie guarda peso, repeticiones, RIR, RPE, tipo, tempo, duración y nota |
| `PersonalRecordEntry` | Récords detectados al terminar cada sesión |
| `ExerciseSettings` | Incremento mínimo, rango de repeticiones, RIR objetivo y descanso por ejercicio |
| `CustomExercise` | Ejercicios creados por el usuario |
| `BodyMeasurement`, `ProgressPhoto` | Composición corporal y fotos (archivos en el contenedor privado con protección de datos) |
| `Challenge` | Desafíos de constancia, número de entrenos, fuerza o volumen |
| `SocialPost` | Publicaciones del feed local |

Las consultas se filtran en memoria en `WorkoutRepository`: el historial de un usuario son miles de filas como mucho, y así no se depende de predicados complejos.

## Reglas de cálculo

- **Volumen externo** = Σ carga × repeticiones de las series completadas, sin calentamiento ni aproximación. La carga depende del tipo de ejercicio: total (barra, Smith), ×2 (un par de mancuernas), implemento único, peso corporal (fracción del peso corporal + lastre) o máquina/polea.
- El tonelaje **no** se usa para comparar músculos ni ejercicios distintos; para eso se usan **series efectivas**.
- **Serie efectiva** = serie de trabajo completada con RIR ≤ 4 (o sin RIR anotado). Si solo hay RPE, RIR ≈ 10 − RPE.
- **Series por músculo:** directas (músculo principal) e indirectas (secundarios); las indirectas cuentan 0,5.
- **1RM estimado:** Epley y Brzycki, solo con series de 1–12 repeticiones. Siempre etiquetado como estimación.
- **Recuperación:** heurística a partir de series recientes y horas transcurridas. No es una medición fisiológica y la interfaz lo dice.
- **Constancia:** los descansos programados no rompen la racha ni cuentan como fallo; el día de hoy no se marca como omitido hasta que termina.

## Sobrecarga progresiva (`ProgressionEngine.suggest`)

Evalúa en orden y devuelve la primera regla que aplica, siempre con sus motivos:

1. Sin historial → establecer punto de partida.
2. **Dolor** registrado → reducir ~10 % o cambiar de ejercicio. **Técnica deficiente** → mantener.
3. Caída ≥ 15 % de repeticiones con el mismo peso → mantener; dos caídas seguidas → reducir ~10 %.
4. **Fatiga alta** (≥ 4/5) → mantener.
5. Mayoría de series por debajo del rango → bajar un incremento.
6. Todas las series en el tope del rango: con RIR en objetivo → **subir un incremento**; con RIR por debajo → mismo peso buscando más margen.
7. Tres sesiones sin avance → **añadir una serie** (si la frecuencia semanal no es ya alta).
8. Dentro del rango → **sumar una repetición** por serie.

Nunca se aplica sola: el usuario pulsa *Aplicar*.

## Mapa muscular

Geometría original en `Tools/musclemap/geometry.json` (puntos de control en un lienzo 200×440, splines Catmull-Rom cerradas). `gen-swift.js` genera `MuscleMapGeometry.swift`; `MuscleMapView` la dibuja con `Path`. La misma fuente genera la vista previa de `docs/assets/`.

## Proyecto de Xcode

`Overload.xcodeproj` se genera con `python3 Tools/genproject.py`. Usa carpetas sincronizadas (Xcode 16): añadir un archivo en `Overload/` lo incluye en el target sin tocar el proyecto. Solo hay que regenerar si cambian targets o ajustes de compilación.

## Integración continua

`.github/workflows/ios.yml` ejecuta en un runner macOS: `swift test` del núcleo y `xcodebuild` (compilación + pruebas) de la app en un simulador de iPhone.
