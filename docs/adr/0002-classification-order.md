# Ethernet wins, then Wi-Fi, then "other"

Netbar sorts the default path into one of four states, checked in a fixed order: offline,
Ethernet, Wi-Fi, other.

## Context

The default path ([0001](0001-nwpathmonitor.md)) can use more than one interface type, and it
can be unusable even while interfaces are up. Netbar has one small icon to answer one
question, so every path has to land in exactly one state, and the order of the checks decides
which.

## Decision

`Connection.init(_ path: NWPath)` in `Sources/Netbar/main.swift`, since
[1.0.0](https://github.com/Kombuchelada/netbar/commit/db70d93):

1. **Not `.satisfied` → offline** (`wifi.slash`, "No connection"). An unsatisfied path can't
   carry traffic, whatever interfaces it mentions. `.requiresConnection` counts as offline too.
2. **Uses wired Ethernet → Ethernet** (`cable.connector.horizontal`). Checked before Wi-Fi, so
   a path that could use both shows Ethernet.
3. **Uses Wi-Fi → Wi-Fi** (`wifi`).
4. **Anything else that's satisfied → other** (`network`, "Other connection"). A VPN doesn't
   land here: with Tailscale connected, the default path still reports the physical
   interface underneath, so Netbar shows Ethernet or Wi-Fi.

The menu's first line adds the interface name, for example `Ethernet (en7)`, except when
offline or when there's no name.

## Alternatives rejected

- **Wi-Fi first.** Wi-Fi stays connected when a cable goes in, so a path that could use both
  would always read Wi-Fi: the exact confusion Netbar exists to clear up.
- **More states** (cellular, loopback, a separate VPN state). Each one is another icon to tell
  apart at menu bar size. "Other" says what matters: neither Ethernet nor Wi-Fi.
- **Showing several interfaces at once.** One icon for one answer. The menu has room for the
  interface name, and that's enough.

## Consequences

- The four states and their SF Symbols are a contract: the README's table documents them, and
  users learn the shapes. The states differ by shape, not colour, because the icon is a
  template image.
- Changing the order changes what users see on an ordinary dock-and-Wi-Fi setup, so it needs a
  new record here.
- [#8](https://github.com/Kombuchelada/netbar/pull/8) moved this decision onto plain values
  (the path status and the interface types in use), with a test for each branch, including
  Ethernet and Wi-Fi each winning over a tunnel on the same path, and a test that every symbol
  exists on the running macOS.
