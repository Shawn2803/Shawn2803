import SwiftUI
import SwiftData
import OverloadKit

/// Plantillas de desafío.
enum ChallengePreset: String, CaseIterable, Identifiable {
    case consistency60, workouts100, workouts200Year, hypertrophy12
    case benchPress, squat, volume, custom

    var id: String { rawValue }

    var title: String {
        switch self {
        case .consistency60: return String(localized: "60 días de constancia")
        case .workouts100: return String(localized: "100 entrenamientos")
        case .workouts200Year: return String(localized: "200 entrenamientos en un año")
        case .hypertrophy12: return String(localized: "12 semanas de hipertrofia")
        case .benchPress: return String(localized: "Mejorar el press banca")
        case .squat: return String(localized: "Aumentar la fuerza en sentadilla")
        case .volume: return String(localized: "Volumen objetivo")
        case .custom: return String(localized: "Personalizado")
        }
    }

    var kind: ChallengeKind {
        switch self {
        case .consistency60: return .consistencyDays
        case .workouts100, .workouts200Year: return .workoutCount
        case .hypertrophy12: return .programWeeks
        case .benchPress, .squat: return .exerciseStrength
        case .volume: return .totalVolume
        case .custom: return .consistencyDays
        }
    }

    /// Objetivo por defecto (unidades del tipo); `nil` = lo introduce el usuario.
    var defaultTarget: Double? {
        switch self {
        case .consistency60: return 60
        case .workouts100: return 100
        case .workouts200Year: return 200
        case .hypertrophy12: return 12
        case .benchPress, .squat, .volume, .custom: return nil
        }
    }

    var exerciseID: String? {
        switch self {
        case .benchPress: return "barbell_bench_press"
        case .squat: return "back_squat"
        default: return nil
        }
    }
}

enum ChallengeFormat {
    static func targetLabel(kind: ChallengeKind, unit: WeightUnit) -> String {
        switch kind {
        case .consistencyDays: return String(localized: "Días objetivo")
        case .workoutCount: return String(localized: "Entrenamientos objetivo")
        case .programWeeks: return String(localized: "Semanas objetivo")
        case .exerciseStrength: return String(localized: "1RM estimado objetivo") + " (\(unit.symbol))"
        case .totalVolume: return String(localized: "Volumen objetivo") + " (\(unit.symbol))"
        }
    }

    static func isMass(_ kind: ChallengeKind) -> Bool {
        kind == .exerciseStrength || kind == .totalVolume
    }

    /// Cuadrícula de constancia del desafío: desde su inicio hasta completar los días objetivo.
    static func grid(for challenge: Challenge, snapshot: TrainingSnapshot) -> [CalendarDay] {
        let calendar: Calendar = snapshot.calendar
        let start: Date = calendar.startOfDay(for: challenge.startDate)
        let today: Date = calendar.startOfDay(for: snapshot.now)
        let total: Int = max(1, Int(challenge.target.rounded()))
        let elapsedRaw: Int = (calendar.dateComponents([.day], from: start, to: today).day ?? 0) + 1
        let elapsed: Int = min(total, max(0, elapsedRaw))
        var days: [CalendarDay] = []
        var offset: Int = 0
        while offset < total {
            if let date = calendar.date(byAdding: .day, value: offset, to: start) {
                if offset < elapsed {
                    let status: DayStatus = ConsistencyCalendar.status(
                        for: date, completed: snapshot.completedDays, partial: snapshot.partialDays,
                        trainingWeekdays: snapshot.program?.trainingWeekdays, trackingStart: challenge.startDate,
                        today: snapshot.now, calendar: calendar
                    )
                    days.append(CalendarDay(date: date, status: status))
                } else {
                    days.append(CalendarDay(date: date, status: .future))
                }
            }
            offset += 1
        }
        return days
    }
}

/// Datos de un desafío copiados por valor para la interfaz.
struct ChallengeItem: Identifiable {
    let id: UUID
    let title: String
    let kind: ChallengeKind
    let kindName: String
    let exerciseName: String?
    let startDate: Date
    let endDate: Date?
    let completedAt: Date?
    let progress: ChallengeProgress
}

/// Tarjeta de constancia que se va a compartir.
struct ChallengeShareItem: Identifiable {
    let id: UUID
    let days: [CalendarDay]
    let current: Int
    let target: Int
    let title: String
}

/// Desafíos: objetivos de constancia, fuerza y volumen.
struct ChallengesView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.accent) private var accent
    @Query(sort: \Challenge.startDate, order: .reverse) private var challenges: [Challenge]

    @State private var snapshot: TrainingSnapshot?
    @State private var items: [ChallengeItem] = []
    @State private var showCreate: Bool = false
    @State private var shareItem: ChallengeShareItem?
    @State private var deleteID: UUID?
    @State private var showDeleteConfirm: Bool = false

    var body: some View {
        ScrollView {
            VStack(spacing: OL.Space.l) {
                PrimaryButton(title: String(localized: "Nuevo desafío"), systemImage: "plus") {
                    showCreate = true
                }
                list
            }
            .padding(OL.Space.l)
        }
        .olScreenBackground()
        .navigationTitle("Desafíos")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: reload)
        .onChange(of: challenges.count) { _, _ in
            reload()
        }
        .sheet(isPresented: $showCreate) {
            ChallengeCreateView(trainedExerciseIDs: snapshot?.trainedExerciseIDs ?? [])
        }
        .sheet(item: $shareItem) { (item: ChallengeShareItem) in
            ShareCardComposerView(content: .consistency(days: item.days, current: item.current,
                                                        target: item.target, title: item.title))
        }
        .confirmationDialog("¿Eliminar este desafío?", isPresented: $showDeleteConfirm, titleVisibility: .visible) {
            Button("Eliminar", role: .destructive) { deleteSelected() }
            Button("Cancelar", role: .cancel) {}
        }
    }

    @ViewBuilder
    private var list: some View {
        if items.isEmpty {
            OLCard {
                EmptyStateView(
                    systemImage: "flag.checkered",
                    title: String(localized: "Sin desafíos"),
                    message: String(localized: "Crea un objetivo de constancia, fuerza o volumen. El progreso se calcula con tus entrenamientos reales.")
                )
            }
        } else {
            ForEach(items) { (item: ChallengeItem) in
                ChallengeCard(item: item, onShare: share, onDelete: askDelete)
            }
        }
    }

    private func reload() {
        let fresh: TrainingSnapshot = StatsService.snapshot(context: context)
        snapshot = fresh
        var result: [ChallengeItem] = []
        var changed: Bool = false
        for challenge in challenges {
            let progress: ChallengeProgress = StatsService.progress(for: challenge, snapshot: fresh)
            if progress.isComplete && challenge.completedAt == nil {
                challenge.completedAt = fresh.now
                changed = true
            }
            var exerciseName: String?
            if let exerciseID = challenge.exerciseID {
                exerciseName = ExerciseLibrary.shared.exercise(id: exerciseID)?.name.localized ?? exerciseID
            }
            result.append(ChallengeItem(
                id: challenge.id, title: challenge.title, kind: challenge.kind,
                kindName: challenge.kind.name.localized, exerciseName: exerciseName,
                startDate: challenge.startDate, endDate: challenge.endDate,
                completedAt: challenge.completedAt, progress: progress
            ))
        }
        if changed {
            try? context.save()
            Haptics.celebrate()
        }
        items = result
    }

    private func share(_ item: ChallengeItem) {
        guard let snapshot else { return }
        guard let challenge = challenges.first(where: { $0.id == item.id }) else { return }
        let days: [CalendarDay] = ChallengeFormat.grid(for: challenge, snapshot: snapshot)
        shareItem = ChallengeShareItem(id: item.id, days: days, current: Int(item.progress.current),
                                       target: Int(item.progress.target), title: item.title)
    }

    private func askDelete(_ item: ChallengeItem) {
        deleteID = item.id
        showDeleteConfirm = true
    }

    private func deleteSelected() {
        guard let deleteID else { return }
        items.removeAll { $0.id == deleteID }
        for challenge in challenges where challenge.id == deleteID {
            context.delete(challenge)
        }
        try? context.save()
        self.deleteID = nil
    }
}

struct ChallengeCard: View {
    let item: ChallengeItem
    let onShare: (ChallengeItem) -> Void
    let onDelete: (ChallengeItem) -> Void

    @Environment(\.accent) private var accent

    var body: some View {
        OLCard {
            VStack(alignment: .leading, spacing: OL.Space.m) {
                HStack(alignment: .center, spacing: OL.Space.l) {
                    ring
                    info
                }
                ProgressBar(progress: item.progress.fraction, height: 6)
                actions
            }
        }
    }

    private var ring: some View {
        ZStack {
            ProgressRing(progress: item.progress.fraction, lineWidth: 7)
            Text(ProgressFormat.percent(item.progress.fraction))
                .font(.olNumber(14))
                .foregroundStyle(OL.Palette.textPrimary)
        }
        .frame(width: 68, height: 68)
    }

    private var info: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(item.title)
                .font(.olBodyStrong)
                .foregroundStyle(OL.Palette.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
            Text(subtitle)
                .font(.olCaption)
                .foregroundStyle(OL.Palette.textSecondary)
            Text(item.progress.caption)
                .font(.olNumber(16, weight: .semibold))
                .foregroundStyle(OL.Palette.textPrimary)
            statusLine
        }
    }

    private var subtitle: String {
        var parts: [String] = [item.kindName]
        if let exerciseName = item.exerciseName { parts.append(exerciseName) }
        parts.append(String(localized: "Desde") + " " + ProgressFormat.day(item.startDate))
        return parts.joined(separator: " · ")
    }

    @ViewBuilder
    private var statusLine: some View {
        if let completedAt = item.completedAt {
            Label {
                Text("Completado el \(ProgressFormat.day(completedAt))")
            } icon: {
                Image(systemName: "checkmark.seal.fill")
            }
            .font(.olCaption)
            .foregroundStyle(OL.Palette.positive)
        } else if let endDate = item.endDate {
            Text("Fecha límite: \(ProgressFormat.day(endDate))")
                .font(.olCaption)
                .foregroundStyle(endDate < Date() ? OL.Palette.warning : OL.Palette.textSecondary)
        }
    }

    private var actions: some View {
        HStack(spacing: OL.Space.m) {
            if item.kind == .consistencyDays {
                Button {
                    onShare(item)
                } label: {
                    Label("Compartir", systemImage: "square.and.arrow.up")
                        .font(.olCaption)
                        .foregroundStyle(accent)
                }
            }
            Spacer(minLength: OL.Space.s)
            Button {
                onDelete(item)
            } label: {
                Label("Eliminar", systemImage: "trash")
                    .font(.olCaption)
                    .foregroundStyle(OL.Palette.negative)
            }
        }
    }
}

// MARK: - Creación

struct ChallengeCreateView: View {
    let trainedExerciseIDs: [String]

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(AppSettings.self) private var settings

    @State private var presetIndex: Int = 0
    @State private var customKindIndex: Int = 0
    @State private var title: String = ChallengePreset.consistency60.title
    @State private var targetText: String = "60"
    @State private var exerciseID: String?
    @State private var errorMessage: String?

    init(trainedExerciseIDs: [String]) {
        self.trainedExerciseIDs = trainedExerciseIDs
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: OL.Space.l) {
                    presetCard
                    detailCard
                    PrimaryButton(title: String(localized: "Crear desafío"), systemImage: "flag.fill") {
                        create()
                    }
                }
                .padding(OL.Space.l)
            }
            .olScreenBackground()
            .navigationTitle("Nuevo desafío")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
            }
            .onChange(of: presetIndex) { _, _ in
                applyPreset()
            }
            .onChange(of: customKindIndex) { _, _ in
                errorMessage = nil
            }
        }
    }

    private var preset: ChallengePreset {
        let all: [ChallengePreset] = ChallengePreset.allCases
        return all[min(max(0, presetIndex), all.count - 1)]
    }

    private var kind: ChallengeKind {
        if preset == .custom {
            let all: [ChallengeKind] = ChallengeKind.allCases
            return all[min(max(0, customKindIndex), all.count - 1)]
        }
        return preset.kind
    }

    private var presetCard: some View {
        OLCard {
            VStack(alignment: .leading, spacing: OL.Space.m) {
                OLLabel(String(localized: "Plantilla"))
                ForEach(0..<ChallengePreset.allCases.count, id: \.self) { (index: Int) in
                    Button {
                        Haptics.tap()
                        presetIndex = index
                    } label: {
                        ChallengePresetRow(title: ChallengePreset.allCases[index].title, isSelected: index == presetIndex)
                    }
                    .buttonStyle(PressScaleStyle())
                }
            }
        }
    }

    private var detailCard: some View {
        OLCard {
            VStack(alignment: .leading, spacing: OL.Space.m) {
                if preset == .custom {
                    OLLabel(String(localized: "Tipo"))
                    ProgressChipRow(titles: ChallengeKind.allCases.map { $0.name.localized }, selection: $customKindIndex)
                }
                OLLabel(String(localized: "Título"))
                TextField("Título del desafío", text: $title)
                    .font(.olBody)
                    .padding(OL.Space.m)
                    .background(OL.Palette.surfaceRaised, in: RoundedRectangle(cornerRadius: OL.Radius.tile, style: .continuous))
                OLLabel(ChallengeFormat.targetLabel(kind: kind, unit: settings.unit))
                TextField("Objetivo", text: $targetText)
                    .keyboardType(.decimalPad)
                    .font(.olNumber(18, weight: .semibold))
                    .padding(OL.Space.m)
                    .background(OL.Palette.surfaceRaised, in: RoundedRectangle(cornerRadius: OL.Radius.tile, style: .continuous))
                exerciseSection
                ProgressFootnote(text: kindNote)
                if let errorMessage {
                    Text(errorMessage)
                        .font(.olCaption)
                        .foregroundStyle(OL.Palette.negative)
                }
            }
        }
    }

    @ViewBuilder
    private var exerciseSection: some View {
        if kind == .exerciseStrength {
            OLLabel(String(localized: "Ejercicio"))
            Menu {
                ForEach(exerciseOptions, id: \.self) { (id: String) in
                    Button(exerciseName(id)) {
                        exerciseID = id
                    }
                }
            } label: {
                BodyMenuLabel(text: exerciseID.map { exerciseName($0) } ?? String(localized: "Elegir ejercicio"))
            }
        }
    }

    private var exerciseOptions: [String] {
        var options: [String] = ["barbell_bench_press", "back_squat"]
        for id in trainedExerciseIDs where !options.contains(id) {
            options.append(id)
        }
        return options
    }

    private func exerciseName(_ id: String) -> String {
        ExerciseLibrary.shared.exercise(id: id)?.name.localized ?? id
    }

    private var kindNote: String {
        switch kind {
        case .consistencyDays:
            return String(localized: "Cuenta los días transcurridos sin entrenamientos planificados omitidos. Los descansos programados no penalizan.")
        case .workoutCount:
            return String(localized: "Cuenta los entrenamientos finalizados desde hoy.")
        case .programWeeks:
            return String(localized: "Cuenta las semanas transcurridas desde hoy.")
        case .exerciseStrength:
            return String(localized: "Se compara con tu mejor 1RM estimado del ejercicio. Es una estimación, no una medición.")
        case .totalVolume:
            return String(localized: "Suma el volumen externo de todos tus entrenamientos desde hoy.")
        }
    }

    private func applyPreset() {
        let current: ChallengePreset = preset
        errorMessage = nil
        title = current == .custom ? "" : current.title
        if let target = current.defaultTarget {
            targetText = OverloadFormat.number(target, maxDecimals: 0)
        } else {
            targetText = ""
        }
        exerciseID = current.exerciseID
    }

    private func create() {
        let currentKind: ChallengeKind = kind
        let trimmedTitle: String = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else {
            errorMessage = String(localized: "Escribe un título.")
            return
        }
        guard let entered = ProgressFormat.parseDecimal(targetText), entered > 0 else {
            errorMessage = String(localized: "Introduce un objetivo mayor que cero (se admite coma o punto).")
            return
        }
        if currentKind == .exerciseStrength && exerciseID == nil {
            errorMessage = String(localized: "Elige un ejercicio.")
            return
        }
        let target: Double = ChallengeFormat.isMass(currentKind) ? settings.unit.toKilograms(entered) : entered.rounded()
        guard target > 0 else {
            errorMessage = String(localized: "Introduce un objetivo mayor que cero (se admite coma o punto).")
            return
        }
        let start: Date = Date()
        let challenge = Challenge(
            title: trimmedTitle,
            kind: currentKind,
            target: target,
            exerciseID: currentKind == .exerciseStrength ? exerciseID : nil,
            startDate: start,
            endDate: endDate(kind: currentKind, target: target, start: start)
        )
        context.insert(challenge)
        try? context.save()
        Haptics.success()
        dismiss()
    }

    private func endDate(kind: ChallengeKind, target: Double, start: Date) -> Date? {
        let calendar: Calendar = .current
        if preset == .workouts200Year {
            return calendar.date(byAdding: .year, value: 1, to: start)
        }
        switch kind {
        case .consistencyDays:
            return calendar.date(byAdding: .day, value: Int(target), to: start)
        case .programWeeks:
            return calendar.date(byAdding: .day, value: Int(target) * 7, to: start)
        case .workoutCount, .exerciseStrength, .totalVolume:
            return nil
        }
    }
}

struct ChallengePresetRow: View {
    let title: String
    let isSelected: Bool

    @Environment(\.accent) private var accent

    var body: some View {
        HStack(spacing: OL.Space.m) {
            Image(systemName: isSelected ? "largecircle.fill.circle" : "circle")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(isSelected ? accent : OL.Palette.textTertiary)
            Text(title)
                .font(isSelected ? .olBodyStrong : .olBody)
                .foregroundStyle(OL.Palette.textPrimary)
            Spacer(minLength: 0)
        }
        .contentShape(Rectangle())
    }
}
