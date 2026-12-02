TARGET = harbour-interval-timer

CONFIG += sailfishapp

VERSION = 0.2.0
DEFINES += APP_VERSION=\\\"$$VERSION\\\"

SOURCES += \
    src/harbour-interval-timer.cpp

DISTFILES += \
    rpm/harbour-interval-timer.spec \
    harbour-interval-timer.desktop \
    docs/translations.md \
    qml/harbour-interval-timer.qml \
    qml/cover/CoverPage.qml \
    qml/pages/SetupPage.qml \
    qml/pages/TimerPage.qml \
    qml/components/SteppedSlider.qml \
    qml/sounds/beep_short.wav \
    qml/sounds/beep_long.wav \
    qml/sounds/beep_end.wav \
    translations/harbour-interval-timer.ts \
    translations/harbour-interval-timer_*.ts

icon86.files = icons/86x86/harbour-interval-timer.png
icon86.path = /usr/share/icons/hicolor/86x86/apps
icon108.files = icons/108x108/harbour-interval-timer.png
icon108.path = /usr/share/icons/hicolor/108x108/apps
icon128.files = icons/128x128/harbour-interval-timer.png
icon128.path = /usr/share/icons/hicolor/128x128/apps
icon172.files = icons/172x172/harbour-interval-timer.png
icon172.path = /usr/share/icons/hicolor/172x172/apps

# i18n (see tools/build-qm.sh + docs/translations.md): qsTr() catalogs compiled
# to .qm are committed, installed beside qml/ and loaded per locale in main().
TRANSLATIONS += \
    translations/harbour-interval-timer_bg.ts \
    translations/harbour-interval-timer_bn.ts \
    translations/harbour-interval-timer_cs.ts \
    translations/harbour-interval-timer_da.ts \
    translations/harbour-interval-timer_de.ts \
    translations/harbour-interval-timer_el.ts \
    translations/harbour-interval-timer_es.ts \
    translations/harbour-interval-timer_et.ts \
    translations/harbour-interval-timer_fi.ts \
    translations/harbour-interval-timer_fr.ts \
    translations/harbour-interval-timer_gu.ts \
    translations/harbour-interval-timer_hi.ts \
    translations/harbour-interval-timer_hu.ts \
    translations/harbour-interval-timer_it.ts \
    translations/harbour-interval-timer_kn.ts \
    translations/harbour-interval-timer_lt.ts \
    translations/harbour-interval-timer_lv.ts \
    translations/harbour-interval-timer_ml.ts \
    translations/harbour-interval-timer_mr.ts \
    translations/harbour-interval-timer_nb.ts \
    translations/harbour-interval-timer_nl.ts \
    translations/harbour-interval-timer_pa.ts \
    translations/harbour-interval-timer_pl.ts \
    translations/harbour-interval-timer_pt.ts \
    translations/harbour-interval-timer_pt_BR.ts \
    translations/harbour-interval-timer_ro.ts \
    translations/harbour-interval-timer_ru.ts \
    translations/harbour-interval-timer_sk.ts \
    translations/harbour-interval-timer_sl.ts \
    translations/harbour-interval-timer_sv.ts \
    translations/harbour-interval-timer_ta.ts \
    translations/harbour-interval-timer_te.ts \
    translations/harbour-interval-timer_tr.ts \
    translations/harbour-interval-timer_tt.ts \
    translations/harbour-interval-timer_uk.ts \
    translations/harbour-interval-timer_vi.ts \
    translations/harbour-interval-timer_zh_CN.ts \
    translations/harbour-interval-timer_zh_HK.ts \
    translations/harbour-interval-timer_zh_TW.ts

transqm.files = translations/*.qm
transqm.path = /usr/share/$${TARGET}/translations

INSTALLS += icon86 icon108 icon128 icon172 transqm
