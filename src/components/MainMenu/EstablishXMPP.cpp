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
    msg.setType(QXmppMessage::Chat);
    msg.setBody("invite");

    QXmppElement ext;
    ext.setTagName("mankala");
    ext.setAttribute("xmlns", "urn:xmpp:mankala:invite");

    // gameId element
    QXmppElement idElem;
    QString gameId = QUuid::createUuid().toString(QUuid::WithoutBraces);
    idElem.setTagName("gameId");
    idElem.setValue(gameId);
    ext.appendChild(idElem);

    // player element
    QXmppElement playerElem;
    playerElem.setTagName("player");
    playerElem.setValue(player);
    ext.appendChild(playerElem);

    QXmppElement boardElem;
    boardElem.setTagName("board");
    boardElem.setValue(board);
    ext.appendChild(boardElem);

    msg.setReceiptRequested(true);

    // now assign to the message
    msg.setExtensions(QXmppElementList() << ext);

    for (const QXmppElement &ext : msg.extensions()) {
        std::cout << "TAG NAME: " << ext.tagName().toStdString() << std::endl;
        std::cout << "ATTRIBUTE: " << ext.attribute("xmlns").toStdString() << std::endl;
    }

    m_client->sendPacket(msg);
    std::cout << "MESSAGE SENT TO THE OPPONENT" << std::endl;
    emit gameInviteSent();
}

void EstablishXMPP::handleMessage(const QXmppMessage &msg) {
    if (!msg.receiptId().isEmpty()) {
        std::cout << "Receipt received for message ID: "
                  << msg.receiptId().toStdString() << std::endl;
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
              << std::endl;

    if (msg.isReceiptRequested()) {
        QXmppMessage receipt;
        receipt.setTo(msg.from());   // send back to original sender
        receipt.setType(QXmppMessage::Normal);
        receipt.setId(QUuid::createUuid().toString(QUuid::WithoutBraces));

               // Add <received xmlns='urn:xmpp:receipts' id='original-id'/>
        QXmppElement receivedElem;
        receivedElem.setTagName("received");
        receivedElem.setAttribute("xmlns", "urn:xmpp:receipts");
        receivedElem.setAttribute("id", msg.id());  // tie to original message ID

        receipt.setExtensions(QXmppElementList() << receivedElem);

               // Send the packet back
        m_client->sendPacket(receipt);

        std::cout << "Sent receipt for message id=" << msg.id().toStdString()
                  << " back to " << msg.from().toStdString() << std::endl;
    }

    if (msg.extensions().isEmpty()) {
        std::cout << "FALLBACK";
        return;
    }
    // emit gameInviteReceived(msg.from(), "12345", "2");
    std::cout <<"EXTENSIONS AVAILABLE";
    QString gameId = QUuid::createUuid().toString(QUuid::WithoutBraces);

    for (const QXmppElement &ext : msg.extensions()) {
        if (ext.tagName() == "mankala" && ext.attribute("xmlns") == "urn:xmpp:mankala:invite")
        {
            QXmppElement gameIdElem = ext.firstChildElement("gameId");
            QString gameId;
            if (!gameIdElem.isNull()) {
                gameId = gameIdElem.value();   // ✅ use .value() instead of .text()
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
            QString from = fullFrom.section('@', 0, 0);
            emit gameInviteReceived(from, gameId, player, board);
        }
    }


}
