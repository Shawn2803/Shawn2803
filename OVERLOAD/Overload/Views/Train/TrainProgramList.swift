import SwiftUI
import SwiftData
import OverloadKit

/// Fila de una rutina propia con sus acciones.
struct TrainProgramRow: View {
    let program: Program
    let onOpen: () -> Void
    let onActivate: () -> Void
    let onDuplicate: () -> Void
    let onDelete: () -> Void

    @Environment(\.accent) private var accent

    var body: some View {
        OLCard(padding: OL.Space.m) {
            HStack(spacing: OL.Space.s) {
                Button(action: onOpen) {
                    info
                }
                .buttonStyle(PressScaleStyle())
                Menu {
                    menuItems
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(OL.Palette.textSecondary)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
            }
        }
        .contextMenu {
            menuItems
        }
    }

    private var info: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: OL.Space.s) {
                Text(program.name)
                    .font(.olBodyStrong)
                    .foregroundStyle(OL.Palette.textPrimary)
                    .lineLimit(1)
                if program.isActive {
                    activeBadge
                }
            }
            Text(subtitle)
                .font(.olCaption)
                .foregroundStyle(OL.Palette.textSecondary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .contentShape(Rectangle())
    }

    private var activeBadge: some View {
        Text("ACTIVA")
            .font(.system(size: 10, weight: .heavy).width(.expanded))
            .foregroundStyle(OL.Palette.onAccent)
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(accent, in: Capsule())
    }

    private var subtitle: String {
        let dayCount = program.days.count
        var text = String(localized: "\(dayCount) días · \(program.weeks) semanas")
        if let week = program.currentWeek(), program.isActive {
            text += " · " + String(localized: "semana \(week)")
        }
        return text
    }

    @ViewBuilder
    private var menuItems: some View {
        Button(action: onOpen) {
            Label("Editar", systemImage: "pencil")
        }
        if !program.isActive {
            Button(action: onActivate) {
                Label("Activar", systemImage: "bolt.fill")
            }
        }
        Button(action: onDuplicate) {
            Label("Duplicar", systemImage: "plus.square.on.square")
        }
        ShareLink(item: TrainRoutineExport.text(for: program)) {
            Label("Compartir", systemImage: "square.and.arrow.up")
        }
        Button(role: .destructive, action: onDelete) {
            Label("Eliminar", systemImage: "trash")
        }
    }
}

/// Tarjeta de plantilla predefinida.
struct TrainTemplateCard: View {
    let template: RoutineTemplate

    @Environment(\.accent) private var accent

    var body: some View {
        VStack(alignment: .leading, spacing: OL.Space.m) {
            Text(template.name.localized)
                .font(.olBodyStrong)
                .foregroundStyle(OL.Palette.textPrimary)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
            Text(template.summary.localized)
                .font(.olCaption)
                .foregroundStyle(OL.Palette.textSecondary)
                .lineLimit(3)
                .multilineTextAlignment(.leading)
            Spacer(minLength: 0)
            HStack(alignment: .firstTextBaseline, spacing: OL.Space.l) {
                metric(value: "\(template.daysPerWeek)", label: String(localized: "Días/sem"))
                metric(value: "\(template.weeks)", label: String(localized: "Semanas"))
                metric(value: deloadText, label: String(localized: "Descarga"))
            }
        }
        .padding(OL.Space.l)
        .frame(width: 250, height: 190, alignment: .topLeading)
        .background(OL.Palette.surface, in: RoundedRectangle(cornerRadius: OL.Radius.card, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: OL.Radius.card, style: .continuous)
                .strokeBorder(OL.Palette.stroke.opacity(0.6), lineWidth: 1)
        )
    }

    private var deloadText: String {
        if template.deloadWeeks.isEmpty {
            return "—"
        }
        return template.deloadWeeks.map { "S\($0)" }.joined(separator: " ")
    }

    private func metric(value: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value)
                .font(.olNumber(20))
                .foregroundStyle(accent)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            OLLabel(label)
        }
    }
}

/// Vista previa de una plantilla antes de usarla.
struct TrainTemplatePreviewSheet: View {
    let template: RoutineTemplate
    let onUse: () -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: OL.Space.l) {
                    header
                    ForEach(template.days, id: \.self) { day in
                        TrainTemplateDayCard(day: day)
                    }
                }
                .padding(OL.Space.l)
            }
            .olScreenBackground()
            .safeAreaInset(edge: .bottom) {
                PrimaryButton(title: String(localized: "Usar esta rutina"), systemImage: "bolt.fill", action: onUse)
                    .padding(OL.Space.l)
                    .background(OL.Palette.background)
            }
            .navigationTitle("Plantilla")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cerrar") {
                        dismiss()
                    }
                }
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: OL.Space.s) {
            Text(template.name.localized)
                .font(.olDisplay(24))
                .foregroundStyle(OL.Palette.textPrimary)
            Text(template.summary.localized)
                .font(.olBody)
                .foregroundStyle(OL.Palette.textSecondary)
            Text(metaText)
                .font(.olCaption)
                .foregroundStyle(OL.Palette.textSecondary)
        }
    }

    private var metaText: String {
        var text = String(localized: "\(template.daysPerWeek) días por semana · \(template.weeks) semanas")
        if !template.deloadWeeks.isEmpty {
            let weeks = template.deloadWeeks.map { "\($0)" }.joined(separator: ", ")
            text += " · " + String(localized: "descarga en semana \(weeks)")
        }
        return text
    }
}

struct TrainTemplateDayCard: View {
    let day: RoutineTemplate.Day

    var body: some View {
        OLCard {
            VStack(alignment: .leading, spacing: OL.Space.m) {
                VStack(alignment: .leading, spacing: 2) {
                    OLLabel(TrainWeekday.name(day.weekday))
                    Text(day.name.localized)
                        .font(.olBodyStrong)
                        .foregroundStyle(OL.Palette.textPrimary)
                }
                ForEach(Array(day.items.enumerated()), id: \.offset) { _, item in
                    itemRow(item)
                }
            }
        }
    }

    private func itemRow(_ item: RoutineTemplate.Item) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: OL.Space.s) {
            Text(TrainRoutineText.exerciseName(item.exerciseID))
                .font(.olBody)
                .foregroundStyle(OL.Palette.textPrimary)
            Spacer(minLength: OL.Space.s)
            Text("\(item.sets) × \(TrainFormat.repRange(item.repMin, item.repMax))")
                .font(.olNumber(15, weight: .semibold))
                .foregroundStyle(OL.Palette.textSecondary)
        }
    }
}
