/*
    SPDX-FileCopyrightText: 2025 J Shiva Shankar <jangamshiva2005@gmail.com>

    SPDX-License-Identifier: GPL-3.0-or-later
*/
#ifndef CREDENTIALSTORE_H
#define CREDENTIALSTORE_H

#include <QFuture>
#include <QObject>
#include <QString>

struct CredentialData {
    QString jid;
    QString password;
};

class CredentialStore : public QObject {
    Q_OBJECT

  public:
    explicit CredentialStore(QObject* parent = nullptr);
    QFuture<void> saveCredentials(const QString& jid, const QString& password);
    QFuture<CredentialData> loadCredentials();
    QFuture<void> clearCredentials();

  private:
    QString serviceName() const { return "MankalaNextGen"; }
    QString keyName() const { return "xmpp_data"; }
};

#endif
