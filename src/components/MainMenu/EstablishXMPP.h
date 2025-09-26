#ifndef ESTABLISH_XMPP_H
#define ESTABLISH_XMPP_H

#include <QObject>
#include <QSettings>
#include <QXmppQt6/QXmppClient.h>
#include <QXmppQt6/QXmppLogger.h>
#include "SettingsManager.h"
#include <QXmppMessageReceiptManager.h>


class EstablishXMPP : public QObject
{
    Q_OBJECT
  public:
    explicit EstablishXMPP(QObject *parent = nullptr);
    Q_INVOKABLE void establishConnection(const QString &location, const QString& username, const QString& passwd);
    void setLocation(const QString &location);
    Q_INVOKABLE void sendGameInvite(const QString& toJid, const QString& player, const QString& board);
    void handleMessage(const QXmppMessage &message);
    Q_INVOKABLE void sendInviteResponse(const QString& responseMsg, const QString& to, const QString& player, const QString& board);

  private:
    QXmppConfiguration config;
    QXmppClient *m_client;
    QString m_location;
    SettingsManager settings;

  signals:
    void loginSucceeded(const QString &location);
    void loginFailed(const QString &reason);
    void gameInviteSent();
    void gameInviteReceived(const QString& msg, const QString& gameId, const QString& player, const QString& board);
    void gameInviteAccepted(const QString& party, const QString& player, const QString& board);
    void gameInviteRejected(const QString& party);
};

#endif // ESTABLISH_XMPP_H
