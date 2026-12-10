# Publicar OVERLOAD en el App Store

## 1. Antes de empezar

- [ ] Alta en el **Apple Developer Program** (99 USD/año). Como particular aparece tu nombre como vendedor; como empresa necesitas número D-U-N-S.
- [ ] Comprobar que el nombre **OVERLOAD** está libre en App Store Connect y valorar el registro de marca.
- [ ] Identificadores definitivos (Bundle ID de app, widgets y reloj; App Group) — ver `INSTALACION.md`.
- [ ] Usar la app tú mismo al menos dos semanas en un iPhone real.

## 2. Lo que falta por hacer en el producto

| Pendiente | Por qué |
|---|---|
| **Política de privacidad** en una URL pública | Obligatoria. La app guarda todo en el dispositivo y no usa analítica ni publicidad: la política es corta. Si activas HealthKit debes declarar que esos datos no se usan para publicidad ni se venden |
| **Pruebas en dispositivo real** | Live Activities, Apple Salud, cámara, widgets y Apple Watch solo se han compilado; no se han ejecutado en hardware |
| **Traducción al inglés revisada** | Ver estado en el README |
| **Compras dentro de la app** (si quieres Pro) | No implementadas. Requiere StoreKit 2 y productos en App Store Connect |
| **Comunidad real** | El feed es local. Para amigos y grupos hace falta servidor (`BACKEND.md`). Mientras tanto, no describirla como red social en la ficha |
| **Privacy manifest** (`PrivacyInfo.xcprivacy`) | La app usa `UserDefaults`, API con motivo declarable (`CA92.1`). Añadir el manifiesto antes de enviar |

## 3. App Store Connect

1. *Apps → +* → nueva app iOS, idioma principal **Español**, Bundle ID el definitivo, SKU `overload-ios`.
2. **Categoría:** Salud y forma física. Secundaria: Estilo de vida o Deportes.
3. **Clasificación por edad:** cuestionario → normalmente 4+.
4. **Privacidad de la app** (*App Privacy*): con el código actual, **"No se recopilan datos"** — nada sale del dispositivo. Si añades servidor social, declarar nombre de usuario, contenido de usuario e identificadores.
5. **Textos** (nombre, subtítulo, palabras clave, descripción): propuestas en `marketing/PLAN_DE_LANZAMIENTO.md`.
6. **Capturas:** 6,9" (1290×2796) obligatorias; se generan desde el simulador *iPhone 16 Pro Max* con ⌘S. Si incluyes la app del reloj, también capturas de Apple Watch.
7. **Información de revisión:** la app no requiere cuenta; indícalo y explica que *Perfil → Datos → Cargar datos de demostración* llena la app para revisarla.

## 4. Subir la compilación

1. En Xcode: destino **Any iOS Device (arm64)**.
2. Sube `MARKETING_VERSION` (1.0) y `CURRENT_PROJECT_VERSION` (1, 2, 3… en cada subida).
3. *Product → Archive* → *Distribute App → App Store Connect → Upload*.
4. Espera el correo de procesamiento (10–30 min) y selecciona la compilación en la ficha.

## 5. TestFlight

- **Internos** (hasta 100, sin revisión): tú y colaboradores.
- **Externos** (hasta 10.000, con una revisión ligera la primera vez): enlace público para tus primeros testers.

## 6. Motivos de rechazo a vigilar

- **HealthKit (5.1.3):** la ficha debe mencionar la integración con Apple Salud, y los textos de permiso deben explicar el uso concreto (ya están en `Config/Overload-Info.plist`).
- **Afirmaciones de salud (1.4.1):** no prometer resultados; recuperación y 1RM están etiquetados como estimaciones.
- **Funciones "próximamente" (2.1/2.3.1):** la revisión rechaza apps con secciones vacías o incompletas. La pestaña Comunidad funciona en local, pero conviene ocultar las filas de amigos/grupos desactivadas antes de enviar, o tener el servidor listo.
- **Contenido generado por usuarios (1.2):** cuando la comunidad sea real hacen falta denuncia, bloqueo y moderación.
- **Datos de demostración:** deben estar claramente identificados como tales (lo están).

## 7. Después del lanzamiento

- Responder a todas las reseñas la primera semana.
- Pedir valoración con `SKStoreReviewController` tras un récord personal (momento de máxima satisfacción). No implementado todavía.
- Revisar *App Analytics* semanalmente: conversión de la ficha, retención día 1/7/30.
