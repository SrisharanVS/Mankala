#include "SettingsManager.h"
#include <iostream>

SettingsManager::SettingsManager(QObject *parent)
    : QObject(parent) {}

void SettingsManager::saveCredentials(const QString &username, const QString &password) {
    QSettings settings("MyCompany", "MyApp");
    settings.setValue("username", username);
    settings.setValue("password", password);
}

void SettingsManager::saveCredentials(const QXmppConfiguration config) {
    QSettings settings("MyCompany", "MyApp");
    settings.setValue("username", config.jid());
    settings.setValue("password", config.password());
    emit usernameChanged();
}

QString SettingsManager::getUsername() {
    QSettings settings("MyCompany", "MyApp");
    return settings.value("username", "").toString();
}

QString SettingsManager::getPassword() {
    QSettings settings("MyCompany", "MyApp");
    return settings.value("password", "").toString();
}

