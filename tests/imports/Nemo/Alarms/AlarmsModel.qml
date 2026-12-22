import QtQuick

// Stand-in of the model of nemo-qml-plugin-alarms, without timed: the alarms live only in this model.
// It has the roles and functions that the app uses: createAlarm(), and save() and deleteAlarm() of an alarm.
ListModel {
    id: alarmsModel

    property bool populated: true

    property Component alarmComponent: Component {
        QtObject {
            id: alarm
            property string title
            property int hour
            property int minute
            property string daysOfWeek
            property bool enabled
            property int maximalTimeoutSnoozeCount
            function save() {
                alarmsModel.saveAlarm(alarm)
            }
            function deleteAlarm() {
                alarmsModel.deleteAlarm(alarm)
            }
        }
    }

    function createAlarm() {
        return alarmComponent.createObject(alarmsModel)
    }

    function indexOfAlarm(alarm) {
        for (let i = 0; i < count; i++) {
            if (get(i).alarm === alarm) {
                return i
            }
        }
        return -1
    }

    function saveAlarm(alarm) {
        const row = {
            alarm: alarm,
            title: alarm.title,
            hour: alarm.hour,
            minute: alarm.minute,
            daysOfWeek: alarm.daysOfWeek,
            enabled: alarm.enabled
        }
        const index = indexOfAlarm(alarm)
        if (index === -1) {
            append(row)
        } else {
            set(index, row)
        }
    }

    function deleteAlarm(alarm) {
        const index = indexOfAlarm(alarm)
        if (index !== -1) {
            remove(index)
        }
    }
}
