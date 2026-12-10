# Estado real del proyecto

Este documento separa lo que está **comprobado** de lo que solo está **escrito y compilado**. Nada de lo que aparece como «no verificado» debe darse por funcional hasta probarlo en un dispositivo.

## Cómo se ha verificado

El proyecto se desarrolló en un entorno Linux sin Xcode. La compilación y las pruebas se ejecutan en GitHub Actions (`.github/workflows/ios.yml`) sobre un runner `macos-15` con Xcode 16.4 y el simulador de iPhone 16.

## Comprobado en macOS (CI)

| Qué | Resultado |
|---|---|
| `swift test` del paquete `OverloadKit` | 55 pruebas, 0 fallos |
| `xcodebuild build-for-testing` del esquema `Overload` (app iOS + extensión de widgets + app watchOS + pruebas) | Compila |
| `xcodebuild test-without-building` (`OverloadTests`, SwiftData en memoria, simulador iPhone 16) | 9 pruebas, 0 fallos |

Las pruebas cubren: volumen y tipos de carga, series efectivas, 1RM estimado (Epley/Brzycki), motor de progresión, detección de récords, calendario de constancia y rachas, plantillas de rutina, y el flujo completo de entrenamiento con persistencia (iniciar, completar series, finalizar, récords, historial).

## No verificado (compila, pero nadie lo ha ejecutado a mano)

- **Toda la interfaz**: ninguna pantalla se ha revisado visualmente ni en simulador ni en iPhone. Puede haber problemas de maquetación, navegación o textos cortados.
- **Live Activities / Dynamic Island**, **widgets**, **notificaciones** del temporizador de descanso.
- **HealthKit** (lectura de peso, escritura de entrenamientos, prevención de duplicados).
- **Apple Watch**: la app compila; la comunicación con el iPhone (WatchConnectivity) y la frecuencia cardiaca no se han probado.
- **Cámara, fotos de progreso y superposición**.
- **Tarjetas para compartir** (renderizado a PNG 1080×1920 / 1080×1080 / transparente).
- **Traducción al inglés**: 652 cadenas en tres catálogos; no revisadas en pantalla.
- **Datos de demostración**: se generan por código; no se ha visto el resultado en la app.

## Limitaciones conocidas

- **Comunidad**: funciona solo en local (publicaciones propias en el dispositivo). No hay servidor, cuentas, seguidores ni rankings reales. Ver `BACKEND.md`.
- **Sin sincronización iCloud/CloudKit** todavía (el modelo necesita relaciones opcionales para ser compatible).
- **Sin compras dentro de la app** (StoreKit) ni plan Pro.
- **Sin App Intents** ni widgets interactivos.
- El **Watch no puede iniciar** un entrenamiento por sí solo; refleja y controla el del iPhone.
- Los **ejercicios personalizados** se crean, pero no se pueden editar ni borrar.
- Compartir va por la **hoja de compartir del sistema**; no hay integración directa con Instagram Stories.
- Las etiquetas de las tarjetas para compartir están fijas en inglés.
- La **recuperación muscular** es una estimación heurística, no una medición (así se indica en la app).
- Las ilustraciones del mapa muscular son originales y esquemáticas; la biblioteca no incluye imágenes ni vídeos por ejercicio.

## Qué requiere cuenta, credenciales o infraestructura

| Función | Requisito |
|---|---|
| Instalar en tu iPhone desde Xcode | Apple ID gratuito (la app caduca a los 7 días) |
| HealthKit, App Groups (widgets), Live Activities en dispositivo | Firma con tu equipo; con cuenta gratuita algunas capacidades pueden no estar disponibles |
| TestFlight y App Store | Apple Developer Program (99 USD/año) |
| iCloud/CloudKit, Sign in with Apple, notificaciones push | Apple Developer Program |
| Comunidad real (feed, seguidores, rankings) | Backend (Supabase o Firebase) y sus credenciales |
| Identificadores | Cambia `app.overload.ios` y `group.app.overload.shared` por los tuyos |

## Primer paso recomendado

Abre `OVERLOAD/Overload.xcodeproj` en Xcode 16 o posterior, elige un simulador de iPhone y pulsa ▶. Anota lo que se vea mal: ese repaso visual es justo lo que falta.
