#include <QObject>
#ifdef HAVE_QXMPP
#include <QXmppStanza.h>
#endif
#include <QDomElement>

class Multiplayer : public QObject {
    Q_OBJECT
  public:
    QString gameId;
    QString from;
    Q_INVOKABLE void sendInvite();
    Q_INVOKABLE void receiveInvite();
  signals:
    void inviteSent();
    void inviteReceived();
};
