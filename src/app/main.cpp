/*
    SPDX-FileCopyrightText: 2025 Srisharan V S<srisharan.psgtech@gmail.com>

    SPDX-License-Identifier: GPL-3.0-or-later
*/

#include "../components/Game/Game.h"
#include "../components/MainMenu/SettingsManager.h"
#include "../components/MainMenu/EstablishXMPP.h"
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QXmppQt6/QXmppClient.h>
#include <iostream>

int main(int argc, char* argv[]) {
    QGuiApplication app(argc, argv);
    QQmlApplicationEngine engine;
    qmlRegisterUncreatableMetaObject(MankalaEngineWrappers::staticMetaObject,
                                     "Mankala", 1, 0, "Enums", "Only enums");
    qmlRegisterType<SettingsManager>("Settings", 1, 0, "SettingsManager");
    // qmlRegisterType<Game>("Game", 1, 0, "Game");
    // qmlRegisterType<EstablishXMPP>("XMPP", 1, 0, "XMPP");
    Game *game = new Game();                  // dynamic allocation
    EstablishXMPP *xmpp = new EstablishXMPP();

    engine.rootContext()->setContextProperty("game", game);
    engine.rootContext()->setContextProperty("xmpp", xmpp);
    QObject::connect(xmpp, &EstablishXMPP::gameMoveReceived,
                     game, &Game::applyXmppMove);
    QObject::connect(xmpp, &EstablishXMPP::gameMoveSent,
                     game, &Game::applyXmppMove);
    engine.addImportPath(QString::fromStdString("%0/../components")
                             .arg(QGuiApplication::applicationDirPath()));
    QObject::connect(
        &engine, &QQmlApplicationEngine::objectCreationFailed, &app,
        []() { QCoreApplication::exit(-1); }, Qt::QueuedConnection);
    engine.loadFromModule("app", "Main");
    return app.exec();
}
