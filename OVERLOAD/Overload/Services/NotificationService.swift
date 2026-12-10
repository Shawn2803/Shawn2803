import Foundation
import UserNotifications

/// Notificaciones locales: aviso de fin de descanso cuando la app está en segundo plano.
final class NotificationService: NSObject, UNUserNotificationCenterDelegate {
    private static let restIdentifier = "overload.rest.end"

    private let center = UNUserNotificationCenter.current()

    override init() {
        super.init()
        center.delegate = self
    }

    /// Pide permiso (solo muestra el diálogo del sistema la primera vez). Devuelve si hay permiso.
    func requestAuthorization() async -> Bool {
        let center = self.center
        return await withCheckedContinuation { (continuation: CheckedContinuation<Bool, Never>) in
            center.requestAuthorization(options: [.alert, .sound]) { granted, _ in
                continuation.resume(returning: granted)
            }
        }
    }

    /// Programa (o reemplaza) el aviso de fin de descanso. Solo hay una petición pendiente a la vez.
    func scheduleRestEnd(at date: Date, exerciseName: String) {
        let interval: TimeInterval = date.timeIntervalSinceNow
        guard interval > 1 else {
            cancelRestEnd()
            return
        }
        let content = UNMutableNotificationContent()
        content.title = String(localized: "Descanso terminado")
        if exerciseName.isEmpty {
            content.body = String(localized: "Es hora de la siguiente serie.")
        } else {
            content.body = String(localized: "Siguiente serie: \(exerciseName)")
        }
        content.sound = .default
        let center = self.center
        let identifier = NotificationService.restIdentifier
        center.getNotificationSettings { settings in
            switch settings.authorizationStatus {
            case .denied:
                return
            case .notDetermined:
                center.requestAuthorization(options: [.alert, .sound]) { granted, _ in
                    guard granted else { return }
                    NotificationService.add(content: content, fireDate: date, identifier: identifier, center: center)
                }
            default:
                NotificationService.add(content: content, fireDate: date, identifier: identifier, center: center)
            }
        }
    }

    func cancelRestEnd() {
        center.removePendingNotificationRequests(withIdentifiers: [NotificationService.restIdentifier])
    }

    /// Retira del centro de notificaciones los avisos de descanso ya entregados.
    func clearDeliveredRestEnd() {
        center.removeDeliveredNotifications(withIdentifiers: [NotificationService.restIdentifier])
    }

    private static func add(content: UNMutableNotificationContent, fireDate: Date, identifier: String,
                            center: UNUserNotificationCenter) {
        let remaining: TimeInterval = fireDate.timeIntervalSinceNow
        guard remaining > 0.5 else { return }
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(1, remaining), repeats: false)
        // Añadir una petición con el mismo identificador reemplaza la anterior.
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        center.add(request, withCompletionHandler: nil)
    }

    // MARK: UNUserNotificationCenterDelegate

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound])
    }
}
