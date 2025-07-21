#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include "../components/Game/Game.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    QQmlApplicationEngine engine;
    Game game;
    engine.rootContext()->setContextProperty("game", &game);
    qmlRegisterUncreatableMetaObject(MankalaEngineWrappers::staticMetaObject,
                                     "Mankala", 1, 0,
                                     "Enums", "Only enums");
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

