// SPDX-FileCopyrightText: 2026 Gentoo Authors
// SPDX-License-Identifier: GPL-3.0-or-later

#include <gio/gio.h>

#include "QGSettings.h"

#include <QDebug>

QGSettings::QGSettings(const QByteArray &schemaId, const QByteArray &path, QObject *parent)
    : QObject(parent)
{
    GSettingsSchemaSource *source = g_settings_schema_source_get_default();
    m_schema = g_settings_schema_source_lookup(source, schemaId.constData(), TRUE);
    if (!m_schema) {
        qWarning() << "QGSettings: schema not found:" << schemaId;
        return;
    }
    m_settings = g_settings_new_full(m_schema, nullptr,
                                     path.isEmpty() ? nullptr : path.constData());
    g_signal_connect(m_settings, "changed", G_CALLBACK(onChanged), this);
}

QGSettings::~QGSettings()
{
    if (m_settings)
        g_object_unref(m_settings);
    if (m_schema)
        g_settings_schema_unref(m_schema);
}

void QGSettings::onChanged(GSettings *, const gchar *key, gpointer userData)
{
    auto *self = static_cast<QGSettings *>(userData);
    Q_EMIT self->changed(QString::fromUtf8(key));
}

bool QGSettings::isSchemaInstalled(const QByteArray &schemaId)
{
    GSettingsSchemaSource *source = g_settings_schema_source_get_default();
    GSettingsSchema *schema = g_settings_schema_source_lookup(source, schemaId.constData(), TRUE);
    if (!schema)
        return false;
    g_settings_schema_unref(schema);
    return true;
}

QStringList QGSettings::keys() const
{
    QStringList result;
    if (!m_schema)
        return result;
    gchar **keys = g_settings_schema_list_keys(m_schema);
    for (gchar **it = keys; it && *it; ++it)
        result.append(QString::fromUtf8(*it));
    g_strfreev(keys);
    return result;
}

QVariant QGSettings::get(const QString &key) const
{
    if (!m_settings)
        return QVariant();

    GVariant *value = g_settings_get_value(m_settings, key.toUtf8().constData());
    if (!value)
        return QVariant();

    QVariant result;
    const gchar *type = g_variant_get_type_string(value);
    if (g_strcmp0(type, "b") == 0)
        result = QVariant(static_cast<bool>(g_variant_get_boolean(value)));
    else if (g_strcmp0(type, "i") == 0)
        result = QVariant(g_variant_get_int32(value));
    else if (g_strcmp0(type, "u") == 0)
        result = QVariant(g_variant_get_uint32(value));
    else if (g_strcmp0(type, "x") == 0)
        result = QVariant(static_cast<qlonglong>(g_variant_get_int64(value)));
    else if (g_strcmp0(type, "t") == 0)
        result = QVariant(static_cast<qulonglong>(g_variant_get_uint64(value)));
    else if (g_strcmp0(type, "d") == 0)
        result = QVariant(g_variant_get_double(value));
    else if (g_strcmp0(type, "s") == 0)
        result = QVariant(QString::fromUtf8(g_variant_get_string(value, nullptr)));
    else if (g_strcmp0(type, "as") == 0) {
        QStringList list;
        gsize count = 0;
        const gchar **items = g_variant_get_strv(value, &count);
        for (gsize i = 0; i < count; ++i)
            list.append(QString::fromUtf8(items[i]));
        g_free(items);
        result = QVariant(list);
    } else {
        gchar *printed = g_variant_print(value, TRUE);
        result = QVariant(QString::fromUtf8(printed));
        g_free(printed);
    }
    g_variant_unref(value);
    return result;
}

void QGSettings::set(const QString &key, const QVariant &value)
{
    if (!m_settings)
        return;

    GVariant *variant = nullptr;
    switch (value.typeId()) {
    case QMetaType::Bool:
        variant = g_variant_new_boolean(value.toBool());
        break;
    case QMetaType::Int:
    case QMetaType::UInt:
        variant = g_variant_new_int32(value.toInt());
        break;
    case QMetaType::LongLong:
    case QMetaType::ULongLong:
        variant = g_variant_new_int64(value.toLongLong());
        break;
    case QMetaType::Double:
        variant = g_variant_new_double(value.toDouble());
        break;
    case QMetaType::QStringList: {
        const QStringList list = value.toStringList();
        QList<QByteArray> raw;
        raw.reserve(list.size());
        for (const QString &s : list)
            raw.append(s.toUtf8());
        QVector<const gchar *> ptrs;
        ptrs.reserve(raw.size() + 1);
        for (const QByteArray &s : raw)
            ptrs.append(s.constData());
        ptrs.append(nullptr);
        variant = g_variant_new_strv(ptrs.constData(), -1);
        break;
    }
    default:
        variant = g_variant_new_string(value.toString().toUtf8().constData());
        break;
    }
    g_settings_set_value(m_settings, key.toUtf8().constData(), variant);
}
