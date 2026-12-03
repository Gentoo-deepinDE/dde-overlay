TARGET = qdbusxml2cpp-fix

TEMPLATE = app
QT += core dbus-private

SOURCES += qdbusxml2cpp.cpp

DESTDIR = /tmp/opencode/dde-qtdbus-qt6/bin/

CONFIG += c++11


host_sw_64 {
    QMAKE_CXXFLAGS += -mieee
}
