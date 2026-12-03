# dde-qt-dbus-factory 6.0.0 Qt 6.12 port

Baseline: Deepin v23 Beta2, commit 8af4c63e1654ea5b208c47ae0d1bba32235738d0.

The patches in the ebuild's `files/` directory are the complete port.  No
upstream source is vendored here.

## Patch series

1. `0001-build-for-qt6.patch`
   - build only `libdframeworkdbus`
   - C++17, drop `dtk_qmake`
   - both are required because the Qt5-only helper pulled in DTK5 paths.

2. `0002-qdbusxml2cpp-qt6.patch`
   - port the private `qdbusxml2cpp-fix` tool from Qt 5 to Qt 6
   - `QDBusMetaType::signatureToMetaType`, `QMetaType`, `Qt::endl`,
     `QDBusIntrospection::Annotations::value(...).value`
   - keep this local tool: Qt 6's stock `qdbusxml2cpp` rejects several
     Deepin XML signatures and does not emit the custom `types/*.h` includes.

3. `0003-libdframeworkdbus-qt6.patch`
   - `endl` -> `Qt::endl`
   - `QVariant(int, void*)` -> `QVariant(QMetaType, void*)`
   - `QDBusMetaType` calls use `QMetaType`
   - rename the `QVariantMap` include guard: Qt 6's `QtCore/qvariantmap.h`
     already uses `QVARIANTMAP_H`, so the local type header was silently
     skipped.
   - make custom `operator==` / `operator!=` const and add missing ones;
     Qt 6's `QList` comparison requires const element comparison.

## Drop condition

Drop all three patches once upstream builds against Qt 6 without DTK5
qmake helpers and with the stock Qt 6 D-Bus code generator.
