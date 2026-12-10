import SwiftUI
import SwiftData
import OverloadKit

/// Calendario de constancia: cada cuadro es un día.
struct ConsistencyCalendarScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(AppSettings.self) private var settings
    @Environment(\.accent) private var accent

    @State private var snapshot: TrainingSnapshot?
    @State private var rangeIndex: Int = 2
    @State private var grid: [CalendarDay] = []
    @State private var selectedDay: CalendarDay?
    @State private var showShare: Bool = false

    private let dayOptions: [Int] = [30, 60, 90, 180, 365]

    var body: some View {
        ScrollView {
            VStack(spacing: OL.Space.l) {
                ProgressChipRow(titles: optionTitles, selection: $rangeIndex)
                headlineCard
                gridCard
                dayCard
            }
            .padding(OL.Space.l)
        }
        .olScreenBackground()
        .navigationTitle("Constancia")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showShare = true
                } label: {
                    Image(systemName: "square.and.arrow.up")
                }
                .disabled(grid.isEmpty)
                .accessibilityLabel(Text("Compartir"))
            }
        }
        .onAppear(perform: reload)
        .onChange(of: rangeIndex) { _, _ in
            rebuildGrid()
        }
        .sheet(isPresented: $showShare) {
            ShareCardComposerView(content: shareContent)
        }
    }

    private var days: Int {
        let safeIndex: Int = min(max(0, rangeIndex), dayOptions.count - 1)
        return dayOptions[safeIndex]
    }

    private var optionTitles: [String] {
        dayOptions.map { (value: Int) -> String in String(localized: "\(value) días") }
    }

    private var trainedDays: Int {
        grid.filter { $0.status == .completed || $0.status == .partial }.count
    }

    private var workoutsInPeriod: Int {
        guard let snapshot, let first = grid.first else { return 0 }
        return snapshot.sessions.filter { $0.date >= first.date }.count
    }

    private var shareContent: ShareCardContent {
        let title: String = String(localized: "Constancia · \(days) días")
        return .consistency(days: grid, current: trainedDays, target: days, title: title)
    }

    private var headlineCard: some View {
        let adherence: Double = ConsistencyCalendar.adherence(grid)
        let streak: Int = snapshot?.streak ?? 0
        return OLCard {
            VStack(alignment: .leading, spacing: OL.Space.m) {
                HStack(alignment: .top, spacing: OL.Space.m) {
                    StatTile(title: String(localized: "Racha actual"), value: "\(streak)", unit: nil, change: nil, compact: false)
                    StatTile(title: String(localized: "Entrenamientos"), value: "\(workoutsInPeriod)", unit: nil, change: nil, compact: false)
                    StatTile(title: String(localized: "Adherencia"), value: ProgressFormat.percent(adherence), unit: nil, change: nil, compact: false)
                }
                ProgressFootnote(text: String(localized: "Los descansos programados nunca penalizan: ni rompen tu racha ni bajan tu adherencia. Solo cuentan los entrenamientos planificados que se omiten."))
            }
        }
    }

    private var gridCard: some View {
        OLCard {
            VStack(alignment: .leading, spacing: OL.Space.m) {
                ConsistencyGridView(days: grid, rows: 7, spacing: 3, cornerRatio: 0.28, onSelect: selectDay)
                    .frame(maxHeight: 220)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                ConsistencyLegend()
                ProgressFootnote(text: String(localized: "Cada columna son 7 días; el último cuadro es hoy. Toca un día para ver su detalle."))
            }
        }
    }

    @ViewBuilder
    private var dayCard: some View {
        if let selectedDay, let snapshot {
            ConsistencyDayCard(day: selectedDay, sessions: sessions(on: selectedDay.date, snapshot: snapshot), snapshot: snapshot)
        }
    }

    private func sessions(on date: Date, snapshot: TrainingSnapshot) -> [SessionRecord] {
        snapshot.sessions.filter { (session: SessionRecord) -> Bool in
            snapshot.calendar.isDate(session.date, inSameDayAs: date)
        }
    }

    private func selectDay(_ day: CalendarDay) {
        selectedDay = day
    }

    private func reload() {
        snapshot = StatsService.snapshot(context: context)
        rebuildGrid()
    }

    private func rebuildGrid() {
        guard let snapshot else { return }
        let fresh: [CalendarDay] = snapshot.grid(days: days)
        grid = fresh
        if let current = selectedDay {
            selectedDay = fresh.first { $0.date == current.date }
        }
    }
}

struct ConsistencyDayCard: View {
    let day: CalendarDay
    let sessions: [SessionRecord]
    let snapshot: TrainingSnapshot

    @Environment(AppSettings.self) private var settings
    @Environment(\.accent) private var accent

    var body: some View {
        OLCard {
            VStack(alignment: .leading, spacing: OL.Space.m) {
                header
                if sessions.isEmpty {
                    ProgressFootnote(text: emptyText)
                } else {
                    sessionList
                }
            }
        }
    }

    private var header: some View {
        HStack(spacing: OL.Space.s) {
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(DayStatusStyle.fill(for: day.status, accent: accent))
                .overlay(
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .strokeBorder(DayStatusStyle.stroke(for: day.status), lineWidth: 1)
                )
                .frame(width: 14, height: 14)
            Text(day.date.formatted(date: .complete, time: .omitted))
                .font(.olBodyStrong)
                .foregroundStyle(OL.Palette.textPrimary)
            Spacer(minLength: OL.Space.s)
            Text(DayStatusStyle.name(for: day.status))
                .font(.olCaption)
                .foregroundStyle(OL.Palette.textSecondary)
        }
    }

    private var emptyText: String {
        switch day.status {
        case .rest: return String(localized: "Día de descanso. No penaliza tu constancia.")
        case .missed: return String(localized: "Había un entrenamiento planificado y no se registró.")
        case .future: return String(localized: "Todavía pendiente.")
        case .untracked: return String(localized: "Anterior al inicio de tu seguimiento.")
        case .completed, .partial: return String(localized: "Sin sesiones registradas.")
        }
    }

    private var sessionList: some View {
        ForEach(sessions) { (session: SessionRecord) in
            NavigationLink {
                SessionDetailView(sessionID: session.id)
            } label: {
                ProgressSessionRow(name: session.name, date: session.date,
                                   durationSeconds: session.durationSeconds,
                                   volumeText: settings.volumeText(snapshot.volume(of: session)),
                                   isPartial: session.isPartial)
            }
            .buttonStyle(PressScaleStyle())
        }
    }
}
