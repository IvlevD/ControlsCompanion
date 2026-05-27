import SwiftUI

struct MAToolView: View {

    // MARK: - Range Converter State
    @State private var rangeLowText  = "0"
    @State private var rangeHighText = "100"

    @State private var lookupMAText  = ""
    @State private var lookupPctText = ""
    @State private var lookupEUText  = ""
    @FocusState private var lookupFocus: LookupField?

    // MARK: - Signal Converter State
    @State private var signalMode    = 0   // 0=4-20mA  1=0-20mA  2=0-1V  3=0-10V
    @State private var signalText    = ""
    @State private var signalPctText = ""
    @FocusState private var signalFocus: SignalField?

    // MARK: - Enums
    enum LookupField: Hashable { case ma, pct, eu }
    enum SignalField:  Hashable { case signal, percent }

    // MARK: - Constants
    private let signalRanges: [(label: String, unit: String, min: Double, max: Double)] = [
        ("4-20 mA", "mA", 4,  20),
        ("0-20 mA", "mA", 0,  20),
        ("0-1 V",   "V",  0,  1),
        ("0-10 V",  "V",  0,  10),
    ]

    // MARK: - Computed
    private var rangeLow:  Double { Double(rangeLowText)  ?? 0   }
    private var rangeHigh: Double { Double(rangeHighText) ?? 100 }
    private var span:      Double { rangeHigh - rangeLow }

    private struct CalPoint: Identifiable {
        let id: Int
        let ma: Double
        let percent: Double
        let eu: Double
    }

    private var calibrationPoints: [CalPoint] {
        [(4,0.0),(8,25.0),(12,50.0),(16,75.0),(20,100.0)].enumerated().map { i, pair in
            let (ma, pct) = pair
            return CalPoint(id: i, ma: ma, percent: pct, eu: rangeLow + (pct / 100) * span)
        }
    }

    // MARK: - Body
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                rangeConverterCard
                signalConverterCard
            }
            .padding(16)
        }
        .navigationTitle("mA Tool")
        .navigationBarTitleDisplayMode(.inline)
        .scrollDismissesKeyboard(.interactively)
    }

    // MARK: - Range Converter Card

    private var rangeConverterCard: some View {
        VStack(alignment: .leading, spacing: 0) {

            cardHeader(title: "mA Range Converter",
                       icon: "arrow.left.arrow.right",
                       colors: [.cyan.opacity(0.8), .blue.opacity(0.6)])

            VStack(alignment: .leading, spacing: 16) {

                // Range inputs
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Range Low").font(.caption.bold()).foregroundStyle(.secondary)
                        TextField("0", text: $rangeLowText)
                            .textFieldStyle(.roundedBorder)
                            .keyboardType(.numbersAndPunctuation)
                    }
                    Text("–")
                        .font(.title2).foregroundStyle(.secondary)
                        .padding(.top, 20)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Range High").font(.caption.bold()).foregroundStyle(.secondary)
                        TextField("100", text: $rangeHighText)
                            .textFieldStyle(.roundedBorder)
                            .keyboardType(.numbersAndPunctuation)
                    }
                }

                // Calibration table
                VStack(spacing: 0) {
                    HStack {
                        tableHeader("mA")
                        tableHeader("%")
                        tableHeader("Value")
                    }
                    .padding(.vertical, 8).padding(.horizontal, 12)
                    .background(Color(.tertiarySystemBackground))

                    Divider()

                    ForEach(calibrationPoints) { pt in
                        HStack {
                            Text(fmt(pt.ma) + " mA")
                                .foregroundStyle(.cyan)
                                .frame(maxWidth: .infinity, alignment: .center)
                            Text(fmt(pt.percent) + "%")
                                .frame(maxWidth: .infinity, alignment: .center)
                            Text(fmt(pt.eu))
                                .bold()
                                .frame(maxWidth: .infinity, alignment: .center)
                        }
                        .font(.subheadline.monospacedDigit())
                        .padding(.vertical, 10).padding(.horizontal, 12)
                        .background(pt.id % 2 == 0
                            ? Color(.secondarySystemBackground)
                            : Color(.systemBackground))

                        if pt.id < 4 { Divider().padding(.horizontal, 12) }
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color(.separator), lineWidth: 0.5))

                // Custom lookup
                Divider()

                VStack(alignment: .leading, spacing: 8) {
                    Label("Custom Lookup", systemImage: "magnifyingglass")
                        .font(.caption.bold()).foregroundStyle(.secondary)
                    Text("Type in any field — the others update automatically")
                        .font(.caption2).foregroundStyle(.tertiary)

                    HStack(spacing: 6) {
                        lookupField("mA",  text: $lookupMAText,  focus: .ma)
                        swapArrow()
                        lookupField("%",   text: $lookupPctText, focus: .pct)
                        swapArrow()
                        lookupField("EU",  text: $lookupEUText,  focus: .eu)
                    }
                }
            }
            .padding(16)
        }
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .onChange(of: lookupMAText)  { _, v in guard lookupFocus == .ma  else { return }; recalcFromMA(v)  }
        .onChange(of: lookupPctText) { _, v in guard lookupFocus == .pct else { return }; recalcFromPct(v) }
        .onChange(of: lookupEUText)  { _, v in guard lookupFocus == .eu  else { return }; recalcFromEU(v)  }
    }

    // MARK: - Signal Converter Card

    private var signalConverterCard: some View {
        VStack(alignment: .leading, spacing: 0) {

            cardHeader(title: "Signal Converter",
                       icon: "waveform.path",
                       colors: [.blue.opacity(0.8), .indigo.opacity(0.6)])

            VStack(spacing: 16) {
                Picker("Signal Type", selection: $signalMode) {
                    Text("4-20 mA").tag(0)
                    Text("0-20 mA").tag(1)
                    Text("0-1 V").tag(2)
                    Text("0-10 V").tag(3)
                }
                .pickerStyle(.segmented)
                .onChange(of: signalMode) { _, _ in
                    if !signalPctText.isEmpty { recalcSignalFromPct(signalPctText) }
                    else if !signalText.isEmpty { recalcSignalFromSignal(signalText) }
                }

                let sr = signalRanges[signalMode]

                HStack(alignment: .bottom, spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(sr.label).font(.caption.bold()).foregroundStyle(.secondary)
                        HStack(spacing: 6) {
                            TextField("0.00", text: $signalText)
                                .textFieldStyle(.roundedBorder)
                                .keyboardType(.decimalPad)
                                .focused($signalFocus, equals: .signal)
                                .font(.system(.body, design: .monospaced))
                            Text(sr.unit).font(.subheadline).foregroundStyle(.cyan)
                        }
                    }

                    Image(systemName: "arrow.left.arrow.right")
                        .font(.title3).foregroundStyle(.cyan)
                        .padding(.bottom, 8)

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Percent").font(.caption.bold()).foregroundStyle(.secondary)
                        HStack(spacing: 6) {
                            TextField("0.00", text: $signalPctText)
                                .textFieldStyle(.roundedBorder)
                                .keyboardType(.decimalPad)
                                .focused($signalFocus, equals: .percent)
                                .font(.system(.body, design: .monospaced))
                            Text("%").font(.subheadline).foregroundStyle(.cyan)
                        }
                    }
                }
                .onChange(of: signalText)    { _, v in guard signalFocus == .signal  else { return }; recalcSignalFromSignal(v) }
                .onChange(of: signalPctText) { _, v in guard signalFocus == .percent else { return }; recalcSignalFromPct(v)    }
            }
            .padding(16)
        }
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Reusable Subviews

    @ViewBuilder
    private func cardHeader(title: String, icon: String, colors: [Color]) -> some View {
        ZStack(alignment: .bottomLeading) {
            LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
                .frame(height: 72)
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(.white)
                Text(title)
                    .font(.headline)
                    .foregroundStyle(.white)
            }
            .padding(16)
        }
    }

    @ViewBuilder
    private func tableHeader(_ text: String) -> some View {
        Text(text)
            .font(.caption.bold())
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .center)
    }

    @ViewBuilder
    private func lookupField(_ label: String, text: Binding<String>, focus: LookupField) -> some View {
        VStack(spacing: 3) {
            Text(label).font(.caption2.bold()).foregroundStyle(.secondary)
            TextField("—", text: text)
                .textFieldStyle(.roundedBorder)
                .keyboardType(.numbersAndPunctuation)
                .multilineTextAlignment(.center)
                .focused($lookupFocus, equals: focus)
                .font(.system(.caption, design: .monospaced))
        }
    }

    @ViewBuilder
    private func swapArrow() -> some View {
        Image(systemName: "arrow.left.arrow.right")
            .font(.system(size: 9))
            .foregroundStyle(.secondary)
            .padding(.top, 14)
    }

    // MARK: - Calculation Logic

    private func recalcFromMA(_ text: String) {
        guard span != 0, let ma = Double(text) else { lookupPctText = ""; lookupEUText = ""; return }
        let pct = (ma - 4) / 16 * 100
        lookupPctText = fmt(pct)
        lookupEUText  = fmt(rangeLow + (pct / 100) * span)
    }

    private func recalcFromPct(_ text: String) {
        guard span != 0, let pct = Double(text) else { lookupMAText = ""; lookupEUText = ""; return }
        lookupMAText  = fmt(4 + (pct / 100) * 16)
        lookupEUText  = fmt(rangeLow + (pct / 100) * span)
    }

    private func recalcFromEU(_ text: String) {
        guard span != 0, let eu = Double(text) else { lookupMAText = ""; lookupPctText = ""; return }
        let pct = (eu - rangeLow) / span * 100
        lookupMAText  = fmt(4 + (pct / 100) * 16)
        lookupPctText = fmt(pct)
    }

    private func recalcSignalFromSignal(_ text: String) {
        let sr = signalRanges[signalMode]
        guard sr.max != sr.min, let sig = Double(text) else { signalPctText = ""; return }
        signalPctText = fmt((sig - sr.min) / (sr.max - sr.min) * 100)
    }

    private func recalcSignalFromPct(_ text: String) {
        let sr = signalRanges[signalMode]
        guard sr.max != sr.min, let pct = Double(text) else { signalText = ""; return }
        signalText = fmt(sr.min + (pct / 100) * (sr.max - sr.min))
    }

    // MARK: - Formatting

    /// 6 significant figures, no trailing zeros (e.g. 4500, 12.5, 0.25)
    private func fmt(_ value: Double) -> String {
        String(format: "%.6g", value)
    }
}
