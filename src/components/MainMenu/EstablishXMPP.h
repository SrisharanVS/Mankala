#ifndef ESTABLISH_XMPP_H
#define ESTABLISH_XMPP_H

#include <QObject>
#include <QSettings>
#include <QTimer>
#include <QDateTime>
#include <QHash>
#include <QXmppQt6/QXmppClient.h>
#include <QXmppQt6/QXmppLogger.h>
#include "SettingsManager.h"
#include <QXmppMessageReceiptManager.h>
#include <QXmppMucManager.h>
#include <QXmppRosterManager.h>

struct PendingInvite {
    QString gameId;
    QString toJid;
    QString player;
    QString board;
    QDateTime sentAt;
    QTimer* timeoutTimer;
    bool isValid;
};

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
  public:
    explicit EstablishXMPP(QObject *parent = nullptr);
    Q_INVOKABLE void establishConnection(const QString &location, const QString& username, const QString& passwd);
    void setLocation(const QString &location);
    Q_INVOKABLE void sendGameInvite(const QString& toJid, const QString& player, const QString& board);
    void handleMessage(const QXmppMessage &message);
    Q_INVOKABLE void sendInviteResponse(const QString& responseMsg, const QString& to, const QString& player, const QString& board, const QString& gameId);
    QString generateJid(int length);
    void handleMucMessage(const QXmppMessage &msg);
    Q_INVOKABLE void sendGameMove(const QString &player, const QString &msgBody);
    // Q_INVOKABLE bool checkTurn(const QString &player);
    void handleRoster();
    Q_INVOKABLE void leaveMuc();

  private:
    // Invite Management
    QHash<QString, PendingInvite*> pendingInvites;
    QHash<QString, QPair<QString, qint64>> receivedInvites;
    QHash<QString, qint64> processedMessageIds;
    
    // XMPP Core
    QXmppConfiguration config;
    QXmppClient *m_client;
    QString m_location;
    SettingsManager settings;
    QXmppMucManager *m_mucManager;
    QXmppRosterManager* m_roster;
    
    // Game Session
    Lobby currentLobby;
    QXmppMucRoom* room_ptr;
    int messageCounter = 0;
    int previousMoveIndex = 0;
    bool myTurn = false;
    
    // Helper Methods
    void handleInviteTimeout(const QString& gameId);
    bool isInviteValid(const QString& gameId);
    void cleanupInvite(const QString& gameId);
    void markInviteReceived(const QString& gameId, const QString& fromJid, qint64 sentTimestamp);
    bool isReceivedInviteValid(const QString& gameId);
    bool isMessageProcessed(const QString& messageId);
    void markMessageProcessed(const QString& messageId);

  signals:
    void loginSucceeded(const QString &location);
    void loginFailed(const QString &reason);
    void gameInviteSent();
    void gameInviteReceived(const QString& msg, const QString& gameId, const QString& player, const QString& board);
    void gameInviteAccepted(const QString& party, const QString& player, const QString& board);
    void gameInviteRejected(const QString& party);
    void gameInviteTimedOut(const QString& toJid);
    void gameMoveReceived(const int move, const QString& player);
    void gameMoveSent(const int move, const QString& player);
    void notMyTurn();
    void leftMatch();
};

#endif // ESTABLISH_XMPP_H
