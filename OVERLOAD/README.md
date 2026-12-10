# OVERLOAD

**Tu progreso, explicado.** App nativa de iPhone para entrenamiento de fuerza e hipertrofia: registro en un toque, sobrecarga progresiva con motivos, mapa muscular, constancia y tarjetas para compartir.

![Icono](docs/brand/app-icon-1024.png)

## Abrir y ejecutar

1. Abre `Overload.xcodeproj` en **Xcode 16+**.
2. Elige el esquema **Overload** y un simulador de iPhone (o tu iPhone).
3. Pulsa ▶︎.

Guía completa para instalar en tu iPhone: [`docs/INSTALACION.md`](docs/INSTALACION.md).

## Tecnologías

Swift 5 · SwiftUI · SwiftData · Swift Charts · HealthKit · WidgetKit · ActivityKit · WatchConnectivity · UserNotifications. iOS 17+, watchOS 10+. Sin dependencias externas ni servicios de pago.

## Estructura

| Carpeta | Contenido |
|---|---|
| `Packages/OverloadKit` | Núcleo en Swift puro: catálogo de ejercicios, motor de progresión, analítica, con sus pruebas |
| `Overload` | App iOS |
| `OverloadWidgets` | Widgets y Live Activity (Dynamic Island, pantalla de bloqueo) |
| `OverloadWatch` | App de Apple Watch |
| `OverloadTests` | Pruebas de persistencia y flujo de registro |
| `docs` | Arquitectura, instalación, App Store, backend, identidad |
| `marketing` | Plan de lanzamiento, investigación de mercado, guiones de vídeo |

Detalle en [`docs/ARQUITECTURA.md`](docs/ARQUITECTURA.md).

## Documentación

- [Instalación en iPhone](docs/INSTALACION.md)
- [Arquitectura](docs/ARQUITECTURA.md)
- [Publicación en App Store](docs/APP_STORE.md)
- [Comunidad y backend](docs/BACKEND.md)
- [Notas de plataforma](docs/PLATFORM_NOTES.md) — Salud, widgets, Live Activities, Watch
- [Estado del proyecto](docs/ESTADO.md) — qué está verificado y qué no
- [Plan de lanzamiento](marketing/PLAN_DE_LANZAMIENTO.md) · [Investigación](marketing/INVESTIGACION_MERCADO.md) · [Vídeos](marketing/VIDEOS.md)

## Identidad

- Nombre provisional: **OVERLOAD** (sobrecarga progresiva).
- Símbolo: tres barras ascendentes. Fuentes en `docs/brand/`.
- Color de acento por defecto: Volt `#C6FF3D` sobre negro `#0A0A0B`. Cinco acentos alternativos.
- Tipografía: SF Pro (expandida y pesada en titulares, redondeada con dígitos monoespaciados en cifras).

## Pruebas

```bash
cd Packages/OverloadKit && swift test      # núcleo
```

En Xcode, ⌘U ejecuta las pruebas de la app. La integración continua (`.github/workflows/ios.yml`) hace ambas cosas en macOS en cada push.

## Licencias

Código, catálogo de ejercicios, ilustración del mapa muscular, logotipo e icono son originales de este proyecto. No se incluyen recursos de terceros.
