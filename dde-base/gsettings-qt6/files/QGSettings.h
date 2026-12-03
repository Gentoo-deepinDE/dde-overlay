// SPDX-FileCopyrightText: 2026 Gentoo Authors
// SPDX-License-Identifier: GPL-3.0-or-later
#pragma once

#include <glib.h>
#include <QObject>
#include <QStringList>
#include <QVariant>

typedef struct _GSettings GSettings;
typedef struct _GSettingsSchema GSettingsSchema;

class QGSettings : public QObject
{
    Q_OBJECT
public:
    QGSettings(const QByteArray &schemaId, const QByteArray &path = QByteArray(),
               QObject *parent = nullptr);
    ~QGSettings() override;

    static bool isSchemaInstalled(const QByteArray &schemaId);

    QStringList keys() const;
    QVariant get(const QString &key) const;
    void set(const QString &key, const QVariant &value);

Q_SIGNALS:
    void changed(const QString &key);

private:
    static void onChanged(GSettings *settings, const gchar *key, gpointer userData);

    GSettings *m_settings = nullptr;
    GSettingsSchema *m_schema = nullptr;
};
