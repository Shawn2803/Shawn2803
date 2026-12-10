import Foundation
import WatchConnectivity
import OverloadKit

/// Lado iPhone de WatchConnectivity: envía el estado del entrenamiento al reloj y recibe sus órdenes.
final class PhoneConnectivityService: NSObject, WCSessionDelegate, @unchecked Sendable {
    /// Orden recibida del reloj. Siempre se invoca en el actor principal.
    var onCommand: (@MainActor (WatchCommand) -> Void)?

    /// Último estado pedido; se (re)envía cuando la sesión termina de activarse. Solo se toca en la cola principal.
    private var latestState: WatchWorkoutState?

    private var session: WCSession? {
        WCSession.isSupported() ? WCSession.default : nil
    }

    func activate() {
        guard let session else { return }
        session.delegate = self
        session.activate()
    }

    func send(state: WatchWorkoutState) {
        latestState = state
        transmit(state)
    }

    private func transmit(_ state: WatchWorkoutState) {
        guard let session, session.activationState == .activated else { return }
        guard session.isPaired, session.isWatchAppInstalled else { return }
        let payload: [String: Any] = WatchCodec.encode(state, key: WatchCodec.stateKey)
        guard !payload.isEmpty else { return }
        // El contexto de aplicación garantiza que el reloj reciba el último estado aunque no esté al alcance.
        try? session.updateApplicationContext(payload)
        if session.isReachable {
            session.sendMessage(payload, replyHandler: nil, errorHandler: nil)
        }
    }

    private func receive(_ message: [String: Any]) {
        guard let command = WatchCodec.decode(WatchCommand.self, from: message, key: WatchCodec.commandKey) else { return }
        Task { @MainActor [weak self] in
            self?.onCommand?(command)
        }
    }

    // MARK: WCSessionDelegate

    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        guard activationState == .activated else { return }
        DispatchQueue.main.async { [weak self] in
            guard let self, let state = self.latestState else { return }
            self.transmit(state)
        }
    }

    func sessionDidBecomeInactive(_ session: WCSession) {}

    func sessionDidDeactivate(_ session: WCSession) {
        // Ocurre al cambiar de reloj emparejado: hay que reactivar la sesión.
        session.activate()
    }

    func sessionReachabilityDidChange(_ session: WCSession) {
        guard session.isReachable else { return }
        DispatchQueue.main.async { [weak self] in
            guard let self, let state = self.latestState else { return }
            self.transmit(state)
        }
    }

    func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        receive(message)
    }

    func session(_ session: WCSession, didReceiveMessage message: [String: Any], replyHandler: @escaping ([String: Any]) -> Void) {
        receive(message)
        replyHandler([:])
    }

    func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any] = [:]) {
        receive(userInfo)
    }
}
