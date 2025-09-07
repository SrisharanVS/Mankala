#include <QObject>
#include <QSettings>
#include <QXmppQt6/QXmppClient.h>
#include <QXmppQt6/QXmppLogger.h>
#include "EstablishXMPP.h"
#include "SettingsManager.h"


EstablishXMPP::EstablishXMPP(QObject *parent)
    : QObject(parent) {
    m_client = new QXmppClient(this);

    connect(m_client, &QXmppClient::connected, this, [this]() {
        emit loginSucceeded(m_location);
        settings.saveCredentials(config);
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
}

void EstablishXMPP::setLocation(const QString& location) {
    m_location = location;
}

void EstablishXMPP::establishConnection(const QString& location, const QString& username, const QString& passwd) {
    m_client->disconnectFromServer();
    setLocation(location);

    // QString username = SettingsManager::getUsername();
    // QString passwd = SettingsManager::getPassword();
    config.setJid(username);
    config.setPassword(passwd);
    config.setResource("mankala");
    config.setIgnoreSslErrors(true);
    m_client->logger()->setLoggingType(QXmppLogger::NoLogging);
    m_client->connectToServer(config);
}
