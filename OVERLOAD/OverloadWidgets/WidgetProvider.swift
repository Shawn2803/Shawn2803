import WidgetKit
import SwiftUI
import OverloadKit

struct OverloadEntry: TimelineEntry {
    let date: Date
    /// `nil` cuando la app todavía no ha compartido datos.
    let snapshot: WidgetSnapshot?
}

/// Proveedor único: lee el resumen que la app guarda en el App Group.
struct OverloadTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> OverloadEntry {
        OverloadEntry(date: Date(), snapshot: WidgetSnapshot.placeholder)
    }

    func getSnapshot(in context: Context, completion: @escaping (OverloadEntry) -> Void) {
        let stored: WidgetSnapshot? = SharedStore.load()
        // Los datos de ejemplo solo se usan en la galería de widgets.
        let snapshot: WidgetSnapshot? = context.isPreview ? (stored ?? WidgetSnapshot.placeholder) : stored
        completion(OverloadEntry(date: Date(), snapshot: snapshot))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<OverloadEntry>) -> Void) {
        let now = Date()
        let entry = OverloadEntry(date: now, snapshot: SharedStore.load())
        let calendar = Calendar.current
        var refresh: Date = now.addingTimeInterval(30 * 60)
        // Al cambiar de día el contenido de "hoy" deja de valer: se fuerza una recarga a medianoche.
        if let tomorrow = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now)), tomorrow < refresh {
            refresh = tomorrow.addingTimeInterval(1)
        }
        completion(Timeline(entries: [entry], policy: .after(refresh)))
    }
}

/// Qué toca hoy, teniendo en cuenta que el resumen puede ser de un día anterior.
enum WidgetTodayState {
    case workout(name: String, muscles: [String])
    case completed(name: String?)
    case rest
    /// No hay programa activo.
    case noPlan
    /// El resumen es antiguo y no permite saber qué toca hoy.
    case outdated
}

extension WidgetSnapshot {
    func todayState(at date: Date) -> WidgetTodayState {
        let calendar = Calendar.current
        if calendar.isDate(updatedAt, inSameDayAs: date) {
            if todayCompleted { return .completed(name: todayWorkoutName) }
            if let name = todayWorkoutName { return .workout(name: name, muscles: todayMuscles) }
            return todayIsRest ? .rest : .noPlan
        }
        // Resumen de otro día: solo se puede deducir "hoy" a partir del próximo entrenamiento guardado.
        guard let nextName = nextWorkoutName, let nextDate = nextWorkoutDate else {
            return weekTarget == 0 ? .noPlan : .outdated
        }
        if calendar.isDate(nextDate, inSameDayAs: date) {
            return .workout(name: nextName, muscles: [])
        }
        return nextDate > date ? .rest : .outdated
    }

    /// Próximo entrenamiento todavía vigente (hoy o más adelante).
    func upcomingWorkout(at date: Date) -> (name: String, date: Date)? {
        guard let name = nextWorkoutName, let nextDate = nextWorkoutDate else { return nil }
        let todayStart: Date = Calendar.current.startOfDay(for: date)
        guard nextDate >= todayStart else { return nil }
        return (name: name, date: nextDate)
    }

    /// Los totales semanales solo valen si el resumen es de la semana en curso.
    func isCurrentWeek(at date: Date) -> Bool {
        Calendar.current.isDate(updatedAt, equalTo: date, toGranularity: .weekOfYear)
    }

    func weekWorkouts(at date: Date) -> Int {
        isCurrentWeek(at: date) ? weekWorkouts : 0
    }

    func weekVolume(at date: Date) -> Double {
        isCurrentWeek(at: date) ? weekVolumeKg : 0
    }

    func weekProgress(at date: Date) -> Double {
        guard weekTarget > 0 else { return 0 }
        return min(1, Double(weekWorkouts(at: date)) / Double(weekTarget))
    }

    var accentColor: Color {
        WidgetTheme.accent(hex: accentHex)
    }
}
