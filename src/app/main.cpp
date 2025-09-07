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


int main(int argc, char* argv[]) {
//    QLoggingCategory::setFilterRules(QStringLiteral("*.debug=true\n*.info=true\n*.warning=true\n*.critical=true"));
    QGuiApplication app(argc, argv);
    QQmlApplicationEngine engine;
    qmlRegisterUncreatableMetaObject(MankalaEngineWrappers::staticMetaObject,
                                     "Mankala", 1, 0, "Enums", "Only enums");
    qmlRegisterType<SettingsManager>("Settings", 1, 0, "SettingsManager");
    qmlRegisterType<Game>("Game", 1, 0, "Game");
    qmlRegisterType<EstablishXMPP>("XMPP", 1, 0, "XMPP");
    engine.addImportPath(QString::fromStdString("%0/components")
                             .arg(QGuiApplication::applicationDirPath()));
    QObject::connect(
        &engine, &QQmlApplicationEngine::objectCreationFailed, &app,
        []() { QCoreApplication::exit(-1); }, Qt::QueuedConnection);
    engine.loadFromModule("app", "Main");
    return app.exec();
}
