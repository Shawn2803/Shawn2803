import SwiftUI
import SwiftData
import OverloadKit

/// Comunidad. Sin servidor todavía: el feed es local al dispositivo y así se indica.
@MainActor
struct CommunityView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \SocialPost.date, order: .reverse) private var posts: [SocialPost]

    @State private var shareContent: ShareCardContent?
    @State private var postToDelete: SocialPost?

    init() {}

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: OL.Space.l) {
                    CommunityStatusCard()
                    feed
                    CommunityComingSoonSection()
                }
                .padding(OL.Space.l)
            }
            .olScreenBackground()
            .navigationTitle("Comunidad")
        }
        .sheet(item: $shareContent) { content in
            ShareCardComposerView(content: content)
        }
        .confirmationDialog("¿Eliminar esta publicación?", isPresented: deleteBinding, titleVisibility: .visible) {
            Button("Eliminar publicación", role: .destructive, action: confirmDelete)
            Button("Cancelar", role: .cancel) { postToDelete = nil }
        } message: {
            Text("El entrenamiento seguirá en tu historial.")
        }
    }

    @ViewBuilder
    private var feed: some View {
        SectionHeader(title: String(localized: "Tu actividad"))
        if posts.isEmpty {
            OLCard {
                EmptyStateView(
                    systemImage: "figure.strengthtraining.traditional",
                    title: String(localized: "Aún no has publicado nada"),
                    message: String(localized: "Al terminar un entrenamiento podrás publicarlo aquí desde la pantalla de resumen. Tus publicaciones se guardan solo en este dispositivo.")
                )
            }
        } else {
            ForEach(posts, id: \.id) { post in
                CommunityPostCard(
                    post: post,
                    onShare: { share(post) },
                    onDelete: { postToDelete = post }
                )
            }
        }
    }

    private var deleteBinding: Binding<Bool> {
        Binding(
            get: { postToDelete != nil },
            set: { newValue in
                if !newValue { postToDelete = nil }
            }
        )
    }

    private func confirmDelete() {
        guard let post = postToDelete else { return }
        postToDelete = nil
        SocialService.shared.delete(post, context: context)
        Haptics.warning()
    }

    private func share(_ post: SocialPost) {
        shareContent = .workout(CommunityShareBuilder.summary(for: post, context: context))
    }
}

/// Reconstruye el resumen de la sesión para la tarjeta de compartir.
@MainActor
enum CommunityShareBuilder {
    static func summary(for post: SocialPost, context: ModelContext) -> WorkoutSummary {
        let repository = WorkoutRepository(context: context)
        if let sessionID = post.sessionID, let session = repository.session(id: sessionID), session.endedAt != nil {
            let records: [PersonalRecord] = repository.personalRecords()
                .filter { $0.sessionID == sessionID }
                .map { $0.record }
            return WorkoutManager.makeSummary(session: session, records: records,
                                              bodyweight: repository.latestBodyweight())
        }
        // La sesión ya no existe: se usan los agregados guardados en la publicación.
        return WorkoutSummary(
            id: post.sessionID ?? post.id,
            name: post.title,
            date: post.date,
            durationSeconds: post.durationSeconds,
            volumeKg: post.volumeKg,
            effectiveSets: post.effectiveSets,
            totalReps: 0,
            exerciseCount: post.exerciseCount,
            records: [],
            muscles: [],
            isPartial: false
        )
    }
}

/// Estado honesto de la comunidad: modo local.
struct CommunityStatusCard: View {
    @Environment(\.accent) private var accent

    var body: some View {
        OLCard {
            VStack(alignment: .leading, spacing: OL.Space.m) {
                HStack(spacing: OL.Space.s) {
                    Image(systemName: "iphone")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(accent)
                    OLLabel(String(localized: "Modo local"))
                }
                Text("Comunidad en modo local — amigos, grupos y desafíos grupales se activan al conectar el servidor")
                    .font(.olBodyStrong)
                    .foregroundStyle(OL.Palette.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                Text("OVERLOAD todavía no tiene servidor: no hay cuentas ni otros usuarios. Lo que publicas se guarda en este dispositivo y solo lo ves tú. Puedes compartir tus entrenamientos fuera de la app con las tarjetas para compartir.")
                    .font(.olCaption)
                    .foregroundStyle(OL.Palette.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// Funciones que dependen del servidor, mostradas como no disponibles (sin usuarios inventados).
struct CommunityComingSoonSection: View {
    var body: some View {
        VStack(alignment: .leading, spacing: OL.Space.m) {
            SectionHeader(title: String(localized: "Requiere servidor"))
            OLCard {
                VStack(spacing: OL.Space.m) {
                    row(icon: "person.2.fill", title: String(localized: "Amigos"),
                        detail: String(localized: "Seguir a otras personas y ver sus entrenamientos."))
                    Divider().overlay(OL.Palette.stroke)
                    row(icon: "person.3.fill", title: String(localized: "Grupos"),
                        detail: String(localized: "Entrenar con tu gimnasio o tu equipo."))
                    Divider().overlay(OL.Palette.stroke)
                    row(icon: "flag.checkered", title: String(localized: "Desafíos grupales"),
                        detail: String(localized: "Competir en constancia o volumen con tu grupo."))
                }
            }
        }
    }

    private func row(icon: String, title: String, detail: String) -> some View {
        HStack(spacing: OL.Space.m) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(OL.Palette.textTertiary)
                .frame(width: 30)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.olBodyStrong)
                    .foregroundStyle(OL.Palette.textSecondary)
                Text(detail)
                    .font(.olCaption)
                    .foregroundStyle(OL.Palette.textTertiary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: OL.Space.s)
            Text("Próximamente")
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(OL.Palette.textTertiary)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(OL.Palette.surfaceRaised, in: Capsule())
        }
        .accessibilityElement(children: .combine)
    }
}
