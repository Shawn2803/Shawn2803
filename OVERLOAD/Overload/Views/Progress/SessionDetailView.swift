import SwiftUI
import SwiftData
import OverloadKit

/// Detalle de una sesión pasada.
struct SessionDetailView: View {
    let sessionID: UUID

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(AppSettings.self) private var settings
    @Environment(\.accent) private var accent
    @Query(sort: \PersonalRecordEntry.date, order: .reverse) private var allRecords: [PersonalRecordEntry]

    @State private var session: WorkoutSession?
    @State private var didLoad: Bool = false
    @State private var volumeKg: Double = 0
    @State private var effectiveSets: Int = 0
    @State private var bodyweight: Double?
    @State private var showShare: Bool = false
    @State private var showDeleteConfirm: Bool = false

    init(sessionID: UUID) {
        self.sessionID = sessionID
    }

    var body: some View {
        ScrollView {
            VStack(spacing: OL.Space.l) {
                content
            }
            .padding(OL.Space.l)
        }
        .olScreenBackground()
        .navigationTitle("Entrenamiento")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showShare = true
                } label: {
                    Image(systemName: "square.and.arrow.up")
                }
                .disabled(session == nil)
                .accessibilityLabel(Text("Compartir"))
            }
        }
        .onAppear(perform: load)
        .sheet(isPresented: $showShare) {
            shareSheet
        }
        .confirmationDialog("¿Eliminar este entrenamiento?", isPresented: $showDeleteConfirm, titleVisibility: .visible) {
            Button("Eliminar", role: .destructive) {
                deleteSession()
            }
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text("Se borrarán sus series y los récords conseguidos en él. Esta acción no se puede deshacer.")
        }
    }

    @ViewBuilder
    private var content: some View {
        if let session {
            SessionDetailHeaderCard(session: session, volumeKg: volumeKg, effectiveSets: effectiveSets)
            recordsSection
            ForEach(session.sortedExercises) { (exercise: WorkoutExercise) in
                SessionDetailExerciseCard(exercise: exercise)
            }
            if session.endedAt != nil {
                SecondaryButton(title: String(localized: "Eliminar entrenamiento"), systemImage: "trash") {
                    showDeleteConfirm = true
                }
            }
        } else if didLoad {
            OLCard {
                EmptyStateView(
                    systemImage: "questionmark.folder",
                    title: String(localized: "Entrenamiento no encontrado"),
                    message: String(localized: "Puede que se haya eliminado.")
                )
            }
        }
    }

    private var sessionRecords: [PersonalRecordEntry] {
        allRecords.filter { $0.sessionID == sessionID }
    }

    @ViewBuilder
    private var recordsSection: some View {
        let records: [PersonalRecordEntry] = sessionRecords
        if !records.isEmpty {
            OLCard {
                VStack(alignment: .leading, spacing: OL.Space.m) {
                    SectionHeader(title: String(localized: "Récords conseguidos"))
                    ForEach(records) { (entry: PersonalRecordEntry) in
                        SessionDetailRecordRow(entry: entry)
                    }
                }
            }
        }
    }

    @MainActor
    @ViewBuilder
    private var shareSheet: some View {
        if let session {
            let records: [PersonalRecord] = sessionRecords.map { $0.record }
            let summary: WorkoutSummary = WorkoutManager.makeSummary(session: session, records: records, bodyweight: bodyweight)
            ShareCardComposerView(content: .workout(summary))
        }
    }

    private func load() {
        let repository = WorkoutRepository(context: context)
        let found: WorkoutSession? = repository.session(id: sessionID)
        let weight: Double? = repository.latestBodyweight()
        session = found
        bodyweight = weight
        didLoad = true
        guard let found else { return }
        let record: SessionRecord = found.record
        volumeKg = VolumeCalculator.volume(of: record, bodyweight: weight, resolve: ExerciseLibrary.resolve)
        effectiveSets = VolumeCalculator.effectiveSets(in: record)
    }

    private func deleteSession() {
        guard let target = session else { return }
        let related: [PersonalRecordEntry] = sessionRecords
        session = nil
        for entry in related {
            context.delete(entry)
        }
        context.delete(target)
        try? context.save()
        ProgressPlatform.refreshWidgets(context: context)
        Haptics.warning()
        dismiss()
    }
}

struct SessionDetailHeaderCard: View {
    let session: WorkoutSession
    let volumeKg: Double
    let effectiveSets: Int

    @Environment(AppSettings.self) private var settings

    var body: some View {
        OLCard {
            VStack(alignment: .leading, spacing: OL.Space.m) {
                titleBlock
                HStack(alignment: .top, spacing: OL.Space.m) {
                    StatTile(title: String(localized: "Duración"), value: OverloadFormat.duration(session.duration),
                             unit: nil, change: nil, compact: true)
                    StatTile(title: String(localized: "Volumen"), value: volumeValue,
                             unit: settings.unit.symbol, change: nil, compact: true)
                    StatTile(title: String(localized: "Series efectivas"), value: "\(effectiveSets)",
                             unit: nil, change: nil, compact: true)
                }
                fatigueRow
                notesBlock
            }
        }
    }

    private var volumeValue: String {
        OverloadFormat.number(settings.unit.fromKilograms(volumeKg).rounded(), maxDecimals: 0)
    }

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: OL.Space.xs) {
            Text(session.name)
                .font(.olDisplay(22))
                .foregroundStyle(OL.Palette.textPrimary)
            Text(ProgressFormat.dayTime(session.startedAt))
                .font(.olCaption)
                .foregroundStyle(OL.Palette.textSecondary)
            if session.isPartial {
                Chip(text: String(localized: "Parcial"), isSelected: false)
            }
            if session.endedAt == nil {
                Chip(text: String(localized: "En curso"), isSelected: true)
            }
        }
    }

    @ViewBuilder
    private var fatigueRow: some View {
        if let fatigue = session.fatigue {
            HStack(spacing: OL.Space.s) {
                OLLabel(String(localized: "Fatiga percibida"))
                Spacer(minLength: OL.Space.s)
                Text("\(fatigue)/5")
                    .font(.olNumber(16))
                    .foregroundStyle(OL.Palette.textPrimary)
            }
        }
    }

    @ViewBuilder
    private var notesBlock: some View {
        if !session.notes.isEmpty {
            VStack(alignment: .leading, spacing: OL.Space.xs) {
                OLLabel(String(localized: "Notas"))
                Text(session.notes)
                    .font(.olBody)
                    .foregroundStyle(OL.Palette.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

struct SessionDetailRecordRow: View {
    let entry: PersonalRecordEntry

    @Environment(AppSettings.self) private var settings
    @Environment(\.accent) private var accent

    var body: some View {
        HStack(alignment: .top, spacing: OL.Space.m) {
            Image(systemName: "trophy.fill")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(accent)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.olBodyStrong)
                    .foregroundStyle(OL.Palette.textPrimary)
                Text(RecordsFormat.kindName(entry.kind))
                    .font(.olCaption)
                    .foregroundStyle(OL.Palette.textSecondary)
            }
            Spacer(minLength: OL.Space.s)
            Text(RecordsFormat.value(entry, settings: settings))
                .font(.olNumber(15, weight: .semibold))
                .foregroundStyle(OL.Palette.textPrimary)
                .multilineTextAlignment(.trailing)
        }
    }

    private var title: String {
        entry.exerciseName ?? String(localized: "Sesión")
    }
}

struct SessionDetailExerciseCard: View {
    let exercise: WorkoutExercise

    var body: some View {
        let sets: [WorkoutSet] = exercise.sortedSets
        return OLCard {
            VStack(alignment: .leading, spacing: OL.Space.m) {
                Text(exercise.displayName)
                    .font(.olBodyStrong)
                    .foregroundStyle(OL.Palette.textPrimary)
                flags
                if sets.isEmpty {
                    ProgressFootnote(text: String(localized: "Sin series registradas."))
                } else {
                    ForEach(0..<sets.count, id: \.self) { (index: Int) in
                        SessionDetailSetRow(set: sets[index], number: workingNumber(sets: sets, index: index))
                    }
                }
                notes
            }
        }
    }

    /// Número de serie contando solo las que no son preparatorias.
    private func workingNumber(sets: [WorkoutSet], index: Int) -> Int {
        var number: Int = 0
        for position in 0...index where !sets[position].type.isPreparatory {
            number += 1
        }
        return number
    }

    @ViewBuilder
    private var flags: some View {
        if exercise.painReported || exercise.poorTechnique {
            HStack(spacing: OL.Space.s) {
                if exercise.painReported {
                    Label("Dolor", systemImage: "exclamationmark.triangle.fill")
                        .font(.olCaption)
                        .foregroundStyle(OL.Palette.warning)
                }
                if exercise.poorTechnique {
                    Label("Técnica mejorable", systemImage: "exclamationmark.circle")
                        .font(.olCaption)
                        .foregroundStyle(OL.Palette.warning)
                }
            }
        }
    }

    @ViewBuilder
    private var notes: some View {
        if !exercise.notes.isEmpty {
            ProgressFootnote(text: exercise.notes)
        }
    }
}

struct SessionDetailSetRow: View {
    let set: WorkoutSet
    let number: Int

    @Environment(AppSettings.self) private var settings
    @Environment(\.accent) private var accent

    var body: some View {
        HStack(spacing: OL.Space.m) {
            badge
            Text(loadText)
                .font(.olNumber(16, weight: .semibold))
                .foregroundStyle(OL.Palette.textPrimary)
            Spacer(minLength: OL.Space.s)
            Text(effortText)
                .font(.olCaption.monospacedDigit())
                .foregroundStyle(OL.Palette.textSecondary)
            Image(systemName: set.isCompleted ? "checkmark.circle.fill" : "circle")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(set.isCompleted ? accent : OL.Palette.textTertiary)
        }
        .opacity(set.isCompleted ? 1 : 0.5)
    }

    private var badgeText: String {
        let type: SetType = set.type
        if type == .working { return "\(number)" }
        return type.badge
    }

    private var badge: some View {
        let isPreparatory: Bool = set.type.isPreparatory
        return Text(badgeText)
            .font(.system(size: 12, weight: .bold).monospacedDigit())
            .foregroundStyle(isPreparatory ? OL.Palette.textSecondary : OL.Palette.textPrimary)
            .frame(width: 30, height: 24)
            .background(OL.Palette.surfaceRaised, in: RoundedRectangle(cornerRadius: 7, style: .continuous))
            .accessibilityLabel(Text(set.type.name.localized))
    }

    private var loadText: String {
        if set.weight > 0 {
            return "\(settings.weightText(set.weight)) × \(set.reps)"
        }
        return String(localized: "\(set.reps) reps")
    }

    private var effortText: String {
        if let rir = set.rir {
            return "RIR \(OverloadFormat.number(rir, maxDecimals: 1))"
        }
        if let rpe = set.rpe {
            return "RPE \(OverloadFormat.number(rpe, maxDecimals: 1))"
        }
        return ""
    }
}
