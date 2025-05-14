#include "setup.h"
#include <QQmlEngine>
#include <QDebug>

void Setup::applicationAvailable()
{
    // custom code that does not require QQmlEngine
}

void Setup::qmlEngineAvailable(QQmlEngine *engine)
{
    engine->addImportPath("D:/projects/qtcreator/WaterFall");

    // Adding imports directory
    engine->addImportPath("C:/Qt/6.8.1/mingw_64/qml");
}

void Setup::cleanupTestCase()
{
    // custom code to clean up before destruction starts
}
