#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include "Favorites.h"
#include "ApiClient.h"
#include <QIcon>

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    app.setWindowIcon(QIcon(":/qt/qml/FilmaCata/FilmIco.ico"));

    QQmlApplicationEngine engine;

    Favorites favs;
    favs.initDatabase();
    engine.rootContext()->setContextProperty("favorites", &favs);

    ApiClient apiClient;
    engine.rootContext()->setContextProperty("apiClient", &apiClient); // робимо його доступним у QML

    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);

    engine.loadFromModule("FilmaCata", "Main");

    if (engine.rootObjects().isEmpty()) return -1;
    return app.exec();
}
