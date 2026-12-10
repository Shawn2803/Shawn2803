import SwiftUI
import SwiftData
import OverloadKit

/// Datos del día de hoy, copiados a valores simples para no retener modelos que puedan borrarse.
struct TrainTodayInfo {
    var hasProgram: Bool = false
    var dayID: UUID?
    var isRest: Bool = false
    var completed: Bool = false
    var nextDayName: String?
    var nextDate: Date?
}

/// Pestaña "Entrenar": día de hoy, rutinas propias, plantillas y biblioteca.
@MainActor
struct TrainView: View {
    @Environment(\.modelContext) private var context
    @Environment(AppSettings.self) private var settings
    @Environment(WorkoutManager.self) private var workout
    @Environment(\.accent) private var accent
    @Query(sort: \Program.createdAt, order: .reverse) private var programs: [Program]

    @State private var today = TrainTodayInfo()
    @State private var openedProgram: Program?
    @State private var previewTemplate: RoutineTemplate?
    @State private var programToDelete: Program?
    @State private var showDeleteConfirm = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: OL.Space.l) {
                    TrainTodayCard(info: today, day: todayDay)
                    routinesSection
                    templatesSection
                    librarySection
                }
                .padding(OL.Space.l)
            }
            .olScreenBackground()
            .navigationTitle("Entrenar")
            .navigationDestination(item: $openedProgram) { program in
                TrainProgramEditorView(program: program)
            }
            .sheet(item: $previewTemplate) { template in
                TrainTemplatePreviewSheet(template: template) {
                    use(template)
                }
            }
            .confirmationDialog("¿Eliminar esta rutina?", isPresented: $showDeleteConfirm, titleVisibility: .visible) {
                Button("Eliminar rutina", role: .destructive, action: confirmDelete)
                Button("Cancelar", role: .cancel) {
                    programToDelete = nil
                }
            } message: {
                Text("Tus entrenamientos ya registrados no se borran.")
            }
            .onAppear(perform: reload)
            .onChange(of: workout.isActive) { _, _ in
                reload()
            }
            .onChange(of: programs.count) { _, _ in
                reload()
            }
        }
    }

    /// Día de hoy resuelto contra los programas vivos de la consulta.
    private var todayDay: RoutineDay? {
        guard let dayID = today.dayID else { return nil }
        guard let active = programs.first(where: { $0.isActive }) else { return nil }
        return active.days.first { $0.id == dayID }
    }

    // MARK: Secciones

    private var routinesSection: some View {
        VStack(alignment: .leading, spacing: OL.Space.m) {
            SectionHeader(title: String(localized: "Mis rutinas"), actionTitle: String(localized: "Crear rutina"), action: createProgram)
            if programs.isEmpty {
                OLCard {
                    EmptyStateView(
                        systemImage: "list.bullet.rectangle",
                        title: String(localized: "Aún no tienes rutinas"),
                        message: String(localized: "Crea la tuya o empieza con una plantilla."),
                        actionTitle: String(localized: "Crear rutina"),
                        action: createProgram
                    )
                }
            } else {
                ForEach(programs) { program in
                    programRow(program)
                }
            }
        }
    }

    private func programRow(_ program: Program) -> some View {
        TrainProgramRow(
            program: program,
            onOpen: { openedProgram = program },
            onActivate: { activate(program) },
            onDuplicate: { duplicate(program) },
            onDelete: { askDelete(program) }
        )
    }

    private var templatesSection: some View {
        VStack(alignment: .leading, spacing: OL.Space.m) {
            SectionHeader(title: String(localized: "Plantillas"))
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: OL.Space.m) {
                    ForEach(RoutineTemplates.all) { template in
                        Button {
                            Haptics.tap()
                            previewTemplate = template
                        } label: {
                            TrainTemplateCard(template: template)
                        }
                        .buttonStyle(PressScaleStyle())
                    }
                }
            }
        }
    }

    private var librarySection: some View {
        NavigationLink {
            ExerciseLibraryView()
        } label: {
            OLCard {
                HStack(spacing: OL.Space.m) {
                    Image(systemName: "books.vertical.fill")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(accent)
                        .frame(width: 44, height: 44)
                        .background(OL.Palette.surfaceRaised, in: RoundedRectangle(cornerRadius: OL.Radius.tile, style: .continuous))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Biblioteca de ejercicios")
                            .font(.olBodyStrong)
                            .foregroundStyle(OL.Palette.textPrimary)
                        Text("\(ExerciseLibrary.shared.all.count) ejercicios con técnica y músculos implicados")
                            .font(.olCaption)
                            .foregroundStyle(OL.Palette.textSecondary)
                            .multilineTextAlignment(.leading)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(OL.Palette.textTertiary)
                }
            }
        }
        .buttonStyle(PressScaleStyle())
    }

    // MARK: Acciones

    private func reload() {
        let snapshot = StatsService.snapshot(context: context)
        var info = TrainTodayInfo()
        info.hasProgram = snapshot.program != nil
        info.dayID = snapshot.todayDay?.id
        info.isRest = snapshot.todayIsRest
        info.completed = snapshot.todayCompleted
        info.nextDayName = snapshot.nextDay?.name
        info.nextDate = snapshot.nextDate
        today = info
    }

    private func activate(_ program: Program) {
        WorkoutRepository(context: context).activate(program)
        ServiceHub.shared.refreshWidgets(context: context)
        Haptics.success()
        reload()
    }

    private func duplicate(_ program: Program) {
        let name = String(localized: "\(program.name) (copia)")
        let copy = program.duplicate(named: name)
        context.insert(copy)
        try? context.save()
        Haptics.tap()
    }

    private func createProgram() {
        let number = programs.count + 1
        let program = Program(name: String(localized: "Mi rutina \(number)"))
        context.insert(program)
        try? context.save()
        openedProgram = program
    }

    private func use(_ template: RoutineTemplate) {
        let program = Program.make(from: template)
        context.insert(program)
        previewTemplate = nil
        activate(program)
    }

    private func askDelete(_ program: Program) {
        programToDelete = program
        showDeleteConfirm = true
    }

    private func confirmDelete() {
        guard let program = programToDelete else { return }
        programToDelete = nil
        let wasActive = program.isActive
        today = TrainTodayInfo()
        context.delete(program)
        try? context.save()
        if wasActive {
            ServiceHub.shared.refreshWidgets(context: context)
        }
        reload()
    }
}

// MARK: - Tarjeta de hoy

@MainActor
struct TrainTodayCard: View {
    let info: TrainTodayInfo
    let day: RoutineDay?

    @Environment(WorkoutManager.self) private var workout
    @Environment(\.accent) private var accent

    var body: some View {
        OLCard {
            VStack(alignment: .leading, spacing: OL.Space.l) {
                content
                if !workout.isActive {
                    SecondaryButton(title: String(localized: "Entrenamiento libre"), systemImage: "plus", action: startFree)
                }
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        if let session = workout.session {
            activeContent(session)
        } else if let day {
            dayContent(day)
        } else if info.isRest {
            restContent
        } else {
            noProgramContent
        }
    }

    private func activeContent(_ session: WorkoutSession) -> some View {
        VStack(alignment: .leading, spacing: OL.Space.m) {
            OLLabel(String(localized: "En curso"))
            Text(session.name)
                .font(.olDisplay(24))
                .foregroundStyle(OL.Palette.textPrimary)
            Text(session.startedAt, style: .timer)
                .font(.olNumber(34))
                .foregroundStyle(accent)
            PrimaryButton(title: String(localized: "Continuar"), systemImage: "play.fill") {
                workout.isPresentingWorkout = true
            }
        }
    }

    private func dayContent(_ day: RoutineDay) -> some View {
        VStack(alignment: .leading, spacing: OL.Space.m) {
            HStack {
                OLLabel(String(localized: "Hoy · \(TrainWeekday.name(day.weekday))"))
                Spacer()
                if info.completed {
                    Label("Completado", systemImage: "checkmark.circle.fill")
                        .font(.olCaption)
                        .foregroundStyle(OL.Palette.positive)
                }
            }
            Text(day.name)
                .font(.olDisplay(24))
                .foregroundStyle(OL.Palette.textPrimary)
            Text(TrainRoutineText.muscles(day.muscles))
                .font(.olCaption)
                .foregroundStyle(OL.Palette.textSecondary)
            HStack(spacing: OL.Space.xl) {
                StatTile(title: String(localized: "Ejercicios"), value: "\(day.exercises.count)", compact: true)
                StatTile(title: String(localized: "Series"), value: "\(day.totalSets)", compact: true)
            }
            startButton(day)
        }
    }

    @ViewBuilder
    private func startButton(_ day: RoutineDay) -> some View {
        if info.completed {
            SecondaryButton(title: String(localized: "Entrenar de nuevo"), systemImage: "arrow.clockwise") {
                workout.start(day: day)
            }
        } else {
            PrimaryButton(title: String(localized: "Empezar entrenamiento"), systemImage: "play.fill") {
                workout.start(day: day)
            }
        }
    }

    private var restContent: some View {
        VStack(alignment: .leading, spacing: OL.Space.s) {
            OLLabel(String(localized: "Hoy"))
            Text("Día de descanso")
                .font(.olDisplay(24))
                .foregroundStyle(OL.Palette.textPrimary)
            Text(nextText)
                .font(.olCaption)
                .foregroundStyle(OL.Palette.textSecondary)
        }
    }

    private var nextText: String {
        guard let name = info.nextDayName, let date = info.nextDate else {
            return String(localized: "Recuperar también es entrenar.")
        }
        let weekday = Calendar.current.component(.weekday, from: date)
        return String(localized: "Siguiente: \(name) · \(TrainWeekday.name(weekday))")
    }

    private var noProgramContent: some View {
        VStack(alignment: .leading, spacing: OL.Space.s) {
            OLLabel(String(localized: "Hoy"))
            Text(noProgramTitle)
                .font(.olDisplay(24))
                .foregroundStyle(OL.Palette.textPrimary)
            Text("Activa una rutina o usa una plantilla para ver aquí tu entrenamiento del día.")
                .font(.olCaption)
                .foregroundStyle(OL.Palette.textSecondary)
        }
    }

    private var noProgramTitle: String {
        if info.hasProgram {
            return String(localized: "Sin día planificado")
        }
        return String(localized: "Sin rutina activa")
    }

    private func startFree() {
        workout.startEmpty(name: String(localized: "Entrenamiento libre"))
    }
}
