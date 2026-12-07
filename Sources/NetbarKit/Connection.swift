import Network

/// What the Mac is using for its internet traffic right now.
public enum Connection: Equatable, Sendable {
    case ethernet, wifi, other, offline

    public init(_ path: NWPath) {
        self.init(status: path.status, interfaceTypes: Set([.wiredEthernet, .wifi, .cellular, .loopback, .other].filter(path.usesInterfaceType)))
    }

    /// Decides from a path's status and the interface types it uses. Wired Ethernet wins
    /// over Wi-Fi, since a MacBook keeps Wi-Fi up while plugged in.
    public init(status: NWPath.Status, interfaceTypes: Set<NWInterface.InterfaceType>) {
        if status != .satisfied {
            self = .offline
        } else if interfaceTypes.contains(.wiredEthernet) {
            self = .ethernet
        } else if interfaceTypes.contains(.wifi) {
            self = .wifi
        } else {
            self = .other
        }
    }

    public var title: String {
        switch self {
        case .ethernet: "Ethernet"
        case .wifi: "Wi-Fi"
        case .other: "Other connection"
        case .offline: "No connection"
        }
    }

    public var symbol: String {
        switch self {
        case .ethernet: "cable.connector.horizontal"
        case .wifi: "wifi"
        case .other: "network"
        case .offline: "wifi.slash"
        }
    }

    /// The menu's first line: the title, followed by the interface name when there is one
    /// and the Mac is online.
    public func menuTitle(interface: String?) -> String {
        if let interface, self != .offline {
            "\(title) (\(interface))"
        } else {
            title
        }
    }
}
