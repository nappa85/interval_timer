#include <sailfishapp.h>
#include <QGuiApplication>
#include <QLocale>
#include <QQuickView>
#include <QTranslator>
#include <QtQml>

// Loads harbour-interval-timer_<lang>.qm for the system locale from the
// translations/ dir shipped in the RPM. QTranslator walks the locale's UI
// languages and their fallbacks ("it_IT", then "it"). Catalogs are built by
// tools/build-qm.sh from qsTr() strings; untranslated locales fall back to
// the English sources. See docs/translations.md.
static void installAppTranslator(QGuiApplication *app)
{
    QTranslator *translator = new QTranslator(app);
    if (translator->load(QLocale::system(), QStringLiteral("harbour-interval-timer"), QStringLiteral("_"),
                         SailfishApp::pathTo(QStringLiteral("translations")).toLocalFile()))
        app->installTranslator(translator);
    else
        delete translator;
}

int main(int argc, char *argv[])
{
    QGuiApplication *app = SailfishApp::application(argc, argv);
    installAppTranslator(app);
    QQuickView *view = SailfishApp::createView();

    view->setSource(SailfishApp::pathTo(QStringLiteral("qml/harbour-interval-timer.qml")));
    view->show();

    return app->exec();
}
