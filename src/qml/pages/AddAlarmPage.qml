import QtQuick
import Nemo
import Nemo.Controls

Page {
    id: mainPage

    property variant alarmModel
    property variant selectedAlarm: null;
    // Letters of the selected days (mtwTfsS); empty for an alarm that rings once
    property string daysOfWeek: ""

    function updateDaysOfWeek() {
        var str = ''
        for (var i = 0; i < daysOfWeekModel.count; i++) {
            var it = daysOfWeekModel.get(i);
            if (it.enabled) {
                str += it.letter
            }
        }
        daysOfWeek = str
    }

    Component.onCompleted: {
        var i;
        if (selectedAlarm !== null) {
            for (i = 0; i < daysOfWeekModel.count; i++) {
                var day = daysOfWeekModel.get(i);
                var enabled = (selectedAlarm.daysOfWeek.indexOf(day.letter) !== -1);
                daysOfWeekModel.setProperty(i, "enabled", enabled);
            }
        } else {
            for (i = 0; i < daysOfWeekModel.count; i++) {
                daysOfWeekModel.setProperty(i, "enabled", true);
            }
        }
        updateDaysOfWeek()
    }

    headerTools: HeaderToolsLayout {
        id: tools
        title: (selectedAlarm !== null) ? qsTr("Edit alarm") : qsTr("Add alarm")
        showBackButton: true;

    }

    property bool layoutPortrait: mainPage.width < mainPage.height

    Item {
        id: timerColumn

        width: (mainPage.layoutPortrait ? mainPage.width : mainPage.width / 2)
        height: (mainPage.layoutPortrait ? mainPage.height/2 : mainPage.height) - buttonsRow.height

        TimePicker {
            id: timePicker
            width: Math.min(parent.width, parent.height) - Theme.itemSpacingMedium
            height: width
            anchors.centerIn: parent
            anchors.margins: Theme.itemSpacingLarge
            hoursLineWidth: Math.min(Theme.itemHeightSmall, timerColumn.height/10)
            minutesLineWidth: Math.min( Theme.itemHeightExtraSmall/2 , timerColumn.height/14)
            readOnly: false;
            currentTime: (selectedAlarm !== null) ? new Date(2000, 1, 1, selectedAlarm.hour, selectedAlarm.minute) : new Date();
        }

    }



    Flickable {
        id: mainFlickable
        anchors.top: mainPage.layoutPortrait ? timerColumn.bottom: parent.top;
        anchors.left: mainPage.layoutPortrait ? parent.left : timerColumn.right
        anchors.right: parent.right
        anchors.bottom: buttonsRow.top
        anchors.margins: Theme.itemSpacingMedium
        contentHeight: settingsColumn.childrenRect.height
        clip: true

        Column {
            id: settingsColumn
            spacing: Theme.itemSpacingMedium
            width: parent.width
            height: childrenRect.height


            TextField{
                id: timeField
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatDateTime(timePicker.currentTime, "HH:mm");
                width: Theme.itemWidthSmall
                horizontalAlignment: TextInput.AlignHCenter
                inputMethodHints: Qt.ImhDigitsOnly
                inputMask: "00:00;_"
                // The mask takes any digits, also 25:99
                readonly property bool timeValid: /^([01][0-9]|2[0-3]):[0-5][0-9]$/.test(timeField.text)
                color: timeField.timeValid ? Theme.textColor : Theme.destructiveColor

                onEditingFinished: {
                    if (!timeField.timeValid) {
                        return
                    }
                    var values = text.split(":")
                    timePicker.currentTime = new Date(2000, 1, 1, values[0], values[1])
                }
            }


            Grid {
                id: daysGrid

                spacing: Theme.itemSpacingMedium
                columns: 2
                flow: Grid.TopToBottom

                Repeater {
                    model: daysOfWeekModel
                    CheckBox {
                        anchors.margins: Theme.itemSpacingMedium
                        text: model.short_name
                        checked: model.enabled;
                        onCheckedChanged: {
                            model.enabled = checked
                            mainPage.updateDaysOfWeek()
                        }
                    }
                }
            }

            Label {
                text: enabledDaysOfWeek(mainPage.daysOfWeek)
            }
        }

    }




    // Two buttons with a gap between them and around them, as in the dialogs of Nemo.Controls
    Row {
        id: buttonsRow
        anchors.bottom: parent.bottom;
        anchors.left: parent.left
        anchors.margins: Theme.itemSpacingSmall
        width: parent.width - 2 * Theme.itemSpacingSmall
        height: childrenRect.height
        spacing: Theme.itemSpacingSmall
        Button {
            id: saveButton
            text: (selectedAlarm !== null) ? qsTr("Update") : qsTr("Add")
            primary: true;
            enabled: timeField.timeValid
            width: (parent.width - parent.spacing) / 2
            onClicked: {
                var alarm;
                if (selectedAlarm !== null) {
                    alarm = selectedAlarm;
                } else {
                    alarm = alarmModel.createAlarm()
                }
                alarm.title = qsTr("Alarm")
                alarm.hour = timePicker.currentTime.getHours();
                alarm.minute = timePicker.currentTime.getMinutes();
                alarm.daysOfWeek = mainPage.daysOfWeek
                alarm.enabled = true;
                // Not answered: glacier-alarm-listener stops the ringing, timed snoozes it twice, then closes it
                alarm.maximalTimeoutSnoozeCount = 2
                alarm.save();
                window.pageStack.pop();

            }
        }
        Button {
            id: deleteButton
            text: qsTr("Delete");
            visible: (selectedAlarm !== null)
            width: (parent.width - parent.spacing) / 2
            onClicked: {
                selectedAlarm.deleteAlarm()
                window.pageStack.pop();
            }
        }

        Button {
            id: cancelButton
            visible: (selectedAlarm === null)
            text: qsTr("Cancel")
            width: (parent.width - parent.spacing) / 2
            onClicked: {
                window.pageStack.pop();
            }
        }

    }


}
