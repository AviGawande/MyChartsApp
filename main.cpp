#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include "datamodel.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    // Create the DataModel
    DataModel dataModel;

    QQmlApplicationEngine engine;

    // Expose the data model to QML
    engine.rootContext()->setContextProperty("dataModel", &dataModel);

    // Load the QML file from a direct path
    const QUrl url(QStringLiteral("file:///D:/projects/qtcreator/MyChartApp/Main.qml"));

    QObject::connect(&engine, &QQmlApplicationEngine::objectCreated,
                     &app, [url](QObject *obj, const QUrl &objUrl) {
                         if (!obj && url == objUrl)
                             QCoreApplication::exit(-1);
                     }, Qt::QueuedConnection);

    engine.load(url);

    return app.exec();
}
