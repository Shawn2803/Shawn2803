# Instalar OVERLOAD en tu iPhone

## Requisitos

- Mac con **Xcode 16 o posterior** (el proyecto usa carpetas sincronizadas, formato de Xcode 16).
- iPhone con **iOS 17 o posterior** y cable USB (o misma red Wi-Fi tras el primer emparejamiento).
- Un Apple ID. Con el gratuito basta para probar; ver límites al final.

## Pasos

1. Descarga el repositorio y abre `OVERLOAD/Overload.xcodeproj` con doble clic.
2. Espera a que Xcode resuelva el paquete local `OverloadKit` (unos segundos).
3. En el navegador de proyecto selecciona **Overload** (icono azul) → pestaña **Signing & Capabilities**.
4. Para cada uno de los tres targets (**Overload**, **OverloadWidgets**, **OverloadWatch**):
   - Marca *Automatically manage signing*.
   - En **Team** elige tu Apple ID (añádelo en *Xcode → Settings → Accounts* si no aparece).
   - Cambia el **Bundle Identifier** a uno propio y único, manteniendo los sufijos:
     - `com.tunombre.overload`
     - `com.tunombre.overload.widgets`
     - `com.tunombre.overload.watchkitapp`
5. En el target **OverloadWatch** → *Build Settings* → busca `WKCompanionAppBundleIdentifier` y pon el identificador nuevo de la app (`com.tunombre.overload`).
6. **App Group** (para que los widgets lean tus datos): en *Signing & Capabilities* de **Overload** y **OverloadWidgets**, en *App Groups* sustituye `group.app.overload.shared` por uno tuyo (p. ej. `group.com.tunombre.overload`) y pon ese mismo valor en `Packages/OverloadKit/Sources/OverloadKit/Shared/WidgetSnapshot.swift` → `SharedStore.appGroupID`.
7. Conecta el iPhone, desbloquéalo y pulsa *Confiar*. En el iPhone: *Ajustes → Privacidad y seguridad → Modo de desarrollador* → activar (reinicia).
8. Arriba en Xcode elige el esquema **Overload** y tu iPhone como destino. Pulsa **▶︎** (⌘R).
9. La primera vez, en el iPhone: *Ajustes → General → VPN y gestión de dispositivos* → confía en tu certificado de desarrollador.

Para probar sin iPhone, elige un simulador (p. ej. *iPhone 16*) y pulsa ▶︎. En el simulador no hay cámara, y Apple Salud y las Live Activities funcionan de forma limitada.

## Probar con datos

En el primer arranque, el onboarding ofrece **Explorar con datos de demostración**: carga unas diez semanas de entrenamientos ficticios marcados como demo. Se eliminan desde *Perfil → Datos*.

## Apple Watch

Con el reloj emparejado al iPhone, Xcode instala la app del reloj junto con la del iPhone. Si no aparece, ábrela desde la app *Watch* del iPhone → *Apps disponibles*.

## Ejecutar las pruebas

- Núcleo (sin simulador): `cd OVERLOAD/Packages/OverloadKit && swift test`
- App: en Xcode, ⌘U con un simulador seleccionado.

## Límites del Apple ID gratuito

| | Apple ID gratuito | Apple Developer Program (99 USD/año) |
|---|---|---|
| Instalar en tu iPhone | Sí, caduca a los 7 días (reinstalar desde Xcode) | Sí, 1 año |
| Apps instaladas a la vez | 3 | Sin ese límite |
| HealthKit, App Groups, Live Activities | Sí | Sí |
| TestFlight y App Store | No | Sí |
| CloudKit, notificaciones push | No | Sí |

## Problemas frecuentes

- **"Failed to register bundle identifier"**: el identificador ya existe; usa otro.
- **Los widgets muestran "Abre OVERLOAD para empezar"**: el App Group no coincide entre app, widget y `SharedStore.appGroupID`, o aún no has abierto la app.
- **"Untrusted Developer"**: paso 9.
- **Errores de firma en OverloadWatch**: si no tienes Apple Watch puedes quitar la app del reloj del target Overload (*Build Phases → Embed Watch Content* → eliminar la entrada, y borrar OverloadWatch de *Dependencies*).
