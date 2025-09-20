import Foundation
import Network

public protocol NetworkMonitoring: Sendable {
    func start()
    func cancel()
    var isOnline: Bool { get }
}

public protocol NWPathMonitoring {
    var pathUpdateHandler: ((NWPath) -> Void)? { get set }
    func start(queue: DispatchQueue)
    func cancel()
}

extension NWPathMonitor: NWPathMonitoring {}

public final class NetworkMonitor: NetworkMonitoring {
    private var monitor: NWPathMonitoring
    private let queue: DispatchQueue
    private(set) public var isOnline: Bool = true
    private let onStatusChange: @Sendable (Bool) -> Void
    public init(monitor: NWPathMonitoring = NWPathMonitor(),
                queue: DispatchQueue = DispatchQueue(label: "net.monitor"),
                onStatusChange: @escaping @Sendable (Bool) -> Void = { _ in}) {
        self.monitor = monitor
        self.queue = queue
        self.onStatusChange = onStatusChange
        Log.debug("NetworkMonitor initialized", category: .network)
    }
    public func start() {
    Log.debug("NetworkMonitor start", category: .network)
        monitor.pathUpdateHandler = { [weak self] path in
        guard let self else { return }
        let online = path.status == .satisfied
        if online != self.isOnline {
            self.isOnline = online
            Log.info("Network status changed online=\(online)", category: .network)
            DispatchQueue.main.async { [self.onStatusChange(online)] }
            }
        }
        monitor.start(queue: queue)
    }
    public func cancel() { monitor.cancel() }
    deinit { monitor.cancel() }
}
