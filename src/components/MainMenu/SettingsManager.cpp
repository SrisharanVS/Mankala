#include "SettingsManager.h"
#include <iostream>

SettingsManager::SettingsManager(QObject *parent)
    : QObject(parent) {}

void SettingsManager::saveCredentials(const QString &username, const QString &password) {
    QSettings settings("Mankala2", "App");
    settings.setValue("username", username);
    settings.setValue("password", password);
}

#ifdef HAVE_QXMPP
void SettingsManager::saveCredentials(const QXmppConfiguration config) {
    QSettings settings("Mankala2", "App");
    settings.setValue("username", config.jid());
    settings.setValue("password", config.password());
    emit usernameChanged();
}
#endif

QString SettingsManager::getUsername() {
    QSettings settings("Mankala2", "App");
    return settings.value("username", "").toString();
}

QString SettingsManager::getPassword() {
    QSettings settings("Mankala2", "App");
    return settings.value("password", "").toString();
}

