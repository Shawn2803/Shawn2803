import Foundation
import Combine
import WatchConnectivity
import WatchKit
import OverloadKit

/// Estado del entrenamiento en el reloj. El iPhone es la fuente de verdad: el reloj muestra lo que
/// recibe y envía órdenes (`WatchCommand`); nunca guarda datos por su cuenta.
final class WatchSessionModel: NSObject, ObservableObject, WCSessionDelegate {
    @Published private(set) var state: WatchWorkoutState = WatchWorkoutState.idle
    @Published private(set) var isResting: Bool = false
    @Published private(set) var isPhoneReachable: Bool = false

    private var didActivate = false
    private var restWorkItem: DispatchWorkItem?

    // MARK: Conexión

    func activate() {
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        if didActivate {
            if session.activationState == .activated {
                send(.requestState)
            }
            return
        }
        didActivate = true
        session.delegate = self
        session.activate()
    }

    /// Envía una orden al iPhone: mensaje inmediato si está al alcance; si no (o si falla), en cola.
    func send(_ command: WatchCommand) {
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        guard session.activationState == .activated else { return }
        let payload: [String: Any] = WatchCodec.encode(command, key: WatchCodec.commandKey)
        guard !payload.isEmpty else { return }
        if session.isReachable {
            session.sendMessage(payload, replyHandler: nil, errorHandler: { _ in
                if command != .requestState {
                    WCSession.default.transferUserInfo(WatchCodec.encode(command, key: WatchCodec.commandKey))
                }
            })
        } else if command != .requestState {
            session.transferUserInfo(payload)
        }
    }

    // MARK: Acciones

    func completeSet(_ set: WatchWorkoutState.SetItem, weightKg: Double, reps: Int) {
        send(.completeSet(setID: set.id, weightKg: weightKg, reps: reps))
        WKInterfaceDevice.current().play(.success)
        // Actualización optimista; el iPhone enviará enseguida el estado definitivo.
        var updated: WatchWorkoutState = state
        for exerciseIndex in updated.exercises.indices {
            for setIndex in updated.exercises[exerciseIndex].sets.indices where updated.exercises[exerciseIndex].sets[setIndex].id == set.id {
                updated.exercises[exerciseIndex].sets[setIndex].weightKg = weightKg
                updated.exercises[exerciseIndex].sets[setIndex].reps = reps
                updated.exercises[exerciseIndex].sets[setIndex].isCompleted = true
            }
        }
        state = updated
    }

    func skipRest() {
        send(.skipRest)
        WKInterfaceDevice.current().play(.click)
        var updated: WatchWorkoutState = state
        updated.restEndsAt = nil
        apply(updated, playHaptics: false)
    }

    func finishWorkout() {
        send(.finishWorkout)
        WKInterfaceDevice.current().play(.success)
    }

    // MARK: Estado

    private func apply(_ newState: WatchWorkoutState, playHaptics: Bool) {
        state = newState
        restWorkItem?.cancel()
        restWorkItem = nil
        guard newState.isActive, let endsAt = newState.restEndsAt else {
            isResting = false
            return
        }
        let remaining: TimeInterval = endsAt.timeIntervalSinceNow
        guard remaining > 0 else {
            isResting = false
            return
        }
        isResting = true
        let item = DispatchWorkItem { [weak self] in
            guard let self else { return }
            self.isResting = false
            // Si el reloj estuvo suspendido y el aviso llega tarde, no se vibra.
            if abs(endsAt.timeIntervalSinceNow) < 3 {
                WKInterfaceDevice.current().play(.notification)
            }
        }
        restWorkItem = item
        DispatchQueue.main.asyncAfter(deadline: .now() + remaining, execute: item)
    }

    private func receive(_ payload: [String: Any]) {
        guard let newState = WatchCodec.decode(WatchWorkoutState.self, from: payload, key: WatchCodec.stateKey) else { return }
        DispatchQueue.main.async { [weak self] in
            self?.apply(newState, playHaptics: true)
        }
    }

    // MARK: WCSessionDelegate

    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        guard activationState == .activated else { return }
        let context: [String: Any] = session.receivedApplicationContext
        let reachable: Bool = session.isReachable
        receive(context)
        DispatchQueue.main.async { [weak self] in
            self?.isPhoneReachable = reachable
            self?.send(.requestState)
        }
    }

    func sessionReachabilityDidChange(_ session: WCSession) {
        let reachable: Bool = session.isReachable
        DispatchQueue.main.async { [weak self] in
            self?.isPhoneReachable = reachable
            if reachable {
                self?.send(.requestState)
            }
        }
    }

    func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        receive(applicationContext)
    }

    func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        receive(message)
    }

    func session(_ session: WCSession, didReceiveMessage message: [String: Any], replyHandler: @escaping ([String: Any]) -> Void) {
        receive(message)
        replyHandler([:])
    }
}
