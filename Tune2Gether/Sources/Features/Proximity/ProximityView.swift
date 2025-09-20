import SwiftUI
import Core

@MainActor
final class ProximityViewModel: ObservableObject {
    @Published var peers: [ProximityPeer] = []
    private let manager: ProximityManager
    private var refreshTask: Task<Void, Never>? = nil
    init(manager: ProximityManager) { self.manager = manager }
    func start() {
        Task { await manager.start() }
        refreshTask = Task { [weak self] in
            while !Task.isCancelled { try? await Task.sleep(nanoseconds: 2_000_000_000); await self?.refresh() }
        }
    }
    func stop() { Task { await manager.stop() }; refreshTask?.cancel() }
    private func refresh() async { peers = await manager.currentPeers() }
    deinit {
    let mgr = manager
        Task { await mgr.stop() }
    }
}

public struct ProximityView: View {
    @StateObject private var vm: ProximityViewModel
    public init(manager: ProximityManager) { _vm = StateObject(wrappedValue: ProximityViewModel(manager: manager)) }
    public var body: some View {
        List(vm.peers) { peer in
            HStack(spacing: 12) {
                if let bearing = peer.bearingDegrees {
                    Image(systemName: "arrow.up.circle.fill")
                        .rotationEffect(.degrees(bearing))
                        .foregroundColor(.accentColor)
                        .frame(width: 28, height: 28)
                        .accessibilityLabel("Direction \(Int(bearing)) degrees")
                        .accessibilityHint("Arrow points toward estimated peer heading; experimental feature")
                }
                VStack(alignment: .leading) {
                    Text(peer.friendID ?? short(peer.id)).font(.headline)
                    Text(label(for: peer.bucket)).font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                confidenceRing(conf: peer.confidence, bucket: peer.bucket)
            }
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 2) {
                if vm.peers.contains(where: { $0.bearingDegrees != nil }) {
                    Text("Direction is experimental & approximate")
                }
                Text("Not for safety-critical or navigation use.")
                }
                .font(.caption2)
                .padding(6)
                .frame(maxWidth: .infinity)
                .background(Color.secondary.opacity(0.1))
        }
    .overlay(Group { if vm.peers.isEmpty { Text("Searching for nearby users...").foregroundStyle(.secondary).accessibilityLabel("Searching for nearby users") } })
        .navigationTitle("Nearby")
        .onAppear { vm.start() }
        .onDisappear { vm.stop() }
    }
    private func short(_ id: String) -> String { String(id.prefix(6)) }
    private func label(for bucket: DistanceBucket) -> String {
        switch bucket { case .immediate: return "Immediate (<2m)"; case .near: return "Near (2-6m)"; case .far: return "Far (>6m)"; case .unknown: return "Unknown" }
    }
    @ViewBuilder private func confidenceRing(conf: Double, bucket: DistanceBucket) -> some View {
        let color: Color = switch bucket { case .immediate: .green; case .near: .blue; case .far: .orange; case .unknown: .gray }
        ZStack {
            Circle().stroke(lineWidth: 4).foregroundColor(color.opacity(0.2)).frame(width: 36, height: 36)
            Circle().trim(from: 0, to: conf).stroke(style: StrokeStyle(lineWidth: 4, lineCap: .round)).foregroundColor(color).frame(width: 36, height: 36).rotationEffect(.degrees(-90))
            Text("\(Int(conf * 100))").font(.caption2)
        }
        .accessibilityLabel("Confidence \(Int(conf*100)) percent")
    }
}

#if os(iOS)
#Preview {
    // Use factory to avoid direct BLE type references in Features
    let manager = ProximityManager.makeDefault()
    NavigationStack { ProximityView(manager: manager) }
}
#else
#Preview { NavigationStack { Text("Proximity not available on this platform") } }
#endif
