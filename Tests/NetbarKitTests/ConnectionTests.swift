import AppKit
import Network
import NetbarKit
import Testing

@Test(
    arguments: [
        // Anything that isn't satisfied is offline, whatever interfaces the path lists.
        (.unsatisfied, [], .offline),
        (.unsatisfied, [.wiredEthernet, .wifi], .offline),
        (.requiresConnection, [.wifi], .offline),
        // Wired Ethernet wins over Wi-Fi when the path uses both, and either wins over another
        // interface (a VPN tunnel) on the same path.
        (.satisfied, [.wiredEthernet, .wifi], .ethernet),
        (.satisfied, [.wiredEthernet], .ethernet),
        (.satisfied, [.wiredEthernet, .other], .ethernet),
        (.satisfied, [.wifi], .wifi),
        (.satisfied, [.wifi, .other], .wifi),
        // Neither (a VPN, iPhone USB, cellular) is some other connection.
        (.satisfied, [.other], .other),
        (.satisfied, [.cellular], .other),
        (.satisfied, [], .other),
    ] as [(NWPath.Status, Set<NWInterface.InterfaceType>, Connection)])
func ethernetBeatsWiFiBeatsOtherAndUnsatisfiedIsOffline(
    status: NWPath.Status, interfaceTypes: Set<NWInterface.InterfaceType>, expected: Connection
) {
    #expect(Connection(status: status, interfaceTypes: interfaceTypes) == expected)
}

/// The README's icon table, with the title the menu bar tooltip and menu show for each icon.
@Test(arguments: [
    (Connection.ethernet, "cable.connector.horizontal", "Ethernet"),
    (.wifi, "wifi", "Wi-Fi"),
    (.other, "network", "Other connection"),
    (.offline, "wifi.slash", "No connection"),
])
func eachCaseHasTheREADMEsSymbolAndTitle(connection: Connection, symbol: String, title: String) {
    #expect(connection.symbol == symbol)
    #expect(connection.title == title)
    // A misspelled symbol name would leave the menu bar icon blank (checked on the running macOS).
    #expect(NSImage(systemSymbolName: connection.symbol, accessibilityDescription: nil) != nil)
}

@Test(
    arguments: [
        (.ethernet, "en7", "Ethernet (en7)"),
        (.wifi, "en0", "Wi-Fi (en0)"),
        (.other, nil, "Other connection"),
        (.offline, "en0", "No connection"),
    ] as [(Connection, String?, String)])
func menuShowsTheInterfaceOnlyWhenOnline(connection: Connection, interface: String?, expected: String) {
    #expect(connection.menuTitle(interface: interface) == expected)
}
