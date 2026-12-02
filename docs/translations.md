# Translations

`qsTr()` in QML sources, `translations/*.ts` sources, compiled `*.qm` shipped
in the RPM and loaded at startup by `src/harbour-interval-timer.cpp` with
`QTranslator::load(QLocale::system(), "harbour-interval-timer", "_", …)`, which
tries each of the system's UI languages from most to least specific (e.g.
`harbour-interval-timer_it_IT`, then `harbour-interval-timer_it`).
Untranslated locales fall back to English.

The app name ("Interval Timer") is a brand name and is not translated.

## Workflow

The per-language `translations/harbour-interval-timer_<lang>.ts` files are the
source of truth; edit them directly (or with Qt Linguist).

`tools/build-qm.sh`:

1. fetches Qt linguist tools from the pinned `PySide6-Essentials` wheel when
   missing, cached per version under `$XDG_CACHE_HOME/qt-tools/`;
2. runs `lupdate` over `qml/` into the template
   `translations/harbour-interval-timer.ts`;
3. merges the template into every per-language file
   (`tools/apply-translations.py`): finished translations are kept by
   (context, source), new strings are added as `type="unfinished"`, vanished
   strings are dropped;
4. compiles each language to `*.qm` with `lrelease`.

`tools/build-qm.sh --check` additionally fails if anything under
`translations/` differs from the committed state. CI runs it on every push,
so a UI string change must ship with its regenerated `.ts` and `.qm` files.

## Changing UI strings

1. Change the `qsTr()` text in QML.
2. Run `tools/build-qm.sh`. Every language now has the new string marked
   `type="unfinished"` (it falls back to English at runtime).
3. Translate the new `<message>` in each `harbour-interval-timer_<lang>.ts`,
   removing `type="unfinished"`; keep `%1`-style placeholders unchanged.
4. Run `tools/build-qm.sh` again and commit the `.ts` and `.qm` files.

## Adding a language

1. Copy `translations/harbour-interval-timer.ts` to
   `translations/harbour-interval-timer_<lang>.ts` and set `language="<lang>"`
   on the `<TS>` element.
2. Add it to `TRANSLATIONS` in `harbour-interval-timer.pro` and to the list
   below.
3. Translate every `<translation>`, removing `type="unfinished"`.
4. Run `tools/build-qm.sh` and commit the `.ts` and compiled `.qm`.

Shipped languages (39): bg bn cs da de el es et fi fr gu hi hu it kn lt lv ml
mr nb nl pa pl pt pt_BR ro ru sk sl sv ta te tr tt uk vi zh_CN zh_HK zh_TW.
Italian was written by hand; the rest are LLM-generated from English — review
by native speakers is welcome (fix the `.ts`, rerun `tools/build-qm.sh`,
commit `.ts`+`.qm`).
