import Foundation
import SwiftData
import OverloadKit

// MARK: - Contrato del servidor (aún no implementado)
//
// OVERLOAD todavía no tiene backend. Este archivo define el contrato que debe cumplir una implementación
// remota (p. ej. Supabase: Auth + Postgres con Row Level Security + Realtime) y la capa local real que la
// app usa hoy. Mientras `SocialService.shared.backend` sea `nil`, el feed vive solo en el dispositivo.

/// Usuario público de la comunidad.
struct SocialUser: Identifiable, Hashable, Codable, Sendable {
    var id: UUID
    var displayName: String
    var handle: String
    var isFollowing: Bool
}

/// Publicación tal y como viaja por la red (equivalente remoto de `SocialPost`).
struct SocialFeedItem: Identifiable, Hashable, Codable, Sendable {
    var id: UUID
    var author: SocialUser
    var date: Date
    /// "workout", "record", "routine", "progress".
    var kind: String
    var title: String
    var body: String
    var durationSeconds: Double
    var exerciseCount: Int
    var effectiveSets: Int
    var volumeKg: Double
    var recordCount: Int
    var reactionCount: Int
    var didReact: Bool
    var commentCount: Int
}

struct SocialComment: Identifiable, Hashable, Codable, Sendable {
    var id: UUID
    var author: SocialUser
    var date: Date
    var text: String
}

struct SocialGroup: Identifiable, Hashable, Codable, Sendable {
    var id: UUID
    var name: String
    var memberCount: Int
    var isMember: Bool
}

struct SocialGroupChallenge: Identifiable, Hashable, Codable, Sendable {
    var id: UUID
    var groupID: UUID?
    var title: String
    /// Mismo significado que `ChallengeKind.rawValue`.
    var kind: String
    var target: Double
    var startDate: Date
    var endDate: Date?
    var participantCount: Int
}

/// Lo que debe ofrecer el servidor para activar amigos, grupos y desafíos grupales.
///
/// Notas para una implementación con Supabase:
/// - Autenticación: Sign in with Apple → `auth.users`; perfil público en `profiles(id, display_name, handle)`.
/// - Tablas: `posts`, `reactions(post_id, user_id)`, `comments`, `follows(follower_id, followee_id)`,
///   `groups`, `group_members`, `group_challenges`, `challenge_participants`.
/// - Privacidad: RLS para que un post solo sea visible para su autor y sus seguidores. Las fotos de progreso
///   y las mediciones corporales NUNCA se suben: no forman parte de este contrato.
/// - Solo se publican agregados de la sesión (duración, series, volumen, número de récords), no el detalle.
protocol SocialBackend: AnyObject {
    /// Feed de las personas seguidas y del propio usuario, de más reciente a más antiguo.
    func fetchFeed(before date: Date?, limit: Int) async throws -> [SocialFeedItem]
    /// Publica un elemento y devuelve la versión guardada (con `id` y `author` definitivos).
    func publish(_ item: SocialFeedItem) async throws -> SocialFeedItem
    func deletePost(id: UUID) async throws
    /// Añade o quita la reacción del usuario actual; devuelve el número total de reacciones.
    func react(postID: UUID, isOn: Bool) async throws -> Int
    func fetchComments(postID: UUID) async throws -> [SocialComment]
    func comment(postID: UUID, text: String) async throws -> SocialComment
    func follow(userID: UUID, isOn: Bool) async throws
    func searchUsers(query: String) async throws -> [SocialUser]
    func fetchGroups() async throws -> [SocialGroup]
    func joinGroup(id: UUID, isOn: Bool) async throws
    func fetchChallenges(groupID: UUID?) async throws -> [SocialGroupChallenge]
    func joinChallenge(id: UUID, isOn: Bool) async throws
}

// MARK: - Capa local

/// Punto de entrada social. Hoy escribe publicaciones locales (`SocialPost`); cuando exista un
/// `SocialBackend`, este servicio será quien las sincronice.
final class SocialService {
    static let shared = SocialService()

    /// `nil` hasta que se conecte un servidor. No hay credenciales ni proyecto remoto configurados.
    private(set) var backend: SocialBackend?

    private init() {}

    /// La comunidad remota (amigos, grupos, desafíos grupales) solo existe con servidor.
    var isRemoteAvailable: Bool {
        backend != nil
    }

    /// Conecta la implementación remota cuando exista.
    func connect(_ backend: SocialBackend) {
        self.backend = backend
    }

    /// Publicaciones locales, de la más reciente a la más antigua.
    func localPosts(context: ModelContext) -> [SocialPost] {
        let descriptor = FetchDescriptor<SocialPost>(sortBy: [SortDescriptor(\.date, order: .reverse)])
        return (try? context.fetch(descriptor)) ?? []
    }

    func isPublished(sessionID: UUID, context: ModelContext) -> Bool {
        localPosts(context: context).contains { $0.sessionID == sessionID }
    }

    /// Crea la publicación local de un entrenamiento finalizado. Si ya existe, la devuelve sin duplicarla.
    @discardableResult
    func publish(summary: WorkoutSummary, context: ModelContext) -> SocialPost {
        if let existing = localPosts(context: context).first(where: { $0.sessionID == summary.id }) {
            return existing
        }
        let post = SocialPost(authorName: authorName, kind: "workout", title: SocialService.title(for: summary))
        post.date = Date()
        post.sessionID = summary.id
        post.durationSeconds = summary.durationSeconds
        post.exerciseCount = summary.exerciseCount
        post.effectiveSets = summary.effectiveSets
        post.volumeKg = summary.volumeKg
        post.recordCount = summary.records.count
        post.isMine = true
        context.insert(post)
        try? context.save()
        return post
    }

    func delete(_ post: SocialPost, context: ModelContext) {
        context.delete(post)
        try? context.save()
    }

    func toggleReaction(on post: SocialPost, context: ModelContext) {
        post.didReact.toggle()
        post.reactions = max(0, post.reactions + (post.didReact ? 1 : -1))
        try? context.save()
    }

    func addComment(_ text: String, to post: SocialPost, context: ModelContext) {
        let trimmed: String = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        var comments: [String] = post.comments
        comments.append(trimmed)
        post.comments = comments
        try? context.save()
    }

    func removeComment(at index: Int, from post: SocialPost, context: ModelContext) {
        var comments: [String] = post.comments
        guard index >= 0, index < comments.count else { return }
        comments.remove(at: index)
        post.comments = comments
        try? context.save()
    }

    var authorName: String {
        let name: String = AppSettings.shared.displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        return name.isEmpty ? String(localized: "Tú") : name
    }

    /// "PULL DAY COMPLETADO"
    static func title(for summary: WorkoutSummary) -> String {
        let name: String = summary.name.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        let base: String = name.isEmpty ? String(localized: "ENTRENAMIENTO") : name
        if summary.isPartial {
            return String(localized: "\(base) · PARCIAL")
        }
        return String(localized: "\(base) COMPLETADO")
    }
}
