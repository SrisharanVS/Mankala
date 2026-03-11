#ifndef SETTINGS_MANAGER_H
#define SETTINGS_MANAGER_H

#include <QObject>
#include <QSettings>
#ifdef HAVE_QXMPP
#include <QXmppConfiguration.h>
#endif

class SettingsManager : public QObject {
    Q_OBJECT
    Q_PROPERTY(QString username READ getUsername NOTIFY usernameChanged)
  public:
    explicit SettingsManager(QObject *parent = nullptr);

    Q_INVOKABLE void saveCredentials(const QString &username, const QString &password);
#ifdef HAVE_QXMPP
    Q_INVOKABLE void saveCredentials(const QXmppConfiguration config);
#endif
    Q_INVOKABLE QString getUsername();
    Q_INVOKABLE QString getPassword();
  signals:
    void usernameChanged();
};

#endif // SETTINGS_MANAGER_H

