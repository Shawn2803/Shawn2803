# OVERLOAD — Notas de plataforma

Qué necesita cada función que depende del sistema (widgets, Live Activities, Apple Salud, notificaciones y
Apple Watch), qué funciona con un Apple ID gratuito y qué **no se ha verificado en un dispositivo físico**.

> Estado: todo este código se escribió sin compilar ni ejecutar (ni en simulador ni en dispositivo).
> Trátalo como "implementado, pendiente de verificación" hasta pasar la lista del final.

## 1. Targets y dónde vive cada cosa

| Target | Carpeta | Qué contiene |
| --- | --- | --- |
| `Overload` (iOS 17) | `Overload/Services`, `Overload/HealthKit` | `ServiceHub`, `NotificationService`, `LiveActivityService`, `WidgetSnapshotBuilder`, `PhoneConnectivityService`, `HealthKitService` |
| `OverloadWidgets` (extensión WidgetKit, iOS 17) | `OverloadWidgets/` | 7 widgets + la interfaz de la Live Activity |
| `OverloadWatch` (app watchOS 10) | `OverloadWatch/` | App del reloj (mando a distancia del entrenamiento del iPhone) |

Los tres enlazan `OverloadKit`. La extensión y el reloj **no** ven el código de la app: solo comparten los
tipos del paquete (`WidgetSnapshot`, `SharedStore`, `WorkoutActivityAttributes`, `WatchWorkoutState`,
`WatchCommand`, `WatchCodec`).

## 2. Info.plist y entitlements por target

### App iOS `Overload`

Info.plist:

| Clave | Valor |
| --- | --- |
| `NSHealthShareUsageDescription` | `OVERLOAD lee tu peso corporal, tu sueño, tu frecuencia cardiaca y la energía activa para mostrar tu progreso y tu recuperación.` |
| `NSHealthUpdateUsageDescription` | `OVERLOAD guarda tus entrenamientos de fuerza y tu peso corporal en Salud.` |
| `NSSupportsLiveActivities` | `YES` |

(Las claves de cámara y fototeca son de otra parte del proyecto.)

Entitlements:

| Entitlement | Valor |
| --- | --- |
| `com.apple.security.application-groups` | `[group.app.overload.shared]` (debe coincidir con `SharedStore.appGroupID`) |
| `com.apple.developer.healthkit` | `true` |

No hacen falta: notificaciones push (`aps-environment`), "Time Sensitive Notifications", iCloud ni modos en
segundo plano. Las notificaciones son locales y la Live Activity se actualiza solo desde la app (sin push).

### Extensión `OverloadWidgets`

Info.plist: `NSExtension` → `NSExtensionPointIdentifier` = `com.apple.widgetkit-extension`.

Entitlements: `com.apple.security.application-groups` = `[group.app.overload.shared]`.

No necesita HealthKit ni claves de Live Activity (`NSSupportsLiveActivities` va en la app, no en la extensión).

### App del reloj `OverloadWatch`

Info.plist:

| Clave | Valor |
| --- | --- |
| `WKApplication` | `YES` |
| `WKCompanionAppBundleIdentifier` | identificador de la app iOS |
| `NSHealthShareUsageDescription` | `OVERLOAD lee tu frecuencia cardiaca durante el entrenamiento.` |
| `NSHealthUpdateUsageDescription` | `OVERLOAD usa una sesión de entrenamiento para medir tu pulso. El entrenamiento lo guarda el iPhone.` |
| `WKBackgroundModes` | `[workout-processing]` |

Entitlements: `com.apple.developer.healthkit` = `true`.

El identificador del reloj debe empezar por el de la app iOS (p. ej. `….watchkitapp`). No usa App Group: se
comunica con el iPhone solo por WatchConnectivity.

Si se prefiere **no** pedir Salud en el reloj, basta con no llamar a `WatchHeartRateMonitor.start()` (o
eliminar el archivo y sus dos usos en `WatchRootView`/`WatchWorkoutView`): el resto del reloj no depende de él
y entonces sobran las dos claves de Salud, `WKBackgroundModes` y el entitlement.

## 3. Cómo funciona cada función

### Widgets (App Group)

- La app escribe un `WidgetSnapshot` en `UserDefaults(suiteName: SharedStore.appGroupID)` y llama a
  `WidgetCenter.shared.reloadAllTimelines()`: al arrancar, al volver a primer plano, al terminar un
  entrenamiento y cuando otras pantallas llaman a `ServiceHub.shared.refreshWidgets(context:)`.
- Los widgets nunca abren la base de datos. Si aún no hay resumen muestran "Abre OVERLOAD para empezar".
  Los datos de ejemplo (`WidgetSnapshot.placeholder`) solo aparecen en la galería de widgets.
- El resumen se calcula cuando la app se abre. Si la app lleva días sin abrirse, los widgets lo tienen en
  cuenta: "Hoy" se deduce del próximo entrenamiento guardado (o pide abrir la app) y los totales semanales
  pasan a 0 al cambiar de semana. La racha y la cuadrícula se quedan como estaban en la última apertura.
- **Sin el App Group bien configurado** en app y extensión, la app escribe en un sitio que la extensión no
  puede leer y los widgets se quedan en el estado vacío, sin ningún error visible.
- Widgets: Hoy (pequeño, mediano, rectangular de pantalla de bloqueo), Próximo entrenamiento (pequeño),
  Semana (pequeño, mediano, circular de pantalla de bloqueo), Récords (mediano), Constancia (mediano, grande),
  Peso corporal (pequeño), Desafío (pequeño). No son interactivos (sin App Intents).

### Live Activity y Dynamic Island

- Requiere `NSSupportsLiveActivities` y que el usuario no las haya desactivado
  (`ActivityAuthorizationInfo().areActivitiesEnabled`); si lo están, no se hace nada.
- Empieza al iniciar el entrenamiento, se actualiza con cada cambio y termina al finalizar o descartar. Al
  reabrir la app con un entrenamiento a medias se reutiliza la actividad existente; las huérfanas se cierran.
- La app solo puede actualizarla mientras se está ejecutando. Las cuentas atrás (`Text(timerInterval:)`) y
  el tiempo total siguen corriendo solos. Para el fin del descanso con la app suspendida se usa `staleDate`:
  al llegar esa hora el sistema redibuja la actividad y vuelve a mostrar el tiempo total. El resto (ejercicio
  y serie actuales) no cambia hasta que la app vuelve a ejecutarse.
- La Dynamic Island solo existe en iPhone 14 Pro y posteriores; en el resto se ve en la pantalla de bloqueo.
- iOS termina las Live Activities a las 8 horas.

### Notificación de fin de descanso

- Notificación local única (identificador fijo) programada para la hora de fin del descanso; se reemplaza si
  el descanso cambia y se cancela si se salta. Respeta el ajuste "Notificaciones de descanso".
- Si aún no se ha pedido permiso, se pide la primera vez que empieza un descanso. Si el usuario lo deniega,
  no se programa nada.
- Con la app en primer plano también se muestra (aviso y sonido).

### Apple Salud (iPhone)

- Lectura: frecuencia cardiaca, energía activa, peso corporal, sueño y entrenamientos. Escritura:
  entrenamientos y peso corporal. Nada más.
- Al terminar un entrenamiento, si "Apple Salud" está activado, se guarda un entrenamiento de
  "Fuerza tradicional" con las horas de inicio y fin. El UUID devuelto se guarda en
  `WorkoutSession.healthKitUUID`.
- **Sin duplicados**: si la sesión ya tiene `healthKitUUID` no se vuelve a guardar; tampoco se guardan las
  sesiones de demostración. Si el guardado falla (sin permiso, Salud no disponible) no se reintenta solo.
- Por privacidad, iOS no dice si el usuario concedió la lectura: `requestAuthorization()` devuelve `true` si
  la petición se completó. Las lecturas devuelven `nil` cuando no hay datos o no hay permiso.
- Salud no existe en el simulador de iPad antiguo ni en Mac; ahí todo devuelve `nil`/`false`.

### Apple Watch

- El reloj es un mando: muestra el entrenamiento que está en curso en el iPhone y envía órdenes (completar
  serie con peso y repeticiones, saltar descanso, terminar). No puede iniciar un entrenamiento ni guarda nada.
- iPhone → reloj: `updateApplicationContext` (último estado, llega aunque el reloj no esté al alcance) y además
  `sendMessage` cuando está al alcance. Reloj → iPhone: `sendMessage`, y si no hay alcance o falla,
  `transferUserInfo` (en cola; el iPhone lo aplica cuando lo recibe).
- Las órdenes solo se aplican si la app del iPhone está en ejecución (primer o segundo plano). `sendMessage`
  desde el reloj puede despertar la app del iPhone en segundo plano; `transferUserInfo` se entrega cuando el
  sistema lo decide.
- Pulso: mientras hay entrenamiento, el reloj abre una `HKWorkoutSession` solo para leer el pulso en vivo y
  mantener la app visible. Al terminar se llama a `discardWorkout()`: el reloj **no** guarda ningún
  entrenamiento, así que no duplica el del iPhone. Si algún día el reloj guarda el suyo, el iPhone debe dejar
  de guardar (ver comentario en `HealthKitService`).
- El reloj usa siempre el color de acento por defecto: el estado que recibe no incluye el acento elegido.
- "Anterior" (rendimiento de la sesión previa) no se envía al reloj todavía.

## 4. Apple ID gratuito frente a cuenta de desarrollador de pago

Según la documentación de Apple (no lo hemos comprobado nosotros con este proyecto):

| Función | Apple ID gratuito (Personal Team) | Cuenta de pago |
| --- | --- | --- |
| Instalar en tu propio iPhone desde Xcode | Sí, caduca a los 7 días | Sí, 1 año |
| App Groups (widgets) | Sí | Sí |
| HealthKit | Sí | Sí |
| Live Activities locales (sin push) | Sí | Sí |
| Notificaciones locales | Sí | Sí |
| App del reloj en tu propio Apple Watch | Sí, con el mismo límite de 7 días | Sí |
| TestFlight / App Store | No | Sí |
| Push (actualizar Live Activities desde un servidor) | No | Sí (no implementado) |

Avisos para el equipo personal:

- El proyecto usa tres identificadores (app, widgets y reloj) y el equipo gratuito limita cuántos se pueden
  crear por semana y cuántas apps se pueden tener instaladas a la vez.
- El App Group `group.app.overload.shared` puede no estar disponible para tu equipo. Si Xcode no deja
  registrarlo, hay que cambiarlo en tres sitios: `SharedStore.appGroupID` (OverloadKit) y los entitlements de
  la app y de la extensión.

## 5. No verificado en dispositivo físico

Nada de lo siguiente se ha ejecutado todavía. Lista de comprobación:

1. Compilación de los tres targets (este código no se ha compilado nunca).
2. Widgets: que la extensión lea el resumen del App Group; aspecto en cada tamaño y en la pantalla de bloqueo;
   recarga a medianoche; textos largos.
3. Live Activity: inicio, actualización y cierre; diseño en pantalla de bloqueo y en la Dynamic Island
   (compacta, mínima, expandida); que `staleDate` redibuje al acabar el descanso con la app suspendida.
4. Notificación de descanso: que llegue con la app en segundo plano y el teléfono bloqueado; que se cancele al
   saltar el descanso; el diálogo de permiso la primera vez.
5. Apple Salud: hoja de permisos; que el entrenamiento aparezca una sola vez en Salud/Fitness; lectura de peso
   y sueño con datos reales; pulso medio y energía con un Apple Watch.
6. Apple Watch: emparejamiento e instalación; llegada del estado con el iPhone bloqueado; órdenes en cola
   cuando no hay alcance; corona digital en el editor (el foco entre peso y repeticiones, y que los botones
   − / + sigan respondiendo dentro de la fila enfocable); pulso en vivo y que **no** quede ningún entrenamiento
   guardado por el reloj; consumo de batería de la sesión de entrenamiento.
7. Qué ocurre si se termina el entrenamiento desde el reloj con el iPhone bloqueado (la app del iPhone debe
   estar viva para aplicarlo).

Nota sobre el simulador: HealthKit, los widgets y las Live Activities funcionan en el simulador de iPhone,
pero el pulso en vivo del reloj y el comportamiento real de WatchConnectivity solo se pueden validar con
dispositivos físicos emparejados.
