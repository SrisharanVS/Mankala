#ifndef ESTABLISH_XMPP_H
#define ESTABLISH_XMPP_H

#include <QObject>
#include <QSettings>
#include <QXmppQt6/QXmppClient.h>
#include <QXmppQt6/QXmppLogger.h>
#include "SettingsManager.h"
#include <QXmppMessageReceiptManager.h>
#include <QXmppMucManager.h>
#include <QFutureWatcher>
#include "CredentialStore.h"

struct Lobby {
    QString roomJid = "-1";
    QXmppMucRoom* room;
    QString player;
    QString board;
    bool isSender;
};

class EstablishXMPP : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString currentJid READ currentJid NOTIFY currentJidChanged)
  public:
    explicit EstablishXMPP(QObject *parent = nullptr);
    QString currentJid() const;
    Q_INVOKABLE void attemptAutoLogin();
    Q_INVOKABLE void establishConnection(const QString &location, const QString& username, const QString& passwd);
    void setLocation(const QString &location);
    Q_INVOKABLE void sendGameInvite(const QString& toJid, const QString& player, const QString& board);
    void handleMessage(const QXmppMessage &message);
    Q_INVOKABLE void sendInviteResponse(const QString& responseMsg, const QString& to, const QString& player, const QString& board);
    QString generateJid(int length);
    void handleMucMessage(const QXmppMessage &msg);
    Q_INVOKABLE void sendGameMove(const QString &player, const QString &msgBody);
    // Q_INVOKABLE bool checkTurn(const QString &player);

  private:
    QXmppConfiguration config;
    QXmppClient *m_client;
    QString m_location;
    SettingsManager settings;
    QXmppMucManager *m_mucManager;
    Lobby currentLobby;
    QXmppMucRoom* room_ptr;
    int messageCounter = 0;
    int previousMoveIndex = 0;
    bool myTurn = false;
    CredentialStore *m_store;
    QString m_currentJid;

  signals:
    void loginSucceeded(const QString &location);
    void loginFailed(const QString &reason);
    void gameInviteSent();
    void gameInviteReceived(const QString& msg, const QString& gameId, const QString& player, const QString& board);
    void gameInviteAccepted(const QString& party, const QString& player, const QString& board);
    void gameInviteRejected(const QString& party);
    void gameMoveReceived(const int move, const QString& player);
    void gameMoveSent(const int move, const QString& player);
    void notMyTurn();
    void currentJidChanged();
};

#endif // ESTABLISH_XMPP_H
