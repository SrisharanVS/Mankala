/*
    SPDX-FileCopyrightText: 2025 Srisharan V S<srisharan.psgtech@gmail.com>

    SPDX-License-Identifier: GPL-3.0-or-later
*/

#ifndef ESTABLISH_XMPP_H
#define ESTABLISH_XMPP_H

#include "CredentialStore.h"
#include "SettingsManager.h"
#include <QFutureWatcher>
#include <QObject>
#include <QSettings>
#include <QXmppDiscoveryIq.h>
#include <QXmppDiscoveryManager.h>
#include <QXmppMessageReceiptManager.h>
#include <QXmppMucManager.h>
#include <QXmppQt6/QXmppClient.h>
#include <QXmppQt6/QXmppLogger.h>
#include <QXmppRegistrationManager.h>
#include <QXmppVCardIq.h>
#include <QXmppVCardManager.h>

struct Lobby {
    QString roomJid = "-1";
    QXmppMucRoom* room;
    QString player;
    QString board;
    bool isSender;
};

class EstablishXMPP : public QObject {
    Q_OBJECT
    Q_PROPERTY(QString currentJid READ currentJid NOTIFY currentJidChanged)
    Q_PROPERTY(QString displayName READ displayName NOTIFY displayNameChanged)
    Q_PROPERTY(QString avatarUrl READ avatarUrl NOTIFY avatarUrlChanged)
  public:
    explicit EstablishXMPP(QObject* parent = nullptr);
    QString currentJid() const;
    QString displayName() const;
    QString avatarUrl() const;
    Q_INVOKABLE void attemptAutoLogin();
    Q_INVOKABLE void establishConnection(const QString& location,
                                         const QString& username,
                                         const QString& passwd);
    Q_INVOKABLE void registerAccount(const QString& server,
                                     const QString& username,
                                     const QString& passwd);
    Q_INVOKABLE void logout();
    Q_INVOKABLE void checkCompliance(const QString& username,
                                     const QString& passwd);
    void finalizeCompliance();
    void setLocation(const QString& location);
    Q_INVOKABLE void sendGameInvite(const QString& toJid, const QString& player,
                                    const QString& board);
    void handleMessage(const QXmppMessage& message);
    Q_INVOKABLE void sendInviteResponse(const QString& responseMsg,
                                        const QString& to,
                                        const QString& player,
                                        const QString& board);
    QString generateJid(int length);
    void handleMucMessage(const QXmppMessage& msg);
    Q_INVOKABLE void sendGameMove(const QString& player,
                                  const QString& msgBody);
    // Q_INVOKABLE bool checkTurn(const QString &player);

  private:
    QXmppConfiguration config;
    QXmppClient* m_client;
    QString m_location;
    SettingsManager settings;
    QXmppMucManager* m_mucManager;
    QXmppRegistrationManager* m_regManager;
    QXmppClient* m_regClient;
    QXmppClient* m_complianceClient;
    Lobby currentLobby;
    QXmppMucRoom* room_ptr;
    int messageCounter = 0;
    int previousMoveIndex = 0;
    bool myTurn = false;
    CredentialStore* m_store;
    QString m_currentJid;
    QString m_displayName;
    QString m_avatarUrl;
    QString m_regUsername;
    QString m_regPassword;
    QString m_regServer;
    QString m_pendingLoginUsername;
    QString m_pendingLoginPassword;
    bool m_compMucFound;
    bool m_compPepFound;
    bool m_compMamFound;
    bool m_compServerInfoDone;
    bool m_compUserInfoDone;
    bool m_compItemsDone;
    int m_compPendingItemQueries;
    bool m_compFinalized;

  signals:
    void loginSucceeded(const QString& location);
    void loginFailed(const QString& reason);
    void loggedOut();
    void registrationSucceeded();
    void registrationFailed(const QString& reason);
    void complianceCheckResult(const QString& xepId, const QString& xepName,
                               bool passed);
    void complianceCheckComplete(bool allPassed);
    void complianceCheckError(const QString& reason);
    void gameInviteSent();
    void gameInviteReceived(const QString& msg, const QString& gameId,
                            const QString& player, const QString& board);
    void gameInviteAccepted(const QString& party, const QString& player,
                            const QString& board);
    void gameInviteRejected(const QString& party);
    void gameMoveReceived(const int move, const QString& player);
    void gameMoveSent(const int move, const QString& player);
    void notMyTurn();
    void currentJidChanged();
    void displayNameChanged();
    void avatarUrlChanged();
};

#endif // ESTABLISH_XMPP_H
