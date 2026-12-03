# dde-qt-dbus-factory 6.0.0 -> Qt 6.12 WIP

Baseline: Deepin v23 Beta2, commit 8af4c63e1654ea5b208c47ae0d1bba32235738d0.

This tree is the locally modified 6.0.0 source.  It is not an ebuild yet.

## Applied so far

- top-level `.pro`: build only `libdframeworkdbus`
- `libdframeworkdbus.pro`: C++17, drop `dtk_qmake`
- `generate_code.py`: use Qt 6 `qdbusxml2cpp`
- `Qt::endl` fixes
- `QVariant(int, void*)` -> `QVariant(QMetaType(...), ...)`
- `QDBusMetaType::typeToSignature` / `demarshall` QMetaType fixes

## Current blockers

1. Qt 6 `qdbusxml2cpp` rejects several legacy XML signatures:
   - `a{i}`
   - `(ssssxx)`
   - `(a(isbssssssllddddsss))`
   - `(sssssbxxss(ssssssssssss))))`
2. Generated headers do not include the custom type headers:
   - `AreaList`
   - `AudioPort`
   - `AudioPortList`
3. `com.deepin.daemon.Authenticate` generates a method named the same as its class:
   - `inline QDBusPendingReply<QString> Authenticate(...)`
   - C++ rejects this as a constructor with a return type.
4. The original patched `qdbusxml2cpp-fix` tool is still Qt5-based.
   Porting that tool to Qt6 private APIs is the cleanest fix for 1-3.

## Next

- Port `tools/qdbusxml2cpp` to Qt6, or patch `generate_code.py` to:
  - skip/repair invalid XML
  - emit `#include "types/<name>.h"` from `QtTypeName` annotations
  - rename colliding methods
- Then build with `qmake6` and turn the tree into an ebuild.
