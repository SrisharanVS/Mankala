/*
    SPDX-FileCopyrightText: 2025 Srisharan V S<srisharan.psgtech@gmail.com>

    SPDX-License-Identifier: GPL-3.0-or-later
*/

#include <QDomElement>
#include <QObject>
#ifdef HAVE_QXMPP
#include <QXmppStanza.h>
#endif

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
