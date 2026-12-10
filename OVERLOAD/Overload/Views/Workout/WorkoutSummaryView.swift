import SwiftUI
import SwiftData
import OverloadKit

/// Celebración al terminar un entrenamiento: estadísticas, músculos y récords.
@MainActor
struct WorkoutSummaryView: View {
    let summary: WorkoutSummary

    @Environment(\.modelContext) private var context
    @Environment(AppSettings.self) private var settings
    @Environment(\.accent) private var accent
    @Environment(\.dismiss) private var dismiss
    @State private var appeared = false
    @State private var didPublish = false
    @State private var showWorkoutShare = false
    @State private var sharedRecord: PersonalRecord?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: OL.Space.l) {
                    hero
                    statsCard
                    recordsSection
                    musclesCard
                    actions
                }
                .padding(OL.Space.l)
            }
            .olScreenBackground()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Listo") {
                        dismiss()
                    }
                    .font(.system(size: 16, weight: .semibold))
                }
            }
            .sheet(isPresented: $showWorkoutShare) {
                ShareCardComposerView(content: .workout(summary))
            }
            .sheet(item: $sharedRecord) { record in
                ShareCardComposerView(content: .record(record, exerciseName: WorkoutSummaryText.exerciseName(for: record, fallback: summary.name)))
            }
            .onAppear(perform: animateIn)
        }
    }

    // MARK: Secciones

    private var hero: some View {
        VStack(spacing: OL.Space.m) {
            ZStack {
                Circle()
                    .fill(accent.opacity(0.16))
                    .frame(width: 96, height: 96)
                    .scaleEffect(appeared ? 1 : 0.3)
                Circle()
                    .fill(accent)
                    .frame(width: 68, height: 68)
                    .scaleEffect(appeared ? 1 : 0.2)
                Image(systemName: "checkmark")
                    .font(.system(size: 30, weight: .heavy))
                    .foregroundStyle(OL.Palette.onAccent)
                    .scaleEffect(appeared ? 1 : 0.1)
                    .rotationEffect(.degrees(appeared ? 0 : -40))
            }
            .opacity(appeared ? 1 : 0)
            OLLabel(heroLabel)
            Text(summary.name)
                .font(.olDisplay(26))
                .foregroundStyle(OL.Palette.textPrimary)
                .multilineTextAlignment(.center)
            Text(summary.date.formatted(date: .complete, time: .omitted))
                .font(.olCaption)
                .foregroundStyle(OL.Palette.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, OL.Space.s)
    }

    private var heroLabel: String {
        if summary.isPartial {
            return String(localized: "Entrenamiento parcial")
        }
        return String(localized: "Entrenamiento completado")
    }

    private var statsCard: some View {
        OLCard {
            VStack(alignment: .leading, spacing: OL.Space.l) {
                VStack(alignment: .leading, spacing: OL.Space.xs) {
                    OLLabel(String(localized: "Duración"))
                    Text(OverloadFormat.clock(summary.durationSeconds))
                        .font(.olNumber(48))
                        .foregroundStyle(OL.Palette.textPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
                HStack(alignment: .top, spacing: OL.Space.l) {
                    StatTile(title: String(localized: "Volumen"), value: settings.volumeText(summary.volumeKg), compact: true)
                    StatTile(title: String(localized: "Series efectivas"), value: "\(summary.effectiveSets)", compact: true)
                }
                HStack(alignment: .top, spacing: OL.Space.l) {
                    StatTile(title: String(localized: "Ejercicios"), value: "\(summary.exerciseCount)", compact: true)
                    StatTile(title: String(localized: "Repeticiones"), value: "\(summary.totalReps)", compact: true)
                }
            }
        }
    }

    @ViewBuilder
    private var recordsSection: some View {
        if !summary.records.isEmpty {
            VStack(alignment: .leading, spacing: OL.Space.m) {
                recordsHeader
                ForEach(Array(summary.records.enumerated()), id: \.element.id) { index, record in
                    WorkoutSummaryRecordRow(record: record, fallbackName: summary.name) {
                        sharedRecord = record
                    }
                    .scaleEffect(appeared ? 1 : 0.8)
                    .opacity(appeared ? 1 : 0)
                    .animation(.spring(response: 0.5, dampingFraction: 0.62).delay(0.35 + 0.12 * Double(index)), value: appeared)
                }
            }
        }
    }

    private var recordsHeader: some View {
        HStack(spacing: OL.Space.s) {
            Image(systemName: "trophy.fill")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(accent)
                .scaleEffect(appeared ? 1 : 0.2)
                .animation(.spring(response: 0.45, dampingFraction: 0.45).delay(0.25), value: appeared)
            Text(recordsTitle)
                .font(.olTitle)
                .foregroundStyle(OL.Palette.textPrimary)
            Spacer()
        }
    }

    private var recordsTitle: String {
        let count: Int = summary.records.count
        if count == 1 {
            return String(localized: "1 récord personal")
        }
        return String(localized: "\(count) récords personales")
    }

    @ViewBuilder
    private var musclesCard: some View {
        if !summary.muscles.isEmpty {
            OLCard {
                VStack(alignment: .leading, spacing: OL.Space.m) {
                    OLLabel(String(localized: "Músculos trabajados"))
                    MuscleMapPair(intensity: muscleIntensity)
                        .frame(height: 230)
                        .frame(maxWidth: .infinity)
                    Text(TrainRoutineText.muscles(summary.muscles, limit: 8))
                        .font(.olCaption)
                        .foregroundStyle(OL.Palette.textSecondary)
                }
            }
        }
    }

    private var muscleIntensity: [MuscleGroup: Double] {
        var result: [MuscleGroup: Double] = [:]
        for muscle in summary.muscles {
            result[muscle] = 1
        }
        return result
    }

    private var actions: some View {
        VStack(spacing: OL.Space.m) {
            PrimaryButton(title: String(localized: "Compartir tarjeta"), systemImage: "square.and.arrow.up") {
                showWorkoutShare = true
            }
            SecondaryButton(title: publishTitle, systemImage: publishIcon, action: publish)
                .disabled(didPublish)
                .opacity(didPublish ? 0.6 : 1)
            Text("La comunidad de esta versión es local: la publicación se guarda en este dispositivo.")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(OL.Palette.textTertiary)
                .multilineTextAlignment(.center)
        }
    }

    private var publishTitle: String {
        if didPublish {
            return String(localized: "Publicado en comunidad")
        }
        return String(localized: "Publicar en comunidad")
    }

    private var publishIcon: String {
        didPublish ? "checkmark" : "person.2.fill"
    }

    // MARK: Acciones

    private func animateIn() {
        guard !appeared else { return }
        withAnimation(.spring(response: 0.55, dampingFraction: 0.6)) {
            appeared = true
        }
        if !summary.records.isEmpty {
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 450_000_000)
                Haptics.celebrate()
            }
        }
    }

    private func publish() {
        guard !didPublish else { return }
        SocialService.shared.publish(summary: summary, context: context)
        didPublish = true
        Haptics.success()
    }
}

/// Fila de un récord personal con su mejora y botón para compartir.
struct WorkoutSummaryRecordRow: View {
    let record: PersonalRecord
    let fallbackName: String
    let onShare: () -> Void

    @Environment(AppSettings.self) private var settings
    @Environment(\.accent) private var accent

    var body: some View {
        HStack(spacing: OL.Space.m) {
            VStack(alignment: .leading, spacing: 3) {
                OLLabel(record.kind.name.localized)
                Text(WorkoutSummaryText.exerciseName(for: record, fallback: fallbackName))
                    .font(.olBodyStrong)
                    .foregroundStyle(OL.Palette.textPrimary)
                    .lineLimit(1)
                HStack(alignment: .firstTextBaseline, spacing: OL.Space.s) {
                    Text(WorkoutSummaryText.value(of: record, settings: settings))
                        .font(.olNumber(24))
                        .foregroundStyle(accent)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    improvementText
                }
            }
            Spacer(minLength: 0)
            Button(action: onShare) {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(OL.Palette.textPrimary)
                    .frame(width: 44, height: 44)
                    .background(OL.Palette.surfaceRaised, in: Circle())
            }
            .buttonStyle(PressScaleStyle())
            .accessibilityLabel(Text("Compartir récord"))
        }
        .padding(OL.Space.l)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(OL.Palette.surface, in: RoundedRectangle(cornerRadius: OL.Radius.card, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: OL.Radius.card, style: .continuous)
                .strokeBorder(accent.opacity(0.45), lineWidth: 1)
        )
    }

    @ViewBuilder
    private var improvementText: some View {
        if let text = WorkoutSummaryText.improvement(of: record, settings: settings) {
            Text(text)
                .font(.olNumber(13, weight: .semibold))
                .foregroundStyle(OL.Palette.positive)
                .lineLimit(1)
        }
    }
}

/// Formato de récords según su tipo.
enum WorkoutSummaryText {
    static func exerciseName(for record: PersonalRecord, fallback: String) -> String {
        guard let exerciseID = record.exerciseID else { return fallback }
        return ExerciseLibrary.shared.exercise(id: exerciseID)?.name.localized ?? exerciseID
    }

    static func value(of record: PersonalRecord, settings: AppSettings) -> String {
        switch record.kind {
        case .maxWeight, .estimatedOneRepMax:
            return settings.weightText(record.value)
        case .repsAtWeight:
            let reps = Int(record.value)
            if let weight = record.weight, weight > 0 {
                return String(localized: "\(reps) reps con \(settings.weightText(weight))")
            }
            return String(localized: "\(reps) reps")
        case .exerciseVolume, .sessionVolume:
            return settings.volumeText(record.value)
        case .weeklyFrequency:
            return String(localized: "\(Int(record.value)) por semana")
        case .totalWorkouts:
            return String(localized: "\(Int(record.value)) entrenamientos")
        }
    }

    /// "+5 kg", "+2 reps"… o `nil` si no aplica.
    static func improvement(of record: PersonalRecord, settings: AppSettings) -> String? {
        guard let delta = record.improvement, delta > 0 else { return nil }
        switch record.kind {
        case .maxWeight, .estimatedOneRepMax:
            return "+" + settings.weightText(delta)
        case .repsAtWeight:
            return "+" + String(localized: "\(Int(delta)) reps")
        case .exerciseVolume, .sessionVolume:
            return "+" + settings.volumeText(delta)
        case .weeklyFrequency, .totalWorkouts:
            return nil
        }
    }
}
