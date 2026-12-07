# Watch the default path with NWPathMonitor

Netbar learns which connection the Mac is using from an `NWPathMonitor` in Apple's Network
framework. It doesn't poll, list interfaces, or read the routing table.

## Context

The question Netbar answers is "which connection is my traffic going over right now?", not
"which interfaces are up?". On a MacBook those differ all the time: plug in Ethernet and Wi-Fi
stays connected, so every interface-level signal, including the menu bar's own Wi-Fi icon,
still says Wi-Fi is on. What matters is the path macOS picks by default for outgoing traffic.

## Decision

- **One `NWPathMonitor` with no required interface type** (`Sources/Netbar/main.swift`, since
  [1.0.0](https://github.com/Kombuchelada/netbar/commit/db70d93)). It reports the path macOS
  uses by default for new outgoing connections.
- **Event-driven.** Its `pathUpdateHandler` runs whenever that path changes, on the main queue,
  and Netbar redraws the icon and the menu's first line from it.
- **The interface name** in the menu (for example `Ethernet (en7)`) is the name of the first
  entry in the path's `availableInterfaces`.

## Alternatives rejected

- **Polling on a timer**, with `getifaddrs`, `route get default` or SystemConfiguration. It
  costs wakeups when nothing has changed, lags behind a change by up to one interval, and means
  reimplementing which interface macOS prefers.
- **Listing the interfaces that are up.** That's the signal that's already misleading: Wi-Fi is
  up while Ethernet carries the traffic.
- **CoreWLAN or other Wi-Fi APIs.** They describe the Wi-Fi radio, not the route, and reading
  details such as the network name needs Location Services permission.

## Consequences

- The icon changes as soon as macOS switches paths, and an idle Netbar does no work.
- Netbar needs no entitlements and asks for no permissions.
- Netbar shows what macOS reports and nothing more. When the default path uses neither wired
  Ethernet nor Wi-Fi, Netbar says "other" ([0002](0002-classification-order.md)) rather than
  guessing what's underneath.
- `NWPath` can't be built in a test, so the decision has to be made from plain values to be
  testable. [#3](https://github.com/Kombuchelada/netbar/issues/3) is splitting it out that way.
