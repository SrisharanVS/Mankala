#include <QObject>
#include <QSettings>
#include <QXmppQt6/QXmppClient.h>
#include <QXmppQt6/QXmppLogger.h>
#include "EstablishXMPP.h"
#include "SettingsManager.h"
#include <QXmppMessage.h>
#include <QDomElement>
#include <QUuid>
#include <iostream>
#include <QXmppMessageReceiptManager.h>
#include <QXmppMucManager.h>
#include <QTimer>

EstablishXMPP::EstablishXMPP(QObject *parent)
    : QObject(parent), room_ptr(nullptr) {
    m_client = new QXmppClient(this);
    auto *receipts = m_client->findExtension<QXmppMessageReceiptManager>();
    if (!receipts) {
        receipts = new QXmppMessageReceiptManager;
        m_client->addExtension(receipts);
    }
    m_mucManager = new QXmppMucManager;
    m_client->addExtension(m_mucManager);
    m_roster = m_client->findExtension<QXmppRosterManager>();
    m_client->addExtension(m_roster);
    // m_mucManager->setAutoJoinRooms(true);
    // m_mucManager->setAutoCreateRooms(true);
    // m_mucManager->setAutoCreateInvitations(true);

    // const QString username = settings.getUsername();
    // const QString passwd = settings.getPassword();
    // establishConnection("fromLoadingScreen", username, passwd);
    connect(m_client, &QXmppClient::connected, this, [this]() {
        emit loginSucceeded(m_location);
        settings.saveCredentials(config);
        std::cout << "Connected to server" << std::endl;
    });

    connect(m_client, &QXmppClient::disconnected, this, [this]() {
        emit loginFailed("Disconnected from server (possible invalid credentials)");
    });

    connect(m_client, &QXmppClient::error, this, [this](QXmppClient::Error err) {
        switch (err) {
        case QXmppClient::SocketError:
            emit loginFailed("Network error: cannot reach server");
            break;
        case QXmppClient::KeepAliveError:
            emit loginFailed("Connection lost (keep-alive failed)");
            break;
        case QXmppClient::XmppStreamError:
            emit loginFailed("Stream error (check server settings)");
            break;
        default:
            emit loginFailed("Unknown XMPP error");
        }
        m_client->disconnectFromServer();
    });

    connect(m_client, &QXmppClient::messageReceived,
            this, &EstablishXMPP::handleMessage);
    connect(m_roster, &QXmppRosterManager::rosterReceived,
            this, &EstablishXMPP::handleRoster);
}

void EstablishXMPP::setLocation(const QString& location) {
    m_location = location;
}

void EstablishXMPP::establishConnection(const QString& location, const QString& username, const QString& passwd) {
    m_client->disconnectFromServer();
    setLocation(location);

    // QString username = SettingsManager::getUsername();
    // QString passwd = SettingsManager::getPassword();
    std::cout << "USER: " << username.toStdString() << " " << "PASSWD: " << passwd.toStdString() << std::endl;
    config.setJid(username);
    config.setPassword(passwd);
    config.setResource("mankala");
    config.setIgnoreSslErrors(true);
    m_client->logger()->setLoggingType(QXmppLogger::NoLogging);
    m_client->connectToServer(config);

}

void EstablishXMPP::sendGameInvite(const QString& toJid, const QString& player, const QString& board) {
    std::cout << "to: " << toJid.toStdString() << " " << "player: " << player.toStdString() << " " << "board: " << board.toStdString() << std::endl;
    
    // Generate unique game ID
    QString gameId = QUuid::createUuid().toString(QUuid::WithoutBraces);
    
    // Create pending invite structure
    PendingInvite* invite = new PendingInvite();
    invite->gameId = gameId;
    invite->toJid = toJid;
    invite->player = player;
    invite->board = board;
    invite->sentAt = QDateTime::currentDateTime();
    invite->isValid = true;
    
    // Create 10-second timeout timer
    invite->timeoutTimer = new QTimer(this);
    invite->timeoutTimer->setSingleShot(true);
    invite->timeoutTimer->setInterval(10000); // 10 seconds
    
    connect(invite->timeoutTimer, &QTimer::timeout, this, [this, gameId]() {
        handleInviteTimeout(gameId);
    });
    
    // Store the pending invite
    pendingInvites[gameId] = invite;
    
    // Start the timeout timer
    invite->timeoutTimer->start();
    
    // Create and send XMPP message
    QXmppMessage msg;
    msg.setTo(toJid);
    msg.setType(QXmppMessage::Normal);
    msg.setId(gameId); // Use gameId as message ID for tracking

    QXmppElement ext;
    ext.setTagName("mankala");
    ext.setAttribute("xmlns", "urn:xmpp:mankala:invite");

    QXmppElement idElem;
    idElem.setTagName("gameId");
    idElem.setValue(gameId);
    ext.appendChild(idElem);

    QXmppElement playerElem;
    playerElem.setTagName("player");
    playerElem.setValue(player);
    ext.appendChild(playerElem);

    QXmppElement boardElem;
    boardElem.setTagName("board");
    boardElem.setValue(board);
    ext.appendChild(boardElem);
    
    // Add timestamp to the invite for accurate expiry calculation
    QXmppElement timestampElem;
    timestampElem.setTagName("timestamp");
    timestampElem.setValue(QString::number(invite->sentAt.toMSecsSinceEpoch()));
    ext.appendChild(timestampElem);
    
    msg.setExtensions(QXmppElementList() << ext);
    std::cout << "Marking message as processed: " << gameId.toStdString() << std::endl;
    markMessageProcessed(gameId);
    m_client->sendPacket(msg);
    emit gameInviteSent();
    
    std::cout << "Invite sent with gameId: " << gameId.toStdString() 
              << " at timestamp: " << invite->sentAt.toMSecsSinceEpoch()
              << " - will timeout in 10 seconds" << std::endl;
    
    
}

void EstablishXMPP::handleMessage(const QXmppMessage &msg) {
    // Filter out self-messages (messages sent by this client)
    QString currentJid = m_client->configuration().jid();
    QString fromJid = msg.from().section('/', 0, 0); // Remove resource part
    
    if (fromJid == currentJid) {
        std::cout << "Ignoring self-message from: " << msg.from().toStdString() << std::endl;
        return;
    }

    // Check for duplicate messages using message ID
    QString messageId = msg.id();
    if (!messageId.isEmpty() && isMessageProcessed(messageId)) {
        std::cout << "Ignoring duplicate message ID: " << messageId.toStdString() << std::endl;
        return;
    }

    if (msg.stamp().isValid() &&
        msg.stamp().secsTo(QDateTime::currentDateTimeUtc()) > 5) {
        std::cout << "Ignoring archived message from: "
                  << msg.from().toStdString()
                  << " stamp: " << msg.stamp().toString(Qt::ISODate).toStdString()
                  << std::endl;
        return;
    }

    std::cout << "LIVE MESSAGE from: "
              << msg.from().toStdString()
              << " body: " << msg.body().toStdString()
              << " messageId: " << messageId.toStdString()
              << std::endl;

    if (msg.extensions().isEmpty()) {
        std::cout << "FALLBACK" << std::endl << std::flush;
        return;
    }
    QString gameId = QUuid::createUuid().toString(QUuid::WithoutBraces);

    for (const QXmppElement &ext : msg.extensions()) {
        if (ext.tagName() == "mankala" && ext.attribute("xmlns") == "urn:xmpp:mankala:invite")
        {
            QXmppElement gameIdElem = ext.firstChildElement("gameId");
            QString gameId;
            if (!gameIdElem.isNull()) {
                gameId = gameIdElem.value();
            }

            QXmppElement playerElem = ext.firstChildElement("player");
            QString player;
            if (!playerElem.isNull()) {
                player = playerElem.value();
            }

            QXmppElement boardElem = ext.firstChildElement("board");
            QString board;
            if (!boardElem.isNull()) {
                board = boardElem.value();
            }
            
            QXmppElement timestampElem = ext.firstChildElement("timestamp");
            qint64 sentTimestamp = 0;
            if (!timestampElem.isNull()) {
                sentTimestamp = timestampElem.value().toLongLong();
            } else {
                sentTimestamp = QDateTime::currentMSecsSinceEpoch();
            }

            QString fullFrom = msg.from();
            QString from = fullFrom.section('/', 0, 0);
            
            qint64 currentTime = QDateTime::currentMSecsSinceEpoch();
            qint64 elapsedMs = currentTime - sentTimestamp;
            
            if (elapsedMs > 10000) {
                std::cout << "Ignoring expired invite - gameId: " << gameId.toStdString() 
                          << " elapsed: " << elapsedMs << "ms" << std::endl;
                return;
            }
            
            markInviteReceived(gameId, from, sentTimestamp);
            
            std::cout << "Game invite received - gameId: " << gameId.toStdString() 
                      << " elapsed since sent: " << elapsedMs << "ms" << std::endl;
            emit gameInviteReceived(from, gameId, player, board);
        }

        else if(ext.tagName() == "mankala" && ext.attribute("xmlns") == "urn:xmpp:mankala:inviteAccepted") {
            QXmppElement playerElem = ext.firstChildElement("player");
            QXmppElement boardElem = ext.firstChildElement("board");
            QXmppElement idElem = ext.firstChildElement("gameId");
            QString gameId;
            if (!idElem.isNull()) {
                gameId = idElem.value();
            }
            
            if (!isInviteValid(gameId)) {
                std::cout << "Ignoring invite acceptance - invite expired or invalid: " 
                          << gameId.toStdString() << std::endl;
                return;
            }
            
            std::cout << "GAME ID: " << gameId.toStdString() << std::endl << std::flush;
            QString player;
            if (!playerElem.isNull()) {
                player = playerElem.value();
            }
            QString board;
            if (!boardElem.isNull()) {
                board = boardElem.value();
            }
            if(player == "Player 1") {
                currentLobby.player = "Player 2";
            }
            else if(player == "Player 2") {
                currentLobby.player = "Player 1";
            }
            std::cout << "PLAYER: " << player.toStdString() << std::endl << std::flush;
            
            cleanupInvite(gameId);
            
            QString roomJid = gameId + "@conference.xmpp.jp";
            std::cout << "Joining room: " << roomJid.toStdString() << std::endl;
            
                room_ptr = m_mucManager->addRoom(roomJid);
                room_ptr->setNickName(currentLobby.player);
                room_ptr->join();
                connect(room_ptr, &QXmppMucRoom::left, this, [this]() {
                    std::cout << "You left the room: " << room_ptr->jid().toStdString() << std::endl;
                    // You can clean up your room pointer here if needed
                });
                connect(room_ptr, &QXmppMucRoom::kicked, this, [this](const QString &jid, const QString &reason){
                    std::cout << "Kicked from room: " << room_ptr->jid().toStdString()
                    << ", by: " << jid.toStdString()
                    << ", reason: " << reason.toStdString() << std::endl;
                });
                connect(room_ptr, &QXmppMucRoom::messageReceived,
                        this, &EstablishXMPP::handleMucMessage);
                connect(room_ptr, &QXmppMucRoom::joined, this,
                        [this, player, board]() {
                            std::cout << "Joined room: " << room_ptr->jid().toStdString();
                            std::cout << "room: " << room_ptr << std::endl;
                            if(room_ptr->isJoined()) {
                                std::cout << "STILL JOINED" << std::endl << std::flush;
                            }
                            emit gameInviteAccepted("Sender", currentLobby.player, board);
                        });
            currentLobby.roomJid = roomJid;
            currentLobby.board = board;
            currentLobby.isSender = true;
        }

        else if(ext.tagName() == "mankala" && ext.attribute("xmlns") == "urn:xmpp:mankala:inviteRejected") {
            QXmppElement playerElem = ext.firstChildElement("player");
            QString player;
            if (!playerElem.isNull()) {
                player = playerElem.value();
            }
            emit gameInviteRejected("sender");
        }
    }
}

void EstablishXMPP::sendInviteResponse(const QString& responseMsg, const QString& to, const QString& player, const QString& board, const QString& gameId) {
    std::cout << "Sending response" << std::endl;
    std::cout << "To: " << to.toStdString() << " " << "Response: " << responseMsg.toStdString() << " " << "Player: " << player.toStdString() << " GameId: " << gameId.toStdString() << std::endl;
    
    if (!isReceivedInviteValid(gameId)) {
        std::cout << "Invite expired or not found - gameId: " << gameId.toStdString() << std::endl;
        return;
    }
    
    if (receivedInvites[gameId].first != to) {
        std::cout << "Invite sender mismatch" << std::endl;
        return;
    }
    
    QXmppMessage response;
    response.setTo(to);
    response.setType(QXmppMessage::Normal);
    response.setId(gameId + "_response");
    
    QXmppElement ext;
    ext.setTagName("mankala");
    
    QXmppElement idElem;
    idElem.setTagName("gameId");
    idElem.setValue(gameId);
    ext.appendChild(idElem);

    QXmppElement playerElem;
    playerElem.setTagName("player");
    playerElem.setValue(player);
    ext.appendChild(playerElem);

    QXmppElement boardElem;
    boardElem.setTagName("board");
    boardElem.setValue(board);
    ext.appendChild(boardElem);
    response.setBody("GAME INVITE RESPONSE");
    markMessageProcessed(gameId + "_response");
    std::cout << "Marked message as processed: " << gameId.toStdString() + "_response" << std::endl;
    if(responseMsg == "Accept Invite") {
        ext.setAttribute("xmlns", "urn:xmpp:mankala:inviteAccepted");
        response.setExtensions(QXmppElementList() << ext);
        
        m_client->sendPacket(response);
        std::cout << "Accepted Invite -> Response Sent" << std::endl << std::flush;
        
        QString roomJid = gameId + "@conference.xmpp.jp";
        room_ptr = m_mucManager->addRoom(roomJid);
        room_ptr->setNickName(player);
        room_ptr->join();
        connect(room_ptr, &QXmppMucRoom::joined, this,
                [this, player, board]() {
                    std::cout << "Joined room: " << room_ptr->jid().toStdString();
                    currentLobby.room = room_ptr;
                    std::cout << "room: " << room_ptr << std::endl;
                    std::cout << "currentLobby.room: " << currentLobby.room << std::endl << std::flush;
                    connect(room_ptr, &QXmppMucRoom::messageReceived,
                            this, &EstablishXMPP::handleMucMessage);
                    emit gameInviteAccepted("Receiver", player, board);
                });
        currentLobby.roomJid = roomJid;
        currentLobby.board = board;
        currentLobby.player = player;
        currentLobby.isSender = true;
        
        receivedInvites.remove(gameId);
    }
    else if(responseMsg == "Reject Invite") {
        ext.setAttribute("xmlns", "urn:xmpp:mankala:inviteRejected");
        response.setExtensions(QXmppElementList() << ext);
        m_client->sendPacket(response);
        
        receivedInvites.remove(gameId);
        emit gameInviteRejected("Receiver");
    }
}

void EstablishXMPP::handleMucMessage(const QXmppMessage &msg) {
    if (room_ptr && msg.from().contains(room_ptr->nickName())) {
        std::cout << "Ignoring self-message in MUC from: " << msg.from().toStdString() << std::endl;
        return;
    }

    std::cout << "LIVE MUC MESSAGE from: "
              << msg.from().toStdString()
              << " body: " << msg.body().toStdString()
              << std::endl;
    std::cout << "MSG BODY IN INT: " << msg.body().toInt() << std::endl << std::flush;
    std::cout << "MSG COUNTER: " << messageCounter << std::endl << std::flush;
    for (const QXmppElement &ext : msg.extensions()) {
        if (ext.tagName() == "mankala" && ext.attribute("xmlns") == "urn:xmpp:mankala:gameMove")
        {
            QXmppElement moveIndexElem = ext.firstChildElement("index");
            QString moveIndex;
            if (!moveIndexElem.isNull()) {
                moveIndex = moveIndexElem.value();
            }
            int move = msg.body().toInt();
            if(messageCounter + 1 == moveIndex.toInt()) {
                std::cout << "A valid move has been received" << std::endl;
                messageCounter++;
                myTurn = true;
                QString player;
                if(currentLobby.player == "Player 1") {
                    player = "Player 2";
                }
                else if(currentLobby.player == "Player 2") {
                    player = "Player 1";
                }
                emit gameMoveReceived(move, player);
            }
            else {
                std::cout << "Same Move echoed" << std::endl;

            }
        }
    }
}

void EstablishXMPP::sendGameMove(const QString &player, const QString &msgBody) {
    // std::cout << "INSIDE sendGameMove" << std::endl << std::flush;
    std::cout << "Room: " << &room_ptr << std::endl << std::flush;
    if ( myTurn || (player == "Player 1" && messageCounter == 0)) {
        QXmppMessage move;
        move.setTo(currentLobby.roomJid);
        move.setType(QXmppMessage::GroupChat);
        move.setBody(msgBody);
        QXmppElement ext;
        ext.setTagName("mankala");
        ext.setAttribute("xmlns","urn:xmpp:mankala:gameMove");
        QXmppElement moveIndex;
        moveIndex.setTagName("index");
        messageCounter++;
        moveIndex.setValue(QString::number(messageCounter));
        ext.appendChild(moveIndex);
        move.setExtensions(QXmppElementList() << ext);
        move.setBody(msgBody);
        m_client->sendPacket(move);
        myTurn = false;
        emit gameMoveSent(msgBody.toInt(), player);
        std::cout << player.toStdString() << "-" << "sent: " << msgBody.toStdString() << std::endl;
    } else {
        std::cout << player.toStdString() << "tried to send, but it’s not their turn!" << std::endl;
        emit notMyTurn();
    }
}

void EstablishXMPP::handleRoster() {
    QStringList roster = m_roster->getRosterBareJids();
    std::cout << "Roster size: " << roster.size() << std::endl;

    for (const QString &jid : roster) {
        std::cout << "Contact JID: " << jid.toStdString() << std::endl;

        QXmppRosterIq::Item entry = m_roster->getRosterEntry(jid);

        std::cout << "  Name: " << entry.name().toStdString() << std::endl;
        std::cout << "  Subscription type: " << entry.subscriptionType() << std::endl;

        std::cout << "  Groups: ";
        for (const QString &group : entry.groups()) {
            std::cout << group.toStdString() << " ";
        }
        std::cout << std::endl;
    }
}

void EstablishXMPP::leaveMuc() {
    std::cout << "leaveMUC triggered"<< std::endl;
    std::cout << "Room _ptr: " << room_ptr << std::endl;
    if(room_ptr!= nullptr && room_ptr->isJoined()) {
        room_ptr->leave();
        std::cout << "LEFT MUC" << std::endl << std::flush;
    }
}

void EstablishXMPP::handleInviteTimeout(const QString& gameId) {
    std::cout << "Invite timed out - gameId: " << gameId.toStdString() << std::endl;
    
    if (pendingInvites.contains(gameId)) {
        PendingInvite* invite = pendingInvites[gameId];
        invite->isValid = false;
        
        emit gameInviteTimedOut(invite->toJid);
        
        cleanupInvite(gameId);
    }
}

bool EstablishXMPP::isInviteValid(const QString& gameId) {
    if (!pendingInvites.contains(gameId)) {
        return false;
    }
    
    PendingInvite* invite = pendingInvites[gameId];
    
    if (!invite->isValid) {
        return false;
    }
    
    qint64 secondsElapsed = invite->sentAt.secsTo(QDateTime::currentDateTime());
    if (secondsElapsed > 10) {
        std::cout << "Invite expired - " << secondsElapsed << " seconds elapsed" << std::endl;
        invite->isValid = false;
        return false;
    }
    
    return true;
}

void EstablishXMPP::cleanupInvite(const QString& gameId) {
    if (pendingInvites.contains(gameId)) {
        PendingInvite* invite = pendingInvites[gameId];
        
        if (invite->timeoutTimer) {
            invite->timeoutTimer->stop();
            invite->timeoutTimer->deleteLater();
        }
        
        pendingInvites.remove(gameId);
        delete invite;
        
        std::cout << "Cleaned up invite - gameId: " << gameId.toStdString() << std::endl;
    }
}

void EstablishXMPP::markInviteReceived(const QString& gameId, const QString& fromJid, qint64 sentTimestamp) {
    receivedInvites[gameId] = qMakePair(fromJid, sentTimestamp);
    
    qint64 currentTime = QDateTime::currentMSecsSinceEpoch();
    qint64 elapsedMs = currentTime - sentTimestamp;
    qint64 remainingMs = 10000 - elapsedMs;
    
    remainingMs += 2000;
    
    if (remainingMs > 0) {
        QTimer::singleShot(remainingMs, this, [this, gameId]() {
            if (receivedInvites.contains(gameId)) {
                std::cout << "Removing expired received invite - gameId: " << gameId.toStdString() << std::endl;
                receivedInvites.remove(gameId);
            }
        });
        
        std::cout << "Marked invite as received - gameId: " << gameId.toStdString() 
                  << " (expires in " << remainingMs << "ms)" << std::endl;
    } else {
        std::cout << "Warning: Invite already expired when marked - gameId: " << gameId.toStdString() << std::endl;
    }
}

bool EstablishXMPP::isReceivedInviteValid(const QString& gameId) {
    if (!receivedInvites.contains(gameId)) {
        return false;
    }
    
    qint64 sentTimestamp = receivedInvites[gameId].second;
    qint64 currentTime = QDateTime::currentMSecsSinceEpoch();
    qint64 elapsedMs = currentTime - sentTimestamp;
    
    if (elapsedMs > 10000) {
        std::cout << "Invite expired - " << elapsedMs << "ms elapsed since sent" << std::endl;
        return false;
    }
    
    std::cout << "Invite valid - " << elapsedMs << "ms elapsed, " 
              << (10000 - elapsedMs) << "ms remaining" << std::endl;
    return true;
}

bool EstablishXMPP::isMessageProcessed(const QString& messageId) {
    std::cout << "Checking if message is processed: " << messageId.toStdString() << std::endl;
    return processedMessageIds.contains(messageId);
}

void EstablishXMPP::markMessageProcessed(const QString& messageId) {
    qint64 currentTime = QDateTime::currentMSecsSinceEpoch();
    processedMessageIds[messageId] = currentTime;
    
    auto it = processedMessageIds.begin();
    while (it != processedMessageIds.end()) {
        qint64 age = currentTime - it.value();
        if (age > 300000) {
            std::cout << "Cleaning up old processed message ID: " << it.key().toStdString() << std::endl;
            it = processedMessageIds.erase(it);
        } else {
            ++it;
        }
    }
    
    std::cout << "Marked message as processed: " << messageId.toStdString() 
              << " (tracking " << processedMessageIds.size() << " messages)" << std::endl;
}

