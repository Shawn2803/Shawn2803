import SwiftUI
import SwiftData
import OverloadKit

/// Detalle y editor de una rutina: nombre, semanas, descargas y días.
@MainActor
struct TrainProgramEditorView: View {
    @Bindable var program: Program

    @Environment(\.modelContext) private var context
    @Environment(\.accent) private var accent

    var body: some View {
        List {
            infoSection
            deloadSection
            daysSection
            actionsSection
        }
        .scrollContentBackground(.hidden)
        .olScreenBackground()
        .navigationTitle("Rutina")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                EditButton()
            }
        }
        .onDisappear(perform: save)
    }

    // MARK: Secciones

    private var infoSection: some View {
        Section {
            TextField("Nombre de la rutina", text: $program.name)
                .font(.olBodyStrong)
            Stepper(value: $program.weeks, in: 1...24) {
                HStack {
                    Text("Duración")
                    Spacer()
                    Text("\(program.weeks) semanas")
                        .font(.olNumber(15, weight: .semibold))
                        .foregroundStyle(OL.Palette.textSecondary)
                }
            }
            .onChange(of: program.weeks) { _, newValue in
                trimDeloads(to: newValue)
            }
        } header: {
            Text("Programa")
        }
        .listRowBackground(OL.Palette.surface)
    }

    private var deloadSection: some View {
        Section {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: OL.Space.s) {
                    ForEach(1...max(1, program.weeks), id: \.self) { week in
                        deloadChip(week)
                    }
                }
                .padding(.vertical, 2)
            }
        } header: {
            Text("Semanas de descarga")
        } footer: {
            Text("En una semana de descarga se planifica una serie menos por ejercicio.")
        }
        .listRowBackground(OL.Palette.surface)
    }

    private func deloadChip(_ week: Int) -> some View {
        let isOn: Bool = program.deloadWeeks.contains(week)
        return Button {
            toggleDeload(week)
        } label: {
            Chip(text: "S\(week)", isSelected: isOn)
        }
        .buttonStyle(PressScaleStyle())
    }

    private var daysSection: some View {
        Section {
            ForEach(program.sortedDays) { day in
                NavigationLink {
                    TrainDayEditorView(day: day)
                } label: {
                    TrainDayRow(day: day)
                }
            }
            .onMove(perform: moveDays)
            .onDelete(perform: deleteDays)
            Button(action: addDay) {
                Label("Añadir día", systemImage: "plus.circle.fill")
                    .font(.olBodyStrong)
            }
        } header: {
            Text("Días")
        }
        .listRowBackground(OL.Palette.surface)
    }

    private var actionsSection: some View {
        Section {
            if program.isActive {
                Label("Rutina activa", systemImage: "bolt.fill")
                    .foregroundStyle(accent)
            } else {
                Button(action: activate) {
                    Label("Activar rutina", systemImage: "bolt.fill")
                }
            }
            ShareLink(item: TrainRoutineExport.text(for: program)) {
                Label("Compartir rutina", systemImage: "square.and.arrow.up")
            }
        }
        .listRowBackground(OL.Palette.surface)
    }

    // MARK: Acciones

    private func save() {
        try? context.save()
    }

    private func toggleDeload(_ week: Int) {
        var weeks: [Int] = program.deloadWeeks
        if let index = weeks.firstIndex(of: week) {
            weeks.remove(at: index)
        } else {
            weeks.append(week)
        }
        program.deloadWeeks = weeks.sorted()
        Haptics.tap()
        save()
    }

    private func trimDeloads(to weeks: Int) {
        let trimmed: [Int] = program.deloadWeeks.filter { $0 <= weeks }
        if trimmed.count != program.deloadWeeks.count {
            program.deloadWeeks = trimmed
        }
    }

    private func addDay() {
        let used: Set<Int> = program.trainingWeekdays
        let weekday: Int = TrainWeekday.ordered.first { !used.contains($0) } ?? 2
        let order: Int = (program.days.map { $0.order }.max() ?? -1) + 1
        let name = String(localized: "Día \(program.days.count + 1)")
        let day = RoutineDay(name: name, weekday: weekday, order: order)
        program.days.append(day)
        save()
    }

    private func moveDays(from source: IndexSet, to destination: Int) {
        var ordered: [RoutineDay] = program.sortedDays
        ordered.move(fromOffsets: source, toOffset: destination)
        var index = 0
        for day in ordered {
            day.order = index
            index += 1
        }
        save()
    }

    private func deleteDays(at offsets: IndexSet) {
        let ordered: [RoutineDay] = program.sortedDays
        for offset in offsets where offset < ordered.count {
            let day = ordered[offset]
            program.days.removeAll { $0.id == day.id }
            context.delete(day)
        }
        var index = 0
        for day in program.sortedDays {
            day.order = index
            index += 1
        }
        save()
        refreshWidgetsIfActive()
    }

    private func activate() {
        WorkoutRepository(context: context).activate(program)
        ServiceHub.shared.refreshWidgets(context: context)
        Haptics.success()
    }

    private func refreshWidgetsIfActive() {
        if program.isActive {
            ServiceHub.shared.refreshWidgets(context: context)
        }
    }
}

/// Fila de un día dentro del editor de rutina.
struct TrainDayRow: View {
    let day: RoutineDay

    var body: some View {
        HStack(spacing: OL.Space.m) {
            Text(TrainWeekday.shortName(day.weekday))
                .font(.system(size: 11, weight: .heavy).width(.expanded))
                .foregroundStyle(OL.Palette.textSecondary)
                .frame(width: 44, height: 44)
                .background(OL.Palette.surfaceRaised, in: RoundedRectangle(cornerRadius: OL.Radius.chip, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text(day.name)
                    .font(.olBodyStrong)
                    .foregroundStyle(OL.Palette.textPrimary)
                    .lineLimit(1)
                Text("\(day.exercises.count) ejercicios · \(day.totalSets) series")
                    .font(.olCaption)
                    .foregroundStyle(OL.Palette.textSecondary)
            }
        }
    }
}
