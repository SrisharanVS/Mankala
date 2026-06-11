/*
    SPDX-FileCopyrightText: 2025 Srisharan V S<srisharan.psgtech@gmail.com>

    SPDX-License-Identifier: GPL-3.0-or-later
*/

#include "EstablishXMPP.h"
#include "SettingsManager.h"
#include <QDir>
#include <QDomElement>
#include <QFile>
#include <QObject>
#include <QSettings>
#include <QStandardPaths>
#include <QTimer>
#include <QUuid>
#include <QXmppMessage.h>
#include <QXmppMessageReceiptManager.h>
#include <QXmppMucManager.h>
#include <QXmppQt6/QXmppClient.h>
#include <QXmppQt6/QXmppLogger.h>
#include <QXmppTask.h>
#include <iostream>

EstablishXMPP::EstablishXMPP(QObject* parent)
    : QObject(parent), room_ptr(nullptr), m_regClient(nullptr),
      m_complianceClient(nullptr), m_store(new CredentialStore(this)) {
    m_client = new QXmppClient(this);
    auto* receipts = m_client->findExtension<QXmppMessageReceiptManager>();
    if (!receipts) {
        receipts = new QXmppMessageReceiptManager;
        m_client->addExtension(receipts);
    }
    m_mucManager = new QXmppMucManager;
    m_client->addExtension(m_mucManager);

    auto* vCardManager = new QXmppVCardManager;
    m_client->addExtension(vCardManager);

    // m_mucManager->setAutoJoinRooms(true);
    // m_mucManager->setAutoCreateRooms(true);
    // m_mucManager->setAutoCreateInvitations(true);

    // const QString username = settings.getUsername();
    // const QString passwd = settings.getPassword();
    // establishConnection("fromLoadingScreen", username, passwd);
    connect(m_client, &QXmppClient::connected, this, [this]() {
        emit loginSucceeded(m_location);
        m_store->saveCredentials(config.jid(), config.password());
        m_currentJid = config.jid();
        emit currentJidChanged();

        auto* vCardManager = m_client->findExtension<QXmppVCardManager>();
        if (vCardManager) {
            QString bareJid = config.jidBare();
            std::cout << "Fetching vCard for bare JID: "
                      << bareJid.toStdString() << std::endl;
            vCardManager->fetchVCard(bareJid).then(
                this,
                [this, bareJid](QXmppVCardManager::VCardIqResult&& result) {
                    if (std::holds_alternative<QXmppVCardIq>(result)) {
                        const QXmppVCardIq& vcard =
                            std::get<QXmppVCardIq>(result);
                        std::cout << "vCard fetched successfully!" << std::endl;

                        QString newName = vcard.nickName();
                        if (newName.isEmpty()) {
                            newName = vcard.fullName();
                        }

                        if (!newName.isEmpty() && m_displayName != newName) {
                            m_displayName = newName;
                            emit displayNameChanged();
                        }

                        QByteArray photoData = vcard.photo();
                        if (!photoData.isEmpty()) {
                            QString tempDir = QStandardPaths::writableLocation(
                                QStandardPaths::TempLocation);
                            QString safeJid = bareJid;
                            QString fileName =
                                tempDir + "/xmpp_avatar_" +
                                safeJid.replace("@", "_").replace(".", "_") +
                                ".jpg";
                            QFile file(fileName);
                            if (file.open(QIODevice::WriteOnly)) {
                                file.write(photoData);
                                file.close();
                                QString fileUri = "file://" + fileName;
                                if (m_avatarUrl != fileUri) {
                                    m_avatarUrl = fileUri;
                                    emit avatarUrlChanged();
                                }
                            }
                        } else {
                            std::cout << "No photo found in vCard."
                                      << std::endl;
                        }
                    } else {
                        std::cout << "Failed to fetch vCard." << std::endl;
                    }
                });
        }

        std::cout << "Connected to server" << std::endl;
    });

    connect(m_client, &QXmppClient::disconnected, this, [this]() {
        emit loginFailed(
            "Disconnected from server (possible invalid credentials)");
    });

    connect(m_client, &QXmppClient::error, this,
            [this](QXmppClient::Error err) {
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

    connect(m_client, &QXmppClient::messageReceived, this,
            &EstablishXMPP::handleMessage);
}

QString EstablishXMPP::currentJid() const {
    return m_currentJid.isEmpty() ? QStringLiteral("Not Logged In")
                                  : m_currentJid;
}

QString EstablishXMPP::displayName() const { return m_displayName; }

QString EstablishXMPP::avatarUrl() const { return m_avatarUrl; }

void EstablishXMPP::attemptAutoLogin() {
    QFuture<CredentialData> future = m_store->loadCredentials();
    auto watcher = new QFutureWatcher<CredentialData>(this);

    connect(watcher, &QFutureWatcher<CredentialData>::finished, this,
            [this, watcher]() {
                CredentialData data = watcher->result();

                if (!data.jid.isEmpty() && !data.password.isEmpty()) {
                    std::cout << "Auto-login: Found credentials for "
                              << data.jid.toStdString() << std::endl;
                    this->establishConnection("AutoLogin", data.jid,
                                              data.password);
                } else {
                    std::cout << "Auto-login: No saved credentials found."
                              << std::endl;
                    emit loginFailed("No saved credentials");
                }
                watcher->deleteLater();
            });
    watcher->setFuture(future);
}

void EstablishXMPP::setLocation(const QString& location) {
    m_location = location;
}

void EstablishXMPP::establishConnection(const QString& location,
                                        const QString& username,
                                        const QString& passwd) {
    m_client->disconnectFromServer();
    setLocation(location);

    // QString username = SettingsManager::getUsername();
    // QString passwd = SettingsManager::getPassword();
    std::cout << "USER: " << username.toStdString() << std::endl;
    config.setJid(username);
    config.setPassword(passwd);
    m_currentJid = username;
    emit currentJidChanged();
    config.setResource("mankala");
    config.setIgnoreSslErrors(true);
    m_client->logger()->setLoggingType(QXmppLogger::NoLogging);
    m_client->connectToServer(config);
}

void EstablishXMPP::registerAccount(const QString& server,
                                    const QString& username,
                                    const QString& passwd) {
    m_regUsername = username;
    m_regPassword = passwd;
    m_regServer = server;

    if (m_regClient) {
        m_regClient->disconnectFromServer();
        m_regClient->deleteLater();
    }

    m_regClient = new QXmppClient(this);
    m_regManager = new QXmppRegistrationManager;
    m_regClient->addExtension(m_regManager);
    m_regManager->setRegisterOnConnectEnabled(true);
    m_regClient->logger()->setLoggingType(QXmppLogger::NoLogging);

    connect(m_regManager, &QXmppRegistrationManager::registrationFormReceived,
            this, [this](const QXmppRegisterIq& iq) {
                QXmppRegisterIq filledForm;
                filledForm.setType(QXmppIq::Set);
                filledForm.setUsername(m_regUsername);
                filledForm.setPassword(m_regPassword);

                if (!iq.form().isNull()) {
                    QXmppDataForm form = iq.form();
                    form.setType(QXmppDataForm::Submit);
                    for (int i = 0; i < form.fields().size(); i++) {
                        QXmppDataForm::Field field = form.fields().at(i);
                        if (field.key() == "username") {
                            field.setValue(m_regUsername);
                            form.fields()[i] = field;
                        } else if (field.key() == "password") {
                            field.setValue(m_regPassword);
                            form.fields()[i] = field;
                        }
                    }
                    m_regManager->setRegistrationFormToSend(form);
                } else {
                    m_regManager->setRegistrationFormToSend(filledForm);
                }
                m_regManager->sendCachedRegistrationForm();
            });

    connect(m_regManager, &QXmppRegistrationManager::registrationSucceeded,
            this, [this]() {
                std::cout << "Registration succeeded for: "
                          << m_regUsername.toStdString() << "@"
                          << m_regServer.toStdString() << std::endl;
                m_regClient->disconnectFromServer();
                emit registrationSucceeded();
            });

    connect(m_regManager, &QXmppRegistrationManager::registrationFailed, this,
            [this](const QXmppStanza::Error& error) {
                std::cout << "Registration failed: "
                          << error.text().toStdString() << std::endl;
                m_regClient->disconnectFromServer();
                QString reason = error.text();
                if (reason.isEmpty()) {
                    if (error.condition() == QXmppStanza::Error::Conflict) {
                        reason = "Username already exists";
                    } else if (error.condition() ==
                               QXmppStanza::Error::NotAcceptable) {
                        reason =
                            "Required information missing or password too weak";
                    } else if (error.condition() ==
                               QXmppStanza::Error::FeatureNotImplemented) {
                        reason = "Server does not support in-band registration";
                    } else {
                        reason = "Registration failed";
                    }
                }
                emit registrationFailed(reason);
            });

    connect(m_regClient, &QXmppClient::error, this,
            [this](QXmppClient::Error err) {
                Q_UNUSED(err);
                m_regClient->disconnectFromServer();
                emit registrationFailed("Connection error during registration");
            });

    QXmppConfiguration regConfig;
    regConfig.setDomain(server);
    regConfig.setIgnoreSslErrors(true);
    m_regClient->connectToServer(regConfig);
}

void EstablishXMPP::logout() {
    m_client->disconnectFromServer();
    m_store->clearCredentials();
    m_currentJid.clear();
    emit currentJidChanged();
    m_displayName.clear();
    emit displayNameChanged();
    m_avatarUrl.clear();
    emit avatarUrlChanged();
    emit loggedOut();
    std::cout << "Logged out and credentials cleared" << std::endl;
}

void EstablishXMPP::checkCompliance(const QString& username,
                                    const QString& passwd) {
    m_pendingLoginUsername = username;
    m_pendingLoginPassword = passwd;
    m_compMucFound = false;
    m_compPepFound = false;
    m_compMamFound = false;
    m_compServerInfoDone = false;
    m_compUserInfoDone = false;
    m_compItemsDone = false;
    m_compPendingItemQueries = 0;
    m_compFinalized = false;

    QString domain = username.section('@', 1);
    QString bareJid = username;
    if (bareJid.contains('/')) {
        bareJid = bareJid.section('/', 0, 0);
        domain = domain.section('/', 0, 0);
    }
    if (domain.isEmpty()) {
        emit complianceCheckError(
            "Invalid JID: cannot determine server domain");
        return;
    }

    if (m_complianceClient) {
        m_complianceClient->disconnectFromServer();
        m_complianceClient->deleteLater();
    }

    m_complianceClient = new QXmppClient(this);
    m_complianceClient->logger()->setLoggingType(QXmppLogger::NoLogging);

    auto* discoManager =
        m_complianceClient->findExtension<QXmppDiscoveryManager>();
    if (!discoManager) {
        discoManager = new QXmppDiscoveryManager;
        m_complianceClient->addExtension(discoManager);
    }

    connect(m_complianceClient, &QXmppClient::connected, this,
            [this, discoManager, domain, bareJid]() {
                std::cout << "Compliance: connected. Querying "
                          << domain.toStdString() << " and "
                          << bareJid.toStdString() << std::endl;
                discoManager->requestInfo(domain);
                discoManager->requestItems(domain);
                discoManager->requestInfo(bareJid);
            });

    connect(
        discoManager, &QXmppDiscoveryManager::infoReceived, this,
        [this, domain, bareJid, discoManager](const QXmppDiscoveryIq& iq) {
            QString from = iq.from();
            QStringList features = iq.features();
            QList<QXmppDiscoveryIq::Identity> identities = iq.identities();

            std::cout << "Compliance: disco#info from " << from.toStdString()
                      << " (" << features.size() << " features)" << std::endl;

            for (const auto& feature : features) {
                if (feature == "http://jabber.org/protocol/muc") {
                    m_compMucFound = true;
                }
                if (feature == "urn:xmpp:mam:2" ||
                    feature == "urn:xmpp:mam:1") {
                    m_compMamFound = true;
                }
                if (feature == "http://jabber.org/protocol/pubsub#publish") {
                    m_compPepFound = true;
                }
            }

            for (const auto& identity : identities) {
                if (identity.category() == "pubsub" &&
                    identity.type() == "pep") {
                    m_compPepFound = true;
                }
                if (identity.category() == "conference" &&
                    identity.type() == "text") {
                    m_compMucFound = true;
                }
            }

            if (from == domain || from.isEmpty()) {
                m_compServerInfoDone = true;
            } else if (from == bareJid) {
                m_compUserInfoDone = true;
            } else {
                m_compPendingItemQueries--;
            }

            finalizeCompliance();
        });

    connect(discoManager, &QXmppDiscoveryManager::itemsReceived, this,
            [this, discoManager](const QXmppDiscoveryIq& iq) {
                QList<QXmppDiscoveryIq::Item> items = iq.items();
                std::cout << "Compliance: disco#items returned " << items.size()
                          << " services" << std::endl;

                m_compPendingItemQueries = items.size();

                if (items.isEmpty()) {
                    m_compItemsDone = true;
                    finalizeCompliance();
                    return;
                }

                for (const auto& item : items) {
                    std::cout << "Compliance: querying sub-service "
                              << item.jid().toStdString() << std::endl;
                    discoManager->requestInfo(item.jid());
                }

                m_compItemsDone = true;
            });

    connect(m_complianceClient, &QXmppClient::error, this,
            [this](QXmppClient::Error err) {
                Q_UNUSED(err);
                if (!m_compFinalized) {
                    m_compFinalized = true;
                    emit complianceCheckError(
                        "Could not connect to server for compliance check");
                    m_complianceClient->disconnectFromServer();
                }
            });

    QTimer::singleShot(10000, this, [this]() {
        if (m_complianceClient && !m_compFinalized) {
            std::cout << "Compliance: timeout, finalizing with current results"
                      << std::endl;
            m_compServerInfoDone = true;
            m_compUserInfoDone = true;
            m_compItemsDone = true;
            m_compPendingItemQueries = 0;
            finalizeCompliance();
        }
    });

    QXmppConfiguration compConfig;
    compConfig.setJid(username);
    compConfig.setPassword(passwd);
    compConfig.setResource("compliance-check");
    compConfig.setIgnoreSslErrors(true);
    m_complianceClient->connectToServer(compConfig);
}

void EstablishXMPP::finalizeCompliance() {
    if (m_compFinalized)
        return;
    if (!m_compServerInfoDone)
        return;
    if (!m_compUserInfoDone)
        return;
    if (!m_compItemsDone)
        return;
    if (m_compPendingItemQueries > 0)
        return;

    m_compFinalized = true;

    emit complianceCheckResult("XEP-0045", "Multi-User Chat", m_compMucFound);
    emit complianceCheckResult("XEP-0163", "Personal Eventing Protocol",
                               m_compPepFound);
    emit complianceCheckResult("XEP-0313", "Message Archive Management",
                               m_compMamFound);

    bool allPassed = m_compMucFound && m_compPepFound && m_compMamFound;
    emit complianceCheckComplete(allPassed);

    std::cout << "Compliance: MUC=" << m_compMucFound
              << " PEP=" << m_compPepFound << " MAM=" << m_compMamFound
              << std::endl;

    if (m_complianceClient) {
        m_complianceClient->disconnectFromServer();
    }
}

void EstablishXMPP::sendGameInvite(const QString& toJid, const QString& player,
                                   const QString& board) {
    std::cout << "to: " << toJid.toStdString() << " "
              << "player: " << player.toStdString() << " "
              << "board: " << board.toStdString() << std::endl;
    QXmppMessage msg;
    msg.setTo(toJid);
    msg.setType(QXmppMessage::Normal);
    // msg.setBody("invite");

    QXmppElement ext;
    ext.setTagName("mankala");
    ext.setAttribute("xmlns", "urn:xmpp:mankala:invite");

    QXmppElement idElem;
    QString gameId = QUuid::createUuid().toString(QUuid::WithoutBraces);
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
    // msg.setReceiptRequested(true);
    msg.setExtensions(QXmppElementList() << ext);

    for (const QXmppElement& ext : msg.extensions()) {
        std::cout << "TAG NAME: " << ext.tagName().toStdString() << std::endl;
        std::cout << "ATTRIBUTE: " << ext.attribute("xmlns").toStdString()
                  << std::endl;
    }

    m_client->sendPacket(msg);
    emit gameInviteSent();
    std::cout << "MESSAGE SENT TO THE OPPONENT" << std::endl;
}

void EstablishXMPP::handleMessage(const QXmppMessage& msg) {
    // if (!msg.receiptId().isEmpty()) {
    //     std::cout << "Receipt received for message ID: "
    //               << msg.receiptId().toStdString() << std::endl;
    // }

    if (msg.stamp().isValid() &&
        msg.stamp().secsTo(QDateTime::currentDateTimeUtc()) > 5) {
        std::cout << "Ignoring archived message from: "
                  << msg.from().toStdString() << " stamp: "
                  << msg.stamp().toString(Qt::ISODate).toStdString()
                  << std::endl;
        return;
    }

    std::cout << "LIVE MESSAGE from: " << msg.from().toStdString()
              << " body: " << msg.body().toStdString() << std::endl;

    // if (msg.isReceiptRequested()) {
    //     QXmppMessage receipt;
    //     receipt.setTo(msg.from());
    //     receipt.setType(QXmppMessage::Normal);
    //     receipt.setId(QUuid::createUuid().toString(QUuid::WithoutBraces));

    //     QXmppElement receivedElem;
    //     receivedElem.setTagName("received");
    //     receivedElem.setAttribute("xmlns", "urn:xmpp:receipts");
    //     receivedElem.setAttribute("id", msg.id());
    //     receipt.setExtensions(QXmppElementList() << receivedElem);

    //     m_client->sendPacket(receipt);

    //     std::cout << "Sent receipt for message id=" << msg.id().toStdString()
    //               << " back to " << msg.from().toStdString() << std::endl;
    // }

    if (msg.extensions().isEmpty()) {
        std::cout << "FALLBACK" << std::endl << std::flush;
        return;
    }
    // emit gameInviteReceived(msg.from(), "12345", "2");
    // std::cout <<"EXTENSIONS AVAILABLE" << std::endl;
    QString gameId = QUuid::createUuid().toString(QUuid::WithoutBraces);

    for (const QXmppElement& ext : msg.extensions()) {
        if (ext.tagName() == "mankala" &&
            ext.attribute("xmlns") == "urn:xmpp:mankala:invite") {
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

            QString fullFrom = msg.from();
            QString from = fullFrom.section('/', 0, 0);
            emit gameInviteReceived(from, gameId, player, board);
        }

        else if (ext.tagName() == "mankala" &&
                 ext.attribute("xmlns") == "urn:xmpp:mankala:inviteAccepted") {
            QXmppElement playerElem = ext.firstChildElement("player");
            QXmppElement boardElem = ext.firstChildElement("board");
            QXmppElement idElem = ext.firstChildElement("gameId");
            QString gameId;
            if (!idElem.isNull()) {
                gameId = idElem.value();
            }
            std::cout << "GAME ID: " << gameId.toStdString() << std::endl
                      << std::flush;
            QString player;
            if (!playerElem.isNull()) {
                player = playerElem.value();
            }
            QString board;
            if (!boardElem.isNull()) {
                board = boardElem.value();
            }
            if (player == "Player 1") {
                currentLobby.player = "Player 2";
            } else if (player == "Player 2") {
                currentLobby.player = "Player 1";
            }
            std::cout << "PLAYER: " << player.toStdString() << std::endl
                      << std::flush;
            // QString roomJid = "zxcvbnm@conference.xmpp.jp";
            QString roomJid = gameId;
            // QXmppMucRoom *room = m_mucManager->addRoom(roomJid);
            room_ptr = m_mucManager->addRoom(roomJid);
            room_ptr->setNickName(currentLobby.player);
            room_ptr->join();
            connect(room_ptr, &QXmppMucRoom::left, this, [this]() {
                std::cout << "You left the room: "
                          << room_ptr->jid().toStdString() << std::endl;
                // You can clean up your room pointer here if needed
            });
            connect(room_ptr, &QXmppMucRoom::kicked, this,
                    [this](const QString& jid, const QString& reason) {
                        std::cout << "Kicked from room: "
                                  << room_ptr->jid().toStdString()
                                  << ", by: " << jid.toStdString()
                                  << ", reason: " << reason.toStdString()
                                  << std::endl;
                    });
            connect(room_ptr, &QXmppMucRoom::messageReceived, this,
                    &EstablishXMPP::handleMucMessage);
            connect(
                room_ptr, &QXmppMucRoom::joined, this, [this, player, board]() {
                    std::cout << "Joined room: "
                              << room_ptr->jid().toStdString();
                    // currentLobby.room = room;
                    std::cout << "room: " << room_ptr << std::endl;
                    // std::cout << "currentLobby.room: " << currentLobby.room
                    // << std::endl << std::flush;
                    if (room_ptr->isJoined()) {
                        std::cout << "STILL JOINED" << std::endl << std::flush;
                    }
                    emit gameInviteAccepted("Sender", currentLobby.player,
                                            board);
                    room_ptr->sendMessage("THIS IS A TEST MESSAGE");
                });
            currentLobby.roomJid = roomJid;
            currentLobby.board = board;
            // currentLobby.player = player;
            currentLobby.isSender = true;
        }

        else if (ext.tagName() == "mankala" &&
                 ext.attribute("xmlns") == "urn:xmpp:mankala:inviteRejected") {
            QXmppElement playerElem = ext.firstChildElement("player");
            QString player;
            if (!playerElem.isNull()) {
                player = playerElem.value();
            }
            emit gameInviteRejected("sender");
        }
    }
}

void EstablishXMPP::sendInviteResponse(const QString& responseMsg,
                                       const QString& to, const QString& player,
                                       const QString& board) {
    QXmppMessage response;
    std::cout << "Sending response" << std::endl;
    std::cout << "To: " << to.toStdString() << " "
              << "Response: " << responseMsg.toStdString() << " "
              << "Player: " << player.toStdString() << std::endl;
    response.setTo(to);
    response.setType(QXmppMessage::Normal);
    QXmppElement ext;
    ext.setTagName("mankala");
    QString roomJid = "zxcvbnm@conference.xmpp.jp";
    QXmppElement idElem;
    QString gameId = roomJid;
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
    if (responseMsg == "Accept Invite") {
        ext.setAttribute("xmlns", "urn:xmpp:mankala:inviteAccepted");
        response.setExtensions(QXmppElementList() << ext);
        if (response.extensions().isEmpty()) {
            std::cout << "FALLBACK";
        }
        m_client->sendPacket(response);
        std::cout << "Accepted Invite -> Response Sent" << std::endl
                  << std::flush;
        QXmppMucRoom* room = m_mucManager->addRoom(roomJid);
        room->setNickName(player);
        room->join();
        connect(room, &QXmppMucRoom::joined, this,
                [this, room, player, board]() {
                    std::cout << "Joined room: " << room->jid().toStdString();
                    currentLobby.room = room;
                    std::cout << "room: " << room << std::endl;
                    std::cout << "currentLobby.room: " << currentLobby.room
                              << std::endl
                              << std::flush;
                    connect(room, &QXmppMucRoom::messageReceived, this,
                            &EstablishXMPP::handleMucMessage);
                    emit gameInviteAccepted("Receiver", player, board);
                });
        currentLobby.roomJid = roomJid;
        currentLobby.board = board;
        currentLobby.player = player;
        currentLobby.isSender = true;
    } else if (responseMsg == "Reject Invite") {
        ext.setAttribute("xmlns", "urn:xmpp:mankala:inviteRejected");
        response.setExtensions(QXmppElementList() << ext);
        m_client->sendPacket(response);
        emit gameInviteRejected("Receiver");
    }
    // m_client->sendPacket(response);
    // emit gameInviteAccepted("Receiver", player);
}

void EstablishXMPP::handleMucMessage(const QXmppMessage& msg) {
    std::cout << "LIVE MUC MESSAGE from: " << msg.from().toStdString()
              << " body: " << msg.body().toStdString() << std::endl;
    std::cout << "MSG BODY IN INT: " << msg.body().toInt() << std::endl
              << std::flush;
    std::cout << "MSG COUNTER: " << messageCounter << std::endl << std::flush;
    for (const QXmppElement& ext : msg.extensions()) {
        if (ext.tagName() == "mankala" &&
            ext.attribute("xmlns") == "urn:xmpp:mankala:gameMove") {
            QXmppElement moveIndexElem = ext.firstChildElement("index");
            QString moveIndex;
            if (!moveIndexElem.isNull()) {
                moveIndex = moveIndexElem.value();
            }
            int move = msg.body().toInt();
            if (messageCounter + 1 == moveIndex.toInt()) {
                std::cout << "A valid move has been received" << std::endl;
                messageCounter++;
                myTurn = true;
                QString player;
                if (currentLobby.player == "Player 1") {
                    player = "Player 2";
                } else if (currentLobby.player == "Player 2") {
                    player = "Player 1";
                }
                emit gameMoveReceived(move, player);
            } else {
                std::cout << "Same Move echoed" << std::endl;
            }
        }
    }
}

void EstablishXMPP::sendGameMove(const QString& player,
                                 const QString& msgBody) {
    // std::cout << "INSIDE sendGameMove" << std::endl << std::flush;
    std::cout << "Room: " << &room_ptr << std::endl << std::flush;
    // bool isTurn = checkTurn(player);
    if (myTurn || (player == "Player 1" && messageCounter == 0)) {
        // room_ptr->sendMessage(msgBody);
        QXmppMessage move;
        move.setTo(currentLobby.roomJid);
        move.setType(QXmppMessage::GroupChat);
        move.setBody(msgBody);
        QXmppElement ext;
        ext.setTagName("mankala");
        ext.setAttribute("xmlns", "urn:xmpp:mankala:gameMove");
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
        std::cout << player.toStdString() << "-"
                  << "sent: " << msgBody.toStdString() << std::endl;
    } else {
        std::cout << player.toStdString()
                  << "tried to send, but it's not their turn!" << std::endl;
        emit notMyTurn();
    }
}

// bool EstablishXMPP::checkTurn(const QString &player) {
//     return true;
// }
