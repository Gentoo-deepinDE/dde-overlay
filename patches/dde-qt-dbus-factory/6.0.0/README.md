# dde-qt-dbus-factory 6.0.0 -> Qt 6.12 WIP

Baseline: Deepin v23 Beta2, commit 8af4c63e1654ea5b208c47ae0d1bba32235738d0.

## Applied

- top-level `.pro`: only build `libdframeworkdbus`
- `libdframeworkdbus.pro`: C++17, drop `dtk_qmake`
- `generate_code.py`: use local Qt6 `qdbusxml2cpp-fix`
- `Qt::endl` fixes
- `QVariant(int, void*)` -> `QVariant(QMetaType(...), ...)`
- `QDBusMetaType::typeToSignature` / `demarshall` QMetaType fixes
- `tools/qdbusxml2cpp.cpp` ported to Qt6:
  - `QDBusMetaType::signatureToMetaType`
  - `QDBusIntrospection::Annotations` `.value(...).value`
  - `QChar` assignment fix
  - `Qt::endl`

The custom generator now compiles as Qt6 and runs; it emits the
`#include "types/..."` lines that were missing with the stock Qt6 tool.

## Current blocker

Generated proxy `.cpp` files call `registerQVariantMapMetaType()` but the
declaration from `types/qvariantmap.h` is not visible in some generated
translation units.  Add the type include to the generated `.cpp` (or move the
registration through a helper) and continue the build.

## Next

- fix generated-cpp include for `QVariantMap`
- finish `libdframeworkdbus` link
- turn this tree into a proper ebuild with the patch queue
