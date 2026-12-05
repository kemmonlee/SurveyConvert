import SwiftUI

enum MeasureCategory: String, CaseIterable, Identifiable {
    case length = "Length / Distance"
    case area = "Land Area"
    var id: String { rawValue }
}

struct SurveyUnit: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let symbol: String
    let category: MeasureCategory
    /// Conversion factor to base unit (US Survey Feet for length, Square US Survey Feet for area)
    let toBaseFactor: Double
}

enum SurveyUnitsData {
    // Base length = 1 US Survey Foot (1200/3937 meters)
    static let lengthUnits: [SurveyUnit] = [
        SurveyUnit(name: "US Survey Feet", symbol: "ft (US)", category: .length, toBaseFactor: 1.0),
        SurveyUnit(name: "International Feet", symbol: "ft (Intl)", category: .length, toBaseFactor: 0.999998),
        SurveyUnit(name: "Rods", symbol: "rd", category: .length, toBaseFactor: 16.5),
        SurveyUnit(name: "Poles", symbol: "pole", category: .length, toBaseFactor: 16.5),
        SurveyUnit(name: "Perches", symbol: "perch", category: .length, toBaseFactor: 16.5),
        SurveyUnit(name: "Gunter's Chains", symbol: "ch", category: .length, toBaseFactor: 66.0),
        SurveyUnit(name: "Engineer's Chains", symbol: "eng ch", category: .length, toBaseFactor: 100.0),
        SurveyUnit(name: "Links (Gunter's)", symbol: "lk", category: .length, toBaseFactor: 0.66),
        SurveyUnit(name: "Varas (Texas)", symbol: "vara", category: .length, toBaseFactor: 33.333333333333336 / 12.0),
        SurveyUnit(name: "Furlongs", symbol: "fur", category: .length, toBaseFactor: 660.0),
        SurveyUnit(name: "Miles (US Survey)", symbol: "mi", category: .length, toBaseFactor: 5280.0),
        SurveyUnit(name: "Yards", symbol: "yd", category: .length, toBaseFactor: 3.0),
        SurveyUnit(name: "Inches", symbol: "in", category: .length, toBaseFactor: 1.0 / 12.0),
        SurveyUnit(name: "Meters", symbol: "m", category: .length, toBaseFactor: 3937.0 / 1200.0),
        SurveyUnit(name: "Kilometers", symbol: "km", category: .length, toBaseFactor: 3937000.0 / 1200.0)
    ]

    // Base area = 1 Square US Survey Foot
    static let areaUnits: [SurveyUnit] = [
        SurveyUnit(name: "Acres", symbol: "ac", category: .area, toBaseFactor: 43560.0),
        SurveyUnit(name: "Square Feet (US)", symbol: "sq ft", category: .area, toBaseFactor: 1.0),
        SurveyUnit(name: "Square Rods / Perches", symbol: "sq rd", category: .area, toBaseFactor: 272.25),
        SurveyUnit(name: "Square Chains", symbol: "sq ch", category: .area, toBaseFactor: 4356.0),
        SurveyUnit(name: "Square Varas (Texas)", symbol: "sq vara", category: .area, toBaseFactor: pow(33.333333333333336 / 12.0, 2)),
        SurveyUnit(name: "Labors (Texas)", symbol: "labor", category: .area, toBaseFactor: 177.136 * 43560.0),
        SurveyUnit(name: "Leagues (Texas)", symbol: "league", category: .area, toBaseFactor: 4428.4 * 43560.0),
        SurveyUnit(name: "Hectares", symbol: "ha", category: .area, toBaseFactor: 10000.0 * pow(3937.0 / 1200.0, 2)),
        SurveyUnit(name: "Square Meters", symbol: "sq m", category: .area, toBaseFactor: pow(3937.0 / 1200.0, 2))
    ]
}

@main
struct SurveyConvertApp: App {
    var body: some Scene {
        WindowGroup {
            ConverterMainView()
        }
    }
}

struct ConverterMainView: View {
    @State private var category: MeasureCategory = .length
    @State private var inputText: String = "1"
    @State private var selectedUnit: SurveyUnit = SurveyUnitsData.lengthUnits[2] // Default: Rods
    @State private var showAbout = false
    @State private var copiedUnitName: String?
    @FocusState private var inputFocused: Bool

    private var activeUnits: [SurveyUnit] {
        category == .length ? SurveyUnitsData.lengthUnits : SurveyUnitsData.areaUnits
    }

    private var numericInput: Double {
        Double(inputText.replacingOccurrences(of: ",", with: "")) ?? 0
    }

    private var baseValue: Double {
        numericInput * selectedUnit.toBaseFactor
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Top Control Card
                VStack(spacing: 14) {
                    Picker("Category", selection: $category) {
                        ForEach(MeasureCategory.allCases) { cat in
                            Text(cat.rawValue).tag(cat)
                        }
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: category) { newCat in
                        selectedUnit = newCat == .length ? SurveyUnitsData.lengthUnits[2] : SurveyUnitsData.areaUnits[0]
                    }

                    HStack(spacing: 12) {
                        TextField("Enter value", text: $inputText)
                            .keyboardType(.decimalPad)
                            .focused($inputFocused)
                            .font(.title2.bold())
                            .padding(12)
                            .background(Color(.systemBackground))
                            .cornerRadius(10)

                        if !inputText.isEmpty {
                            Button(action: { inputText = "" }) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.secondary)
                                    .font(.title3)
                            }
                        }

                        Picker("From Unit", selection: $selectedUnit) {
                            ForEach(activeUnits) { unit in
                                Text("\(unit.name) (\(unit.symbol))").tag(unit)
                            }
                        }
                        .pickerStyle(.menu)
                        .padding(8)
                        .background(Color(.systemBackground))
                        .cornerRadius(10)
                    }
                }
                .padding()
                .background(Color(.secondarySystemBackground))

                // Conversions List
                List(activeUnits) { unit in
                    let converted = baseValue / unit.toBaseFactor
                    let formatted = formatNumber(converted)
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(unit.name)
                                .font(.headline)
                            Text(unit.symbol)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            Text(formatted)
                                .font(.system(.title3, design: .monospaced).bold())
                                .foregroundColor(unit == selectedUnit ? .blue : .primary)
                            if copiedUnitName == unit.name {
                                Text("Copied!")
                                    .font(.caption2.bold())
                                    .foregroundColor(.green)
                            }
                        }
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        UIPasteboard.general.string = formatted
                        copiedUnitName = unit.name
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            if copiedUnitName == unit.name { copiedUnitName = nil }
                        }
                    }
                }
                .listStyle(.insetGrouped)
            }
            .navigationTitle("Survey Converter")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { showAbout = true }) {
                        Image(systemName: "info.circle")
                    }
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { inputFocused = false }
                }
            }
            .sheet(isPresented: $showAbout) {
                AboutKAKView()
            }
        }
    }

    private func formatNumber(_ val: Double) -> String {
        if val == 0 { return "0" }
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = abs(val) >= 100 ? 4 : 6
        formatter.minimumFractionDigits = 0
        return formatter.string(from: NSNumber(value: val)) ?? String(format: "%.4f", val)
    }
}

struct AboutKAKView: View {
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image("KAKLogo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 220, height: 220)
                    .cornerRadius(24)
                    .shadow(radius: 6)
                    .padding(.top, 24)

                Text("Survey Unit Converter")
                    .font(.title2.bold())

                Text("Precision conversions for US Survey, Gunter's Chain, Rod/Pole/Perch, and Texas Vara measurements.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 28)

                Divider().padding(.vertical, 8)

                VStack(spacing: 4) {
                    Text("Developed by")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("KAK LABS DESIGN LLC")
                        .font(.headline.bold())
                        .foregroundColor(.primary)
                }

                Spacer()
            }
            .navigationTitle("About")
            .navigationBarTitleDisplayMode(.inline)
