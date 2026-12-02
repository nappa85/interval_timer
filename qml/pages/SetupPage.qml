import QtQuick 2.6
import Sailfish.Silica 1.0
import Nemo.Configuration 1.0
import Nemo.Notifications 1.0
import "../components"

Page
{
    id: page
    allowedOrientations: Orientation.All

    ConfigurationGroup {
        id: settings
        path: "/apps/harbour-interval-timer/settings"
        synchronous: true
    }

    Notification {
        id: notification
        isTransient: true
    }

    property int sets: 8
    property int setDuration: 60
    property int restDuration: 30
    property bool initialized: false

    Component.onCompleted: {
        // Read defaults after the configuration group and sliders are initialized.
        sets = settings.value("default_sets", 8)
        setDuration = settings.value("default_setDuration", 60)
        restDuration = settings.value("default_restDuration", 30)
        initialized = true
    }

    property int startCountdownMs: 5000

    property int presetCount: 0

    function fmt(seconds) {
        var m = Math.floor(seconds / 60)
        var s = seconds % 60
        return m + ":" + (s < 10 ? "0" : "") + s
    }

    function totalSeconds() {
        return sets * setDuration + Math.max(0, sets - 1) * restDuration + startCountdownMs / 1000
    }

    function loadPresetList() {
        var raw = settings.value("presets", "[]")
        var list = []
        try { list = JSON.parse(raw) } catch (e) {}
        return list
    }

    function savePresetList(list) {
        settings.setValue("presets", JSON.stringify(list))
    }

    function savePreset(name) {
        var list = loadPresetList()
        list.push({ name: name, sets: sets, setDuration: setDuration, restDuration: restDuration })
        savePresetList(list)
        refreshPresetList()
    }

    function loadPreset(index) {
        var list = loadPresetList()
        if (index < 0 || index >= list.length) return
        sets = list[index].sets
        setDuration = list[index].setDuration
        restDuration = list[index].restDuration
    }

    function deletePreset(index) {
        var list = loadPresetList()
        if (index < 0 || index >= list.length) return
        list.splice(index, 1)
        savePresetList(list)
        refreshPresetList()
    }

    function saveDefault() {
        settings.setValue("default_sets", sets)
        settings.setValue("default_setDuration", setDuration)
        settings.setValue("default_restDuration", restDuration)
    }

    function refreshPresetList() {
        presetMenu.clear()
        var list = loadPresetList()
        presetCount = list.length
        for (var i = 0; i < list.length; ++i) {
            var p = list[i]
            presetMenu.append({ text: p.name + "  -  " + p.sets + "x " + p.setDuration + "/" + p.restDuration + "s" })
        }
    }

    onStatusChanged: {
        if (status === PageStatus.Active)
            refreshPresetList()
    }

    SilicaFlickable
    {
        id: flick
        anchors.fill: parent
        contentHeight: column.height + Theme.paddingLarge

        PullDownMenu
        {
            MenuItem {
                text: qsTr("Save as preset")
                onClicked: pageStack.push(savePresetDialog)
            }
            MenuItem {
                text: qsTr("Save as default")
                onClicked: {
                    page.saveDefault()
                    notification.summary = qsTr("Saved as default")
                    notification.publish()
                }
            }
            MenuItem {
                text: qsTr("Load preset")
                enabled: page.presetCount > 0
                onClicked: pageStack.push(loadPresetDialog)
            }
            MenuItem {
                text: qsTr("Delete preset")
                enabled: page.presetCount > 0
                onClicked: pageStack.push(deletePresetDialog)
            }
        }

        Column
        {
            id: column
            width: parent.width

            PageHeader { title: "Interval Timer" }

            SectionHeader { text: qsTr("Workout") }

            SteppedSlider {
                id: setsSlider
                width: parent.width
                minimumValue: 1
                maximumValue: 30
                stepSize: 1
                value: page.sets
                label: qsTr("Sets")
                valueText: value
                onValueChanged: if (page.initialized) page.sets = value
            }

            SteppedSlider {
                id: setSlider
                width: parent.width
                minimumValue: 1
                maximumValue: 600
                stepSize: 1
                value: page.setDuration
                label: qsTr("Set duration (s)")
                valueText: page.fmt(value)
                onValueChanged: if (page.initialized) page.setDuration = value
            }

            SteppedSlider {
                id: restSlider
                width: parent.width
                minimumValue: 0
                maximumValue: 600
                stepSize: 1
                value: page.restDuration
                label: qsTr("Rest duration (s)")
                valueText: value === 0 ? qsTr("none") : page.fmt(value)
                onValueChanged: if (page.initialized) page.restDuration = value
            }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * Theme.horizontalPageMargin
                height: Theme.itemSizeExtraSmall
                verticalAlignment: Text.AlignVCenter
                color: Theme.secondaryHighlightColor
                text: qsTr("Total: ~%1").arg(page.fmt(page.totalSeconds()))
            }

            Button {
                id: startButton
                anchors.horizontalCenter: parent.horizontalCenter
                text: qsTr("Start")
                onClicked: pageStack.push(Qt.resolvedUrl("TimerPage.qml"), {
                                             sets: page.sets,
                                             setDuration: page.setDuration,
                                             restDuration: page.restDuration
                                         })
            }
        }
    }

    Component {
        id: savePresetDialog
        Dialog {
            id: saveDlg
            property var textField: null

            canAccept: textField !== null && textField.text.length > 0

            onAccepted: {
                page.savePreset(textField.text.trim())
                notification.summary = qsTr("Preset saved")
                notification.publish()
            }

            Column {
                id: saveCol
                width: parent.width

                DialogHeader { title: qsTr("Save preset") }

                TextField {
                    id: nameField
                    width: parent.width
                    placeholderText: qsTr("Preset name")
                    label: qsTr("Preset name")
                    EnterKey.iconSource: "image://theme/icon-m-enter-accept"
                    EnterKey.onClicked: saveDlg.accept()
                    onTextChanged: saveDlg.textField = nameField
                }
            }
            onStatusChanged: {
                if (status === PageStatus.Active)
                    nameField.focus = true
            }
        }
    }

    ListModel { id: presetMenu }

    Component {
        id: loadPresetDialog
        Dialog {
            id: loadDlg
            canAccept: loadCombo.currentIndex >= 0

            onAccepted: {
                page.loadPreset(loadCombo.currentIndex)
                notification.summary = qsTr("Preset loaded")
                notification.publish()
            }

            Column {
                id: loadCol
                width: parent.width

                DialogHeader { title: qsTr("Load preset") }

                ComboBox {
                    id: loadCombo
                    width: parent.width
                    label: qsTr("Preset")
                    menu: ContextMenu {
                        Repeater {
                            model: presetMenu
                            MenuItem { text: model.text }
                        }
                    }
                }
            }
        }
    }

    Component {
        id: deletePresetDialog
        Dialog {
            id: delDlg
            canAccept: delCombo.currentIndex >= 0

            onAccepted: {
                page.deletePreset(delCombo.currentIndex)
                notification.summary = qsTr("Preset deleted")
                notification.publish()
            }

            Column {
                id: delCol
                width: parent.width

                DialogHeader { title: qsTr("Delete preset") }

                ComboBox {
                    id: delCombo
                    width: parent.width
                    label: qsTr("Preset")
                    menu: ContextMenu {
                        Repeater {
                            model: presetMenu
                            MenuItem { text: model.text }
                        }
                    }
                }
            }
        }
    }
}
