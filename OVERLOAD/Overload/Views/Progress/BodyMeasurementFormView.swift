import SwiftUI
import SwiftData
import OverloadKit

/// Campo decimal con título y unidad. Acepta "," y ".".
struct BodyDecimalField: View {
    let title: String
    let unit: String
    @Binding var text: String

    var body: some View {
        HStack(spacing: OL.Space.s) {
            Text(title)
                .font(.olBody)
                .foregroundStyle(OL.Palette.textPrimary)
            Spacer(minLength: OL.Space.s)
            TextField("—", text: $text)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .font(.olNumber(16, weight: .semibold))
                .frame(maxWidth: 110)
            Text(unit)
                .font(.olCaption)
                .foregroundStyle(OL.Palette.textSecondary)
                .frame(width: 26, alignment: .leading)
        }
    }
}

/// Alta y edición de una medición corporal.
struct BodyMeasurementFormView: View {
    let measurement: BodyMeasurement?

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(AppSettings.self) private var settings

    @State private var date: Date = Date()
    @State private var weightText: String = ""
    @State private var bodyFatText: String = ""
    @State private var muscleMassText: String = ""
    @State private var armText: String = ""
    @State private var chestText: String = ""
    @State private var waistText: String = ""
    @State private var legText: String = ""
    @State private var shouldersText: String = ""
    @State private var source: String = "manual"
    @State private var notes: String = ""
    @State private var errorMessage: String?
    @State private var didPrefill: Bool = false
    @State private var showDeleteConfirm: Bool = false

    init(measurement: BodyMeasurement?) {
        self.measurement = measurement
    }

    var body: some View {
        NavigationStack {
            Form {
                generalSection
                compositionSection
                perimeterSection
                notesSection
                footerSection
            }
            .scrollContentBackground(.hidden)
            .olScreenBackground()
            .navigationTitle(measurement == nil ? Text("Nueva medición") : Text("Editar medición"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar") { save() }
                }
            }
            .onAppear(perform: prefill)
            .confirmationDialog("¿Eliminar esta medición?", isPresented: $showDeleteConfirm, titleVisibility: .visible) {
                Button("Eliminar", role: .destructive) { deleteMeasurement() }
                Button("Cancelar", role: .cancel) {}
            }
        }
    }

    private var generalSection: some View {
        Section {
            DatePicker("Fecha", selection: $date, in: ...Date(), displayedComponents: [.date, .hourAndMinute])
            Picker("Fuente", selection: $source) {
                ForEach(sourceOptions, id: \.self) { (option: String) in
                    Text(BodySource.name(option)).tag(option)
                }
            }
        }
        .listRowBackground(OL.Palette.surface)
    }

    private var sourceOptions: [String] {
        var options: [String] = BodySource.all
        if !options.contains(source) { options.append(source) }
        return options
    }

    private var compositionSection: some View {
        Section {
            BodyDecimalField(title: String(localized: "Peso"), unit: settings.unit.symbol, text: $weightText)
            BodyDecimalField(title: String(localized: "Grasa corporal"), unit: "%", text: $bodyFatText)
            BodyDecimalField(title: String(localized: "Masa muscular"), unit: settings.unit.symbol, text: $muscleMassText)
        } header: {
            Text("Composición")
        }
        .listRowBackground(OL.Palette.surface)
    }

    private var perimeterSection: some View {
        Section {
            BodyDecimalField(title: String(localized: "Brazos"), unit: "cm", text: $armText)
            BodyDecimalField(title: String(localized: "Pecho"), unit: "cm", text: $chestText)
            BodyDecimalField(title: String(localized: "Cintura"), unit: "cm", text: $waistText)
            BodyDecimalField(title: String(localized: "Piernas"), unit: "cm", text: $legText)
            BodyDecimalField(title: String(localized: "Hombros"), unit: "cm", text: $shouldersText)
        } header: {
            Text("Perímetros")
        }
        .listRowBackground(OL.Palette.surface)
    }

    private var notesSection: some View {
        Section {
            TextField("Notas", text: $notes, axis: .vertical)
                .lineLimit(1...4)
        }
        .listRowBackground(OL.Palette.surface)
    }

    private var footerSection: some View {
        Section {
            if let errorMessage {
                Text(errorMessage)
                    .font(.olCaption)
                    .foregroundStyle(OL.Palette.negative)
            }
            if measurement != nil {
                Button("Eliminar medición", role: .destructive) {
                    showDeleteConfirm = true
                }
            }
        } footer: {
            Text("Todos los campos son opcionales. Tus mediciones son privadas y no salen del dispositivo.")
        }
        .listRowBackground(OL.Palette.surface)
    }

    // MARK: Datos

    private func massText(_ kilograms: Double?) -> String {
        guard let kilograms else { return "" }
        return settings.weightValueText(kilograms)
    }

    private func plainText(_ value: Double?) -> String {
        guard let value else { return "" }
        return OverloadFormat.number(value, maxDecimals: 1)
    }

    private func prefill() {
        guard !didPrefill else { return }
        didPrefill = true
        guard let measurement else { return }
        date = measurement.date
        weightText = massText(measurement.weight)
        bodyFatText = plainText(measurement.bodyFat)
        muscleMassText = massText(measurement.muscleMass)
        armText = plainText(measurement.arm)
        chestText = plainText(measurement.chest)
        waistText = plainText(measurement.waist)
        legText = plainText(measurement.leg)
        shouldersText = plainText(measurement.shoulders)
        source = measurement.source
        notes = measurement.notes
    }

    /// Devuelve `.some(nil)` para un campo vacío, `.some(valor)` si es válido y `nil` si el texto no es un número válido.
    private func parse(_ text: String, maximum: Double) -> Double?? {
        let trimmed: String = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return .some(nil) }
        guard let value = ProgressFormat.parseDecimal(trimmed) else { return nil }
        guard value > 0, value <= maximum else { return nil }
        return .some(value)
    }

    private func save() {
        let texts: [String] = [weightText, bodyFatText, muscleMassText, armText, chestText, waistText, legText, shouldersText]
        let maximums: [Double] = [2000, 100, 2000, 500, 500, 500, 500, 500]
        var values: [Double?] = []
        for index in 0..<texts.count {
            guard let parsed = parse(texts[index], maximum: maximums[index]) else {
                errorMessage = String(localized: "Revisa los valores: usa solo números positivos (se admite coma o punto).")
                Haptics.warning()
                return
            }
            values.append(parsed)
        }
        let hasValue: Bool = values.contains { $0 != nil }
        guard hasValue else {
            errorMessage = String(localized: "Introduce al menos un valor.")
            Haptics.warning()
            return
        }
        let target: BodyMeasurement = measurement ?? BodyMeasurement(date: date)
        if measurement == nil { context.insert(target) }
        let weightKg: Double? = values[0].map { settings.unit.toKilograms($0) }
        let previousWeight: Double? = measurement?.weight
        target.date = date
        target.weight = weightKg
        target.bodyFat = values[1]
        target.muscleMass = values[2].map { settings.unit.toKilograms($0) }
        target.arm = values[3]
        target.chest = values[4]
        target.waist = values[5]
        target.leg = values[6]
        target.shoulders = values[7]
        target.source = source
        target.notes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        try? context.save()
        if let weightKg, settings.healthKitEnabled, source != "health", weightChanged(from: previousWeight, to: weightKg) {
            ProgressPlatform.saveBodyMass(kg: weightKg, date: date)
        }
        ProgressPlatform.refreshWidgets(context: context)
        Haptics.success()
        dismiss()
    }

    private func weightChanged(from previous: Double?, to current: Double) -> Bool {
        guard let previous else { return true }
        return abs(previous - current) > 0.005
    }

    private func deleteMeasurement() {
        guard let measurement else { return }
        context.delete(measurement)
        try? context.save()
        ProgressPlatform.refreshWidgets(context: context)
        dismiss()
    }
}
