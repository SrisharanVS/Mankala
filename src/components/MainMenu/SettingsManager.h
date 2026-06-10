/*
    SPDX-FileCopyrightText: 2025 Srisharan V S<srisharan.psgtech@gmail.com>

    SPDX-License-Identifier: GPL-3.0-or-later
*/

#ifndef SETTINGS_MANAGER_H
#define SETTINGS_MANAGER_H

#include <QObject>
#include <QSettings>
#include <QtQml/qqmlregistration.h>
#ifdef HAVE_QXMPP
#include <QXmppConfiguration.h>
#endif

class SettingsManager : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QString username READ getUsername NOTIFY usernameChanged)
  public:
    explicit SettingsManager(QObject* parent = nullptr);

    Q_INVOKABLE void saveCredentials(const QString& username,
                                     const QString& password);
#ifdef HAVE_QXMPP
    Q_INVOKABLE void saveCredentials(const QXmppConfiguration config);
#endif
    Q_INVOKABLE QString getUsername();
    Q_INVOKABLE QString getPassword();
  signals:
    void usernameChanged();
};

#endif // SETTINGS_MANAGER_H
