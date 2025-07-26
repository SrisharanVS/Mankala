/*
    SPDX-FileCopyrightText: 2025 Srisharan V S<srisharan.psgtech@gmail.com>

    SPDX-License-Identifier: GPL-3.0-or-later
*/

#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include "../components/Game/Game.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    QQmlApplicationEngine engine;
    qmlRegisterUncreatableMetaObject(MankalaEngineWrappers::staticMetaObject,
                                     "Mankala", 1, 0,
                                     "Enums", "Only enums");
    qmlRegisterType<Game>("Game", 1, 0, "Game");
    engine.addImportPath(QString::fromStdString("%0/components").arg(QGuiApplication::applicationDirPath()));
    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);
    engine.loadFromModule("app", "Main");
    return app.exec();
}

