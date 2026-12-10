# Comunidad: qué existe y qué falta

## Estado actual

La pestaña **Comunidad** funciona **solo en el dispositivo**: al terminar un entrenamiento puedes publicarlo y aparece en tu feed local (`SocialPost` en SwiftData), con reacciones y comentarios propios. No hay cuentas, amigos, grupos ni desafíos grupales, porque eso exige un servidor y credenciales que no se han creado.

El resto de la app no depende de la comunidad.

## Recomendación: Supabase

| | Supabase | Firebase |
|---|---|---|
| Modelo de datos | PostgreSQL relacional: natural para seguidores, grupos y rankings | Documentos: los rankings y consultas cruzadas cuestan más |
| Plan gratuito | 500 MB de base de datos, 50.000 usuarios activos/mes | Generoso, pero el coste por lectura crece con el feed |
| Autenticación | Sign in with Apple, correo | Igual |
| SDK Swift | Oficial (`supabase-swift`) | Oficial |
| Salida | Postgres estándar, exportable | Más acoplado |

Para un feed con relaciones y clasificaciones, **Supabase** encaja mejor y evita costes iniciales.

## Qué habría que construir

1. **Proyecto Supabase** (gratuito) → URL y clave anónima en un `.xcconfig` fuera de git.
2. **Sign in with Apple** — requiere Apple Developer Program.
3. **Tablas:** `profiles`, `follows`, `posts`, `reactions`, `comments`, `groups`, `group_members`, `challenges`, `challenge_entries`, `reports`, `blocks`.
4. **Row Level Security** en todas: cada usuario solo escribe lo suyo; los posts privados solo los ven seguidores aceptados.
5. **Implementar `SocialBackend`** (protocolo ya definido en `Overload/Social/`) contra Supabase y sustituir la implementación local.
6. **Moderación** (obligatoria para App Store): denunciar, bloquear, eliminar cuenta.
7. **Clasificaciones seguras:** por constancia, adherencia y progreso relativo (% de mejora), nunca por carga absoluta, para no incentivar pesos imprudentes.

Las fotografías de progreso y las mediciones corporales no deben subirse nunca sin una acción explícita del usuario.

## Sincronización entre dispositivos (CloudKit)

No está activada. Requiere Apple Developer Program y un ajuste del esquema: SwiftData con CloudKit exige que todas las relaciones sean opcionales y que no haya restricciones únicas. Hoy las relaciones (`Program.days`, `WorkoutSession.exercises`, …) son arrays no opcionales; habría que migrarlas antes de activar el contenedor de iCloud.
