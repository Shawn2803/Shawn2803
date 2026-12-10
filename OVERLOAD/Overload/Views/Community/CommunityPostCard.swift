import SwiftUI
import SwiftData
import OverloadKit

/// Tarjeta de actividad al estilo de un feed deportivo.
struct CommunityPostCard: View {
    let post: SocialPost
    let onShare: () -> Void
    let onDelete: () -> Void

    @Environment(\.modelContext) private var context
    @Environment(AppSettings.self) private var settings
    @Environment(\.accent) private var accent

    @State private var showComments: Bool = false

    var body: some View {
        OLCard {
            VStack(alignment: .leading, spacing: OL.Space.l) {
                CommunityPostHeader(post: post, onShare: onShare, onDelete: onDelete)
                Text(post.title)
                    .font(.olDisplay(20))
                    .foregroundStyle(OL.Palette.textPrimary)
                    .lineLimit(2)
                    .minimumScaleFactor(0.6)
                    .fixedSize(horizontal: false, vertical: true)
                stats
                actionBar
                if showComments {
                    CommunityCommentsView(post: post)
                }
            }
        }
    }

    private var stats: some View {
        VStack(alignment: .leading, spacing: OL.Space.m) {
            HStack(alignment: .top, spacing: OL.Space.m) {
                StatTile(title: String(localized: "Duración"),
                         value: OverloadFormat.duration(post.durationSeconds), compact: true)
                StatTile(title: String(localized: "Ejercicios"), value: "\(post.exerciseCount)", compact: true)
                StatTile(title: String(localized: "Series efectivas"), value: "\(post.effectiveSets)", compact: true)
            }
            HStack(alignment: .top, spacing: OL.Space.m) {
                StatTile(title: String(localized: "Volumen"), value: volumeValue,
                         unit: settings.unit.symbol, compact: true)
                StatTile(title: String(localized: "Récords personales"), value: "\(post.recordCount)", compact: true)
                Color.clear.frame(maxWidth: .infinity).frame(height: 1)
            }
        }
    }

    private var volumeValue: String {
        OverloadFormat.number(settings.unit.fromKilograms(post.volumeKg).rounded(), maxDecimals: 0)
    }

    private var actionBar: some View {
        HStack(spacing: OL.Space.l) {
            Button(action: toggleReaction) {
                HStack(spacing: 6) {
                    Image(systemName: post.didReact ? "flame.fill" : "flame")
                    Text(verbatim: "\(post.reactions)")
                        .font(.olNumber(14))
                }
                .foregroundStyle(post.didReact ? accent : OL.Palette.textSecondary)
            }
            .accessibilityLabel(Text("Reaccionar"))
            Button(action: toggleComments) {
                HStack(spacing: 6) {
                    Image(systemName: showComments ? "bubble.left.fill" : "bubble.left")
                    Text(verbatim: "\(post.comments.count)")
                        .font(.olNumber(14))
                }
                .foregroundStyle(OL.Palette.textSecondary)
            }
            .accessibilityLabel(Text("Comentarios"))
            Spacer()
            Button(action: onShare) {
                Label("Tarjeta", systemImage: "square.and.arrow.up")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(OL.Palette.textPrimary)
            }
        }
        .font(.system(size: 16, weight: .semibold))
        .buttonStyle(PressScaleStyle())
    }

    private func toggleReaction() {
        Haptics.impact()
        SocialService.shared.toggleReaction(on: post, context: context)
    }

    private func toggleComments() {
        Haptics.tap()
        withAnimation(.easeInOut(duration: 0.2)) {
            showComments.toggle()
        }
    }
}

/// Autor, fecha y menú de la publicación.
struct CommunityPostHeader: View {
    let post: SocialPost
    let onShare: () -> Void
    let onDelete: () -> Void

    @Environment(\.accent) private var accent

    var body: some View {
        HStack(spacing: OL.Space.m) {
            Text(verbatim: initials)
                .font(.system(size: 14, weight: .heavy).width(.expanded))
                .foregroundStyle(OL.Palette.onAccent)
                .frame(width: 38, height: 38)
                .background(accent, in: Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(post.authorName)
                    .font(.olBodyStrong)
                    .foregroundStyle(OL.Palette.textPrimary)
                    .lineLimit(1)
                Text(post.date.formatted(date: .abbreviated, time: .shortened))
                    .font(.olCaption)
                    .foregroundStyle(OL.Palette.textSecondary)
            }
            Spacer()
            menu
        }
    }

    private var menu: some View {
        Menu {
            Button(action: onShare) {
                Label("Compartir como tarjeta", systemImage: "square.and.arrow.up")
            }
            if post.isMine {
                Button(role: .destructive, action: onDelete) {
                    Label("Eliminar publicación", systemImage: "trash")
                }
            }
        } label: {
            Image(systemName: "ellipsis")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(OL.Palette.textSecondary)
                .frame(width: 36, height: 36)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(Text("Opciones"))
    }

    private var initials: String {
        let parts: [Substring] = post.authorName.split(separator: " ").prefix(2).map { $0 }
        let letters: String = parts.compactMap { $0.first }.map { String($0) }.joined()
        return letters.isEmpty ? "OL" : letters.uppercased()
    }
}

/// Comentarios locales de una publicación.
struct CommunityCommentsView: View {
    let post: SocialPost

    @Environment(\.modelContext) private var context
    @Environment(\.accent) private var accent

    @State private var draft: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: OL.Space.m) {
            Divider().overlay(OL.Palette.stroke)
            if post.comments.isEmpty {
                Text("Sin comentarios. Puedes dejarte una nota sobre esta sesión.")
                    .font(.olCaption)
                    .foregroundStyle(OL.Palette.textTertiary)
            } else {
                ForEach(Array(post.comments.enumerated()), id: \.offset) { item in
                    commentRow(index: item.offset, text: item.element)
                }
            }
            composer
        }
    }

    private func commentRow(index: Int, text: String) -> some View {
        HStack(alignment: .top, spacing: OL.Space.s) {
            Text(text)
                .font(.olBody)
                .foregroundStyle(OL.Palette.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: OL.Space.s)
            Button {
                SocialService.shared.removeComment(at: index, from: post, context: context)
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(OL.Palette.textTertiary)
                    .frame(width: 28, height: 28)
            }
            .accessibilityLabel(Text("Eliminar comentario"))
        }
        .padding(OL.Space.m)
        .background(OL.Palette.surfaceRaised, in: RoundedRectangle(cornerRadius: OL.Radius.tile, style: .continuous))
    }

    private var composer: some View {
        HStack(spacing: OL.Space.s) {
            TextField("Añadir un comentario", text: $draft, axis: .vertical)
                .font(.olBody)
                .lineLimit(1...4)
                .padding(.horizontal, OL.Space.m)
                .padding(.vertical, 10)
                .background(OL.Palette.surfaceRaised, in: RoundedRectangle(cornerRadius: OL.Radius.tile, style: .continuous))
            Button(action: send) {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.system(size: 30))
                    .foregroundStyle(canSend ? accent : OL.Palette.textTertiary)
            }
            .disabled(!canSend)
            .accessibilityLabel(Text("Enviar comentario"))
        }
    }

    private var canSend: Bool {
        !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func send() {
        SocialService.shared.addComment(draft, to: post, context: context)
        draft = ""
        Haptics.tap()
    }
}
