import SwiftUI
import UIKit

@main
struct AbidIslandApp: App {
    var body: some Scene { WindowGroup { ContentView().preferredColorScheme(.dark) } }
}

struct ContentView: View {
    @State private var open = false
    @State private var now = Date()
    @State private var battery = 0
    @State private var end: Date?
    let tick = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var left: Int { max(0, Int((end?.timeIntervalSince(now) ?? 0).rounded())) }
    var time: String { String(format: "%02d:%02d", left / 60, left % 60) }

    var body: some View {
        ZStack(alignment: .top) {
            LinearGradient(colors: [.indigo, .purple, .black], startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
                .onTapGesture { toggle(false) }
            island.padding(.top, 8)
        }
        .statusBarHidden(true)
        .onAppear { UIDevice.current.isBatteryMonitoringEnabled = true; refresh() }
        .onReceive(tick) { _ in refresh() }
    }

    var island: some View {
        VStack(spacing: 14) {
            HStack {
                Text(now, style: .time).font(.headline)
                Spacer()
                if end != nil { Text(time).monospacedDigit().foregroundColor(.orange) }
                Label("\(battery)%", systemImage: "battery.100").font(.subheadline).foregroundColor(.green)
            }
            if open {
                Text(end == nil ? "Timer" : time)
                    .font(.system(size: 40, weight: .bold, design: .rounded)).monospacedDigit()
                HStack(spacing: 10) {
                    ForEach([1, 5, 10], id: \.self) { m in
                        button("\(m) min") { now = Date(); end = now.addingTimeInterval(Double(m) * 60) }
                    }
                    button("Stop") { end = nil }
                }
            }
        }
        .padding(.horizontal, 18).padding(.vertical, open ? 18 : 9)
        .frame(width: open ? 340 : 230)
        .background(.ultraThinMaterial)
        .background(Color.black.opacity(0.75))
        .clipShape(RoundedRectangle(cornerRadius: open ? 38 : 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: open ? 38 : 22, style: .continuous)
            .stroke(Color.white.opacity(0.25)))
        .shadow(radius: 20)
        .onTapGesture { toggle(!open) }
    }

    func button(_ title: String, _ action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .font(.subheadline.bold()).foregroundColor(.white)
            .padding(.horizontal, 12).padding(.vertical, 8)
            .background(Capsule().fill(Color.white.opacity(0.15)))
    }

    func toggle(_ v: Bool) {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) { open = v }
    }

    func refresh() {
        now = Date()
        battery = max(0, Int(UIDevice.current.batteryLevel * 100))
        if end != nil && left == 0 {
            end = nil
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            toggle(true)
        }
    }
}
