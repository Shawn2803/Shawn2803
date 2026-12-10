import SwiftUI
import SwiftData
import OverloadKit

/// Comparación de dos fotos de la misma pose: lado a lado o superpuestas.
struct ProgressPhotoCompareView: View {
    let pose: PhotoPose

    @Environment(AppSettings.self) private var settings
    @Environment(\.accent) private var accent
    @Query(sort: \ProgressPhoto.date, order: .forward) private var photos: [ProgressPhoto]

    @State private var beforeID: UUID?
    @State private var afterID: UUID?
    @State private var modeIndex: Int = 0
    @State private var overlayOpacity: Double = 0.5

    init(pose: PhotoPose) {
        self.pose = pose
    }

    var body: some View {
        let candidates: [ProgressPhotoRef] = refs
        let before: ProgressPhotoRef? = resolve(beforeID, in: candidates) ?? candidates.first
        let after: ProgressPhotoRef? = resolve(afterID, in: candidates) ?? candidates.last
        return ScrollView {
            VStack(spacing: OL.Space.l) {
                pickers(candidates: candidates, before: before, after: after)
                if let before, let after {
                    ProgressChipRow(titles: modeTitles, selection: $modeIndex)
                    comparison(before: before, after: after)
                    ProgressPhotoCompareInfo(before: before, after: after)
                } else {
                    OLCard {
                        ProgressFootnote(text: String(localized: "Necesitas al menos dos fotos de esta pose para compararlas."))
                    }
                }
                ProgressFootnote(text: String(localized: "La comparación solo se muestra aquí. Tus fotos nunca se comparten automáticamente."))
            }
            .padding(OL.Space.l)
        }
        .olScreenBackground()
        .navigationTitle(Text("Comparar · \(pose.name.localized)"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private var refs: [ProgressPhotoRef] {
        let current: PhotoPose = pose
        return photos.filter { $0.pose == current }.map { ProgressPhotoRef(photo: $0) }
    }

    private var modeTitles: [String] {
        [String(localized: "Lado a lado"), String(localized: "Superpuestas")]
    }

    private func resolve(_ id: UUID?, in candidates: [ProgressPhotoRef]) -> ProgressPhotoRef? {
        guard let id else { return nil }
        return candidates.first { $0.id == id }
    }

    private func pickers(candidates: [ProgressPhotoRef], before: ProgressPhotoRef?, after: ProgressPhotoRef?) -> some View {
        OLCard {
            HStack(spacing: OL.Space.m) {
                picker(title: String(localized: "Antes"), candidates: candidates, current: before) { (id: UUID) in
                    beforeID = id
                }
                picker(title: String(localized: "Después"), candidates: candidates, current: after) { (id: UUID) in
                    afterID = id
                }
            }
        }
    }

    private func picker(title: String, candidates: [ProgressPhotoRef], current: ProgressPhotoRef?,
                        onPick: @escaping (UUID) -> Void) -> some View {
        let currentText: String = current.map { ProgressFormat.day($0.date) } ?? "—"
        return VStack(alignment: .leading, spacing: OL.Space.xs) {
            OLLabel(title)
            Menu {
                ForEach(candidates) { (item: ProgressPhotoRef) in
                    Button(ProgressFormat.day(item.date)) {
                        onPick(item.id)
                    }
                }
            } label: {
                BodyMenuLabel(text: currentText)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private func comparison(before: ProgressPhotoRef, after: ProgressPhotoRef) -> some View {
        if modeIndex == 0 {
            HStack(spacing: OL.Space.s) {
                ProgressPhotoComparePane(photo: before)
                ProgressPhotoComparePane(photo: after)
            }
        } else {
            overlayPane(before: before, after: after)
        }
    }

    private func overlayPane(before: ProgressPhotoRef, after: ProgressPhotoRef) -> some View {
        VStack(spacing: OL.Space.m) {
            Color.clear
                .aspectRatio(0.75, contentMode: .fit)
                .overlay(ProgressStoredImage(filename: before.filename, maxDimension: 1400, contentMode: .fill))
                .overlay(
                    ProgressStoredImage(filename: after.filename, maxDimension: 1400, contentMode: .fill)
                        .opacity(overlayOpacity)
                )
                .clipShape(RoundedRectangle(cornerRadius: OL.Radius.card, style: .continuous))
            OLCard(padding: OL.Space.m) {
                VStack(alignment: .leading, spacing: OL.Space.s) {
                    OLLabel(String(localized: "Transparencia de la foto «después»"))
                    HStack(spacing: OL.Space.s) {
                        Text("Antes")
                            .font(.olCaption)
                            .foregroundStyle(OL.Palette.textSecondary)
                        Slider(value: $overlayOpacity, in: 0...1)
                            .tint(accent)
                        Text("Después")
                            .font(.olCaption)
                            .foregroundStyle(OL.Palette.textSecondary)
                    }
                }
            }
        }
    }
}

struct ProgressPhotoComparePane: View {
    let photo: ProgressPhotoRef

    var body: some View {
        VStack(spacing: OL.Space.xs) {
            Color.clear
                .aspectRatio(0.75, contentMode: .fit)
                .overlay(ProgressStoredImage(filename: photo.filename, maxDimension: 1000, contentMode: .fill))
                .clipShape(RoundedRectangle(cornerRadius: OL.Radius.tile, style: .continuous))
            Text(ProgressFormat.day(photo.date))
                .font(.olCaption)
                .foregroundStyle(OL.Palette.textSecondary)
        }
    }
}

struct ProgressPhotoCompareInfo: View {
    let before: ProgressPhotoRef
    let after: ProgressPhotoRef

    @Environment(AppSettings.self) private var settings

    var body: some View {
        OLCard {
            VStack(alignment: .leading, spacing: OL.Space.m) {
                HStack(alignment: .top, spacing: OL.Space.m) {
                    StatTile(title: String(localized: "Antes"), value: ProgressFormat.day(before.date),
                             unit: nil, change: nil, compact: true)
                    StatTile(title: String(localized: "Después"), value: ProgressFormat.day(after.date),
                             unit: nil, change: nil, compact: true)
                    StatTile(title: String(localized: "Días"), value: "\(elapsedDays)", unit: nil, change: nil, compact: true)
                }
                HStack(alignment: .top, spacing: OL.Space.m) {
                    StatTile(title: String(localized: "Peso antes"), value: weightText(before.weight),
                             unit: nil, change: nil, compact: true)
                    StatTile(title: String(localized: "Peso después"), value: weightText(after.weight),
                             unit: nil, change: nil, compact: true)
                    StatTile(title: String(localized: "Diferencia"), value: deltaText, unit: nil, change: nil, compact: true)
                }
            }
        }
    }

    private var elapsedDays: Int {
        abs(ProgressFormat.daysBetween(before.date, after.date))
    }

    private func weightText(_ weight: Double?) -> String {
        guard let weight else { return "—" }
        return settings.weightText(weight)
    }

    private var deltaText: String {
        guard let first = before.weight, let second = after.weight else { return "—" }
        let shown: Double = settings.unit.fromKilograms(second) - settings.unit.fromKilograms(first)
        return "\(ProgressFormat.signed(shown)) \(settings.unit.symbol)"
    }
}
