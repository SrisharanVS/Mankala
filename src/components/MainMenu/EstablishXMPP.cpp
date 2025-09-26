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

EstablishXMPP::EstablishXMPP(QObject *parent)
    : QObject(parent) {
    m_client = new QXmppClient(this);
    auto *receipts = m_client->findExtension<QXmppMessageReceiptManager>();
    if (!receipts) {
        receipts = new QXmppMessageReceiptManager;
        m_client->addExtension(receipts);
    }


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

    for (const QXmppElement &ext : msg.extensions()) {
        std::cout << "TAG NAME: " << ext.tagName().toStdString() << std::endl;
        std::cout << "ATTRIBUTE: " << ext.attribute("xmlns").toStdString() << std::endl;
    }

    m_client->sendPacket(msg);
    emit gameInviteSent();
    std::cout << "MESSAGE SENT TO THE OPPONENT" << std::endl;
}

void EstablishXMPP::handleMessage(const QXmppMessage &msg) {
    // if (!msg.receiptId().isEmpty()) {
    //     std::cout << "Receipt received for message ID: "
    //               << msg.receiptId().toStdString() << std::endl;
    // }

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
              << std::endl;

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
    std::cout <<"EXTENSIONS AVAILABLE" << std::endl;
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

            QString fullFrom = msg.from();
            QString from = fullFrom.section('/', 0, 0);
            emit gameInviteReceived(from, gameId, player, board);
        }

        else if(ext.tagName() == "mankala" && ext.attribute("xmlns") == "urn:xmpp:mankala:inviteAccepted") {
            QXmppElement playerElem = ext.firstChildElement("player");
            QXmppElement boardElem = ext.firstChildElement("board");
            std::cout << "INSIDE IF" << std::endl << std::flush;
            QString player;
            if (!playerElem.isNull()) {
                player = playerElem.value();
            }
            QString board;
            if (!boardElem.isNull()) {
                board = boardElem.value();
            }
            std::cout << "PLAYER: " << player.toStdString() << std::endl << std::flush;
            emit gameInviteAccepted("sender", player, board);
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

void EstablishXMPP::sendInviteResponse(const QString& responseMsg, const QString& to, const QString& player, const QString& board) {
    QXmppMessage response;
    std::cout << "Sending response" << std::endl;
    std::cout << "To: " << to.toStdString() << " " << "Response: " << responseMsg.toStdString() << " " << "Player: " << player.toStdString() << std::endl;
    response.setTo(to);
    response.setType(QXmppMessage::Normal);
    QXmppElement ext;
    ext.setTagName("mankala");
    QXmppElement playerElem;
    playerElem.setTagName("player");
    playerElem.setValue(player);
    ext.appendChild(playerElem);
    QXmppElement boardElem;
    boardElem.setTagName("board");
    boardElem.setValue(board);
    ext.appendChild(boardElem);
    response.setBody("GAME INVITE RESPONSE");
    if(responseMsg == "Accept Invite") {
        ext.setAttribute("xmlns", "urn:xmpp:mankala:inviteAccepted");
        response.setExtensions(QXmppElementList() << ext);
        if (response.extensions().isEmpty()) {
            std::cout << "FALLBACK";
        }
        m_client->sendPacket(response);
        std::cout << "Accepted Invite -> Response Sent" << std::endl << std::flush;
        emit gameInviteAccepted("Receiver", player, board);
    }
    else if(responseMsg == "Reject Invite") {
        ext.setAttribute("xmlns", "urn:xmpp:mankala:inviteRejected");
        response.setExtensions(QXmppElementList() << ext);
        m_client->sendPacket(response);
        emit gameInviteRejected("Receiver");
    }
    // m_client->sendPacket(response);
    // emit gameInviteAccepted("Receiver", player);
}
