import SwiftUI

@main
struct KalkulatorApp: App {
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}

enum Op: String { case add = "+", sub = "−", mul = "×", div = "÷" }

struct HistoryItem: Identifiable {
    let id = UUID()
    let expr: String
    let result: String
}

struct ContentView: View {
    @State private var display = "0"          // teks yang sedang diketik (pakai koma)
    @State private var accumulator: Double? = nil
    @State private var pendingOp: Op? = nil
    @State private var typing = false
    @State private var exprText = ""
    @State private var history: [HistoryItem] = []
    @State private var showHistory = false

    private var currentValue: Double {
        Double(display.replacingOccurrences(of: ",", with: ".")) ?? 0
    }

    // Hasil realtime: kalau ada operasi pending dan user lagi ngetik angka kedua
    private var liveResult: String? {
        guard let acc = accumulator, let op = pendingOp, typing else { return nil }
        guard let r = apply(acc, currentValue, op) else { return "Error" }
        return "= " + format(r)
    }

    func format(_ v: Double) -> String {
        if v.isNaN || v.isInfinite { return "Error" }
        let f = NumberFormatter()
        f.locale = Locale(identifier: "id_ID")
        f.numberStyle = .decimal
        f.maximumFractionDigits = 10
        f.minimumFractionDigits = 0
        return f.string(from: NSNumber(value: v)) ?? "\(v)"
    }

    func apply(_ a: Double, _ b: Double, _ op: Op) -> Double? {
        switch op {
        case .add: return a + b
        case .sub: return a - b
        case .mul: return a * b
        case .div: return b == 0 ? nil : a / b
        }
    }

    func inputDigit(_ d: String) {
        if !typing { display = d; typing = true }
        else if display == "0" { display = d }
        else if display.replacingOccurrences(of: ",", with: "").count < 15 { display += d }
    }

    func inputComma() {
        if !typing { display = "0,"; typing = true }
        else if !display.contains(",") { display += "," }
    }

    func setOp(_ op: Op) {
        if let acc = accumulator, let p = pendingOp, typing {
            guard let r = apply(acc, currentValue, p) else { showError(); return }
            accumulator = r
            display = format(r).replacingOccurrences(of: ".", with: "")
        } else {
            accumulator = currentValue
        }
        pendingOp = op
        typing = false
        exprText = "\(format(accumulator ?? 0)) \(op.rawValue)"
    }

    func equals() {
        guard let acc = accumulator, let op = pendingOp else { return }
        let b = currentValue
        guard let r = apply(acc, b, op) else { showError(); return }
        let expr = "\(format(acc)) \(op.rawValue) \(format(b))"
        history.insert(HistoryItem(expr: expr, result: format(r)), at: 0)
        exprText = expr + " ="
        display = format(r).replacingOccurrences(of: ".", with: "")
        accumulator = nil; pendingOp = nil; typing = false
    }

    func showError() {
        display = "Error"; accumulator = nil; pendingOp = nil; typing = false; exprText = ""
    }

    func clearAll() {
        display = "0"; accumulator = nil; pendingOp = nil; typing = false; exprText = ""
    }

    func backspace() {
        guard typing else { return }
        display.removeLast()
        if display.isEmpty || display == "-" { display = "0"; typing = false }
    }

    func percent() {
        let v = currentValue / 100
        display = format(v).replacingOccurrences(of: ".", with: "")
        typing = true
    }

    func negate() {
        if display.hasPrefix("-") { display.removeFirst() }
        else if display != "0" { display = "-" + display }
    }

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.05, green: 0.03, blue: 0.14),
                                    Color(red: 0.13, green: 0.05, blue: 0.28),
                                    Color.black],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            VStack(spacing: 14) {
                HStack {
                    Text("✂ LIDAP").font(.headline.bold()).foregroundColor(.purple)
                    Text("KALKULATOR").font(.headline).foregroundColor(.white.opacity(0.85))
                    Spacer()
                    Button { showHistory.toggle() } label: {
                        Image(systemName: "clock.arrow.circlepath")
                            .foregroundColor(.white).padding(10)
                            .background(Circle().fill(Color.white.opacity(0.12)))
                    }
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 6) {
                    Text(exprText.isEmpty ? " " : exprText)
                        .font(.title3).foregroundColor(.white.opacity(0.55))
                        .lineLimit(1).minimumScaleFactor(0.6)
                    Text(displayGrouped)
                        .font(.system(size: 64, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .lineLimit(1).minimumScaleFactor(0.35)
                    Text(liveResult ?? " ")
                        .font(.title2.bold()).foregroundColor(.purple.opacity(0.95))
                        .lineLimit(1).minimumScaleFactor(0.6)
                }
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.horizontal, 8)

                VStack(spacing: 12) {
                    row([("AC", .func, { clearAll() }),
                         ("⌫", .func, { backspace() }),
                         ("%", .func, { percent() }),
                         ("÷", .op, { setOp(.div) })])
                    row([("7", .num, { inputDigit("7") }), ("8", .num, { inputDigit("8") }),
                         ("9", .num, { inputDigit("9") }), ("×", .op, { setOp(.mul) })])
                    row([("4", .num, { inputDigit("4") }), ("5", .num, { inputDigit("5") }),
                         ("6", .num, { inputDigit("6") }), ("−", .op, { setOp(.sub) })])
                    row([("1", .num, { inputDigit("1") }), ("2", .num, { inputDigit("2") }),
                         ("3", .num, { inputDigit("3") }), ("+", .op, { setOp(.add) })])
                    row([("+/-", .func, { negate() }), ("0", .num, { inputDigit("0") }),
                         (",", .num, { inputComma() }), ("=", .equal, { equals() })])
                }
            }
            .padding(20)
        }
        .sheet(isPresented: $showHistory) {
            NavigationView {
                List {
                    if history.isEmpty {
                        Text("Belum ada riwayat hitungan").foregroundColor(.secondary)
                    }
                    ForEach(history) { item in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.expr).foregroundColor(.secondary)
                            Text("= " + item.result).font(.title3.bold())
                        }
                    }
                }
                .navigationTitle("Riwayat")
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Hapus") { history.removeAll() }
                    }
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Tutup") { showHistory = false }
                    }
                }
            }
        }
    }

    private var displayGrouped: String {
        // Tampilkan pemisah ribuan titik ala Indonesia saat mengetik
        if display == "Error" { return display }
        let parts = display.split(separator: ",", omittingEmptySubsequences: false)
        let intPart = String(parts.first ?? "0")
        let neg = intPart.hasPrefix("-")
        let digits = intPart.filter { $0.isNumber }
        var grouped = ""
        for (i, ch) in digits.reversed().enumerated() {
            if i > 0 && i % 3 == 0 { grouped = "." + grouped }
            grouped = String(ch) + grouped
        }
        var out = (neg ? "-" : "") + (grouped.isEmpty ? "0" : grouped)
        if parts.count > 1 { out += "," + String(parts[1]) }
        else if display.hasSuffix(",") { out += "," }
        return out
    }

    enum BtnKind { case num, op, func, equal }

    func row(_ items: [(String, BtnKind, () -> Void)]) -> some View {
        HStack(spacing: 12) {
            ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                Button(action: item.2) {
                    Text(item.0)
                        .font(.system(size: 28, weight: .semibold, design: .rounded))
                        .foregroundColor(item.1 == .equal ? .white : .white)
                        .frame(maxWidth: .infinity, minHeight: 72)
                        .background(
                            RoundedRectangle(cornerRadius: 22)
                                .fill(background(for: item.1))
                        )
                }
            }
        }
    }

    func background(for kind: BtnKind) -> AnyShapeStyle {
        switch kind {
        case .num: return AnyShapeStyle(Color.white.opacity(0.10))
        case .func: return AnyShapeStyle(Color.white.opacity(0.22))
        case .op: return AnyShapeStyle(Color.purple.opacity(0.55))
        case .equal:
            return AnyShapeStyle(LinearGradient(colors: [.purple, .blue],
                                                startPoint: .topLeading, endPoint: .bottomTrailing))
        }
    }
}
