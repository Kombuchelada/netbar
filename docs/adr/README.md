# Design decisions

Short records of the decisions that shape Netbar: the context, what was decided, the
alternatives rejected, and the consequences. Each one links the commit or pull request it came
from.

| # | Decision |
| --- | --- |
| [0001](0001-nwpathmonitor.md) | Watch the default path with `NWPathMonitor` instead of polling interfaces |
| [0002](0002-classification-order.md) | Ethernet wins over Wi-Fi, anything else is "other", unsatisfied is offline |
| [0003](0003-one-small-appkit-app.md) | One small AppKit app with no dependencies, built with SwiftPM and a script |
| [0004](0004-signed-notarized-distribution.md) | Signed, notarized releases through Homebrew, a .pkg and a zip |

Netbar 1.0.0 came before these records, so 0001 to 0003 were written afterwards from the code
and its history. Their "alternatives rejected" are the options the design rules out, not a
debate that was written down at the time.

To add one, take the next number and keep it short. A decision earns a record when it's hard
to undo, would surprise a reader of the code, and came from a real trade-off.
