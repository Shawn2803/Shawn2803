import SwiftUI
import SwiftData
import OverloadKit

/// Filtros de la biblioteca de ejercicios.
struct ExerciseBrowserFilter: Equatable {
    var muscle: MuscleGroup?
    var equipment: Equipment?
    /// `true` = compuestos, `false` = aislamiento, `nil` = todos.
    var compound: Bool?
    var difficulty: Difficulty?

    var isActive: Bool {
        muscle != nil || equipment != nil || compound != nil || difficulty != nil
    }

    func matches(_ exercise: ExerciseDefinition) -> Bool {
        if let muscle, exercise.primary != muscle && !exercise.secondary.contains(muscle) {
            return false
        }
        if let equipment, exercise.equipment != equipment {
            return false
        }
        if let compound, exercise.isCompound != compound {
            return false
        }
        if let difficulty, exercise.difficulty != difficulty {
            return false
        }
        return true
    }
}

struct ExerciseBrowserGroup: Identifiable {
    let muscle: MuscleGroup
    let items: [ExerciseDefinition]

    var id: String { muscle.rawValue }
}

/// Biblioteca de ejercicios (se muestra dentro de un `NavigationStack` existente).
struct ExerciseLibraryView: View {
    @State private var showEditor = false
    @State private var reloadToken = 0

    var body: some View {
        ExerciseBrowserView(reloadToken: reloadToken, onPick: nil)
            .navigationTitle("Biblioteca")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showEditor = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel(Text("Crear ejercicio"))
                }
            }
            .sheet(isPresented: $showEditor) {
                ExerciseCustomEditorView { _ in
                    reloadToken += 1
                }
            }
    }
}

/// Selector de ejercicio en una hoja con su propia navegación.
struct ExercisePickerView: View {
    let onPick: (ExerciseDefinition) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var showEditor = false
    @State private var reloadToken = 0

    init(onPick: @escaping (ExerciseDefinition) -> Void) {
        self.onPick = onPick
    }

    var body: some View {
        NavigationStack {
            ExerciseBrowserView(reloadToken: reloadToken, onPick: pick)
                .navigationTitle("Añadir ejercicio")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Cancelar") {
                            dismiss()
                        }
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            showEditor = true
                        } label: {
                            Image(systemName: "plus")
                        }
                        .accessibilityLabel(Text("Crear ejercicio"))
                    }
                }
                .sheet(isPresented: $showEditor) {
                    ExerciseCustomEditorView { _ in
                        reloadToken += 1
                    }
                }
        }
    }

    private func pick(_ exercise: ExerciseDefinition) {
        Haptics.tap()
        onPick(exercise)
        dismiss()
    }
}

/// Lista con búsqueda y filtros, compartida por la biblioteca y el selector.
struct ExerciseBrowserView: View {
    /// Cambia cuando se crea un ejercicio personalizado, para recalcular la lista.
    let reloadToken: Int
    let onPick: ((ExerciseDefinition) -> Void)?

    @State private var query = ""
    @State private var filter = ExerciseBrowserFilter()
    @State private var detailExercise: ExerciseDefinition?

    var body: some View {
        let groups: [ExerciseBrowserGroup] = makeGroups()
        List {
            Section {
                ExerciseFilterBar(filter: $filter)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
            }
            if groups.isEmpty {
                emptySection
            }
            ForEach(groups) { group in
                groupSection(group)
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .olScreenBackground()
        .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: Text("Buscar ejercicio"))
        .sheet(item: $detailExercise) { exercise in
            ExerciseBrowserDetailSheet(exercise: exercise)
        }
    }

    private func makeGroups() -> [ExerciseBrowserGroup] {
        let matches: [ExerciseDefinition] = ExerciseLibrary.shared.search(query).filter { filter.matches($0) }
        var buckets: [MuscleGroup: [ExerciseDefinition]] = [:]
        for exercise in matches {
            buckets[exercise.primary, default: []].append(exercise)
        }
        var result: [ExerciseBrowserGroup] = []
        for muscle in MuscleGroup.allCases {
            guard let items = buckets[muscle], !items.isEmpty else { continue }
            let sorted: [ExerciseDefinition] = items.sorted { $0.name.localized < $1.name.localized }
            result.append(ExerciseBrowserGroup(muscle: muscle, items: sorted))
        }
        return result
    }

    private var emptySection: some View {
        Section {
            EmptyStateView(
                systemImage: "magnifyingglass",
                title: String(localized: "Sin resultados"),
                message: String(localized: "Prueba con otro nombre o quita algún filtro. También puedes crear tu propio ejercicio con +.")
            )
            .listRowBackground(Color.clear)
        }
    }

    private func groupSection(_ group: ExerciseBrowserGroup) -> some View {
        Section {
            ForEach(group.items) { exercise in
                row(exercise)
            }
        } header: {
            Text("\(group.muscle.name.localized) · \(group.items.count)")
        }
        .listRowBackground(OL.Palette.surface)
    }

    @ViewBuilder
    private func row(_ exercise: ExerciseDefinition) -> some View {
        if let onPick {
            Button {
                onPick(exercise)
            } label: {
                ExerciseBrowserRow(exercise: exercise, showsAdd: true)
            }
            .buttonStyle(PressScaleStyle())
            .swipeActions(edge: .trailing) {
                Button {
                    detailExercise = exercise
                } label: {
                    Label("Detalles", systemImage: "info.circle")
                }
            }
        } else {
            NavigationLink {
                ExerciseDetailView(exercise: exercise)
            } label: {
                ExerciseBrowserRow(exercise: exercise, showsAdd: false)
            }
        }
    }
}

/// Ficha de ejercicio abierta desde el selector.
struct ExerciseBrowserDetailSheet: View {
    let exercise: ExerciseDefinition

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ExerciseDetailView(exercise: exercise)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Cerrar") {
                            dismiss()
                        }
                    }
                }
        }
    }
}

struct ExerciseBrowserRow: View {
    let exercise: ExerciseDefinition
    let showsAdd: Bool

    @Environment(\.accent) private var accent

    var body: some View {
        HStack(spacing: OL.Space.m) {
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(exercise.name.localized)
                        .font(.olBodyStrong)
                        .foregroundStyle(OL.Palette.textPrimary)
                        .multilineTextAlignment(.leading)
                    if exercise.isCustom {
                        customBadge
                    }
                }
                Text(subtitle)
                    .font(.olCaption)
                    .foregroundStyle(OL.Palette.textSecondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
            if showsAdd {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(accent)
            }
        }
        .frame(minHeight: 44)
        .contentShape(Rectangle())
    }

    private var customBadge: some View {
        Text("PROPIO")
            .font(.system(size: 9, weight: .heavy).width(.expanded))
            .foregroundStyle(accent)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(accent.opacity(0.14), in: Capsule())
    }

    private var subtitle: String {
        var parts: [String] = [exercise.equipment.name.localized]
        if exercise.isCompound {
            parts.append(String(localized: "Compuesto"))
        } else {
            parts.append(String(localized: "Aislamiento"))
        }
        if !exercise.secondary.isEmpty {
            let names = exercise.secondary.prefix(2).map { $0.name.localized }.joined(separator: ", ")
            parts.append(names)
        }
        return parts.joined(separator: " · ")
    }
}

// MARK: - Filtros

/// Chips de filtro: músculo, equipamiento, tipo y dificultad.
struct ExerciseFilterBar: View {
    @Binding var filter: ExerciseBrowserFilter

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: OL.Space.s) {
                if filter.isActive {
                    clearButton
                }
                muscleMenu
                equipmentMenu
                kindMenu
                difficultyMenu
            }
            .padding(.horizontal, 2)
            .padding(.vertical, 4)
        }
    }

    private var clearButton: some View {
        Button {
            filter = ExerciseBrowserFilter()
            Haptics.tap()
        } label: {
            Image(systemName: "xmark")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(OL.Palette.textPrimary)
                .frame(width: 32, height: 32)
                .background(OL.Palette.surfaceRaised, in: Circle())
        }
        .buttonStyle(PressScaleStyle())
        .accessibilityLabel(Text("Quitar filtros"))
    }

    private var muscleMenu: some View {
        Menu {
            Picker("Músculo", selection: $filter.muscle) {
                Text("Todos los músculos").tag(MuscleGroup?.none)
                ForEach(MuscleGroup.allCases) { muscle in
                    Text(muscle.name.localized).tag(MuscleGroup?.some(muscle))
                }
            }
        } label: {
            chipLabel(filter.muscle?.name.localized ?? String(localized: "Músculo"), isSelected: filter.muscle != nil)
        }
    }

    private var equipmentMenu: some View {
        Menu {
            Picker("Equipamiento", selection: $filter.equipment) {
                Text("Todo el equipamiento").tag(Equipment?.none)
                ForEach(Equipment.allCases) { equipment in
                    Text(equipment.name.localized).tag(Equipment?.some(equipment))
                }
            }
        } label: {
            chipLabel(filter.equipment?.name.localized ?? String(localized: "Equipamiento"), isSelected: filter.equipment != nil)
        }
    }

    private var kindTitle: String {
        guard let compound = filter.compound else { return String(localized: "Tipo") }
        if compound {
            return String(localized: "Compuesto")
        }
        return String(localized: "Aislamiento")
    }

    private var kindMenu: some View {
        Menu {
            Picker("Tipo", selection: $filter.compound) {
                Text("Todos los tipos").tag(Bool?.none)
                Text("Compuesto").tag(Bool?.some(true))
                Text("Aislamiento").tag(Bool?.some(false))
            }
        } label: {
            chipLabel(kindTitle, isSelected: filter.compound != nil)
        }
    }

    private var difficultyMenu: some View {
        Menu {
            Picker("Dificultad", selection: $filter.difficulty) {
                Text("Cualquier dificultad").tag(Difficulty?.none)
                ForEach(Difficulty.allCases) { difficulty in
                    Text(difficulty.name.localized).tag(Difficulty?.some(difficulty))
                }
            }
        } label: {
            chipLabel(filter.difficulty?.name.localized ?? String(localized: "Dificultad"), isSelected: filter.difficulty != nil)
        }
    }

    private func chipLabel(_ text: String, isSelected: Bool) -> some View {
        HStack(spacing: 4) {
            Chip(text: text, isSelected: isSelected)
            Image(systemName: "chevron.down")
                .font(.system(size: 9, weight: .bold))
                .foregroundStyle(OL.Palette.textTertiary)
        }
        .frame(minHeight: 36)
    }
}
