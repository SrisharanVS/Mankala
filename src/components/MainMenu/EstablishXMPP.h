#ifndef ESTABLISH_XMPP_H
#define ESTABLISH_XMPP_H

#include <QObject>
#include <QSettings>
#include <QXmppQt6/QXmppClient.h>
#include <QXmppQt6/QXmppLogger.h>
#include "SettingsManager.h"


class EstablishXMPP : public QObject
{
    Q_OBJECT
  public:
    explicit EstablishXMPP(QObject *parent = nullptr);
    Q_INVOKABLE void establishConnection(const QString &location, const QString& username, const QString& passwd);
    void setLocation(const QString &location);

  private:
    QXmppConfiguration config;
    QXmppClient *m_client;
    QString m_location;
    SettingsManager settings;

  signals:
    void loginSucceeded(const QString &location);
    void loginFailed(const QString &reason);
};

#endif // ESTABLISH_XMPP_H
