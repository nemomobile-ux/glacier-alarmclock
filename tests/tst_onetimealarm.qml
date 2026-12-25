import QtQuick
import QtTest
import Nemo
import Nemo.Controls

// Runs the application window with the stand-in of Nemo.Alarms in imports
Item {
    id: root

    property var app: null

    Component {
        id: alarmComponent

        // Stand-in of the Alarm object of nemo-qml-plugin-alarms
        QtObject {
            property string title
            property int hour
            property int minute
            property string daysOfWeek: "unchanged"
            property bool enabled: false
            property int maximalTimeoutSnoozeCount: 0
            property int saves: 0
            function save() {
                saves++
            }
        }
    }

    TestCase {
        name: "OneTimeAlarm"
        when: windowShown

        function initTestCase() {
            const component = Qt.createComponent(Qt.resolvedUrl("../src/qml/glacier-alarmclock.qml"))
            verify(component.status === Component.Ready, component.errorString())
            root.app = component.createObject(root, { visible: true })
            verify(root.app !== null)
        }

        function cleanupTestCase() {
            root.app.destroy()
        }

        function find(item, check) {
            let found = []
            for (const child of item.children) {
                if (check(child)) {
                    found.push(child)
                }
                found = found.concat(find(child, check))
            }
            return found
        }

        function checkBoxes(page) {
            return find(page, (item) => item instanceof CheckBox)
        }

        function pushPage(alarmModel, selectedAlarm) {
            const page = root.app.pageStack.push(Qt.resolvedUrl("../src/qml/pages/AddAlarmPage.qml"),
                                                 { alarmModel: alarmModel, selectedAlarm: selectedAlarm })
            tryCompare(root.app.pageStack, "busy", false)
            return page
        }

        function popPage() {
            root.app.pageStack.pop()
            tryCompare(root.app.pageStack, "busy", false)
        }

        function test_label_data() {
            return [
                { tag: "no day", days: "", label: "Once" },
                { tag: "all days", days: "mtwTfsS", label: "Whole week" },
                { tag: "two days", days: "mw", label: "Mon Wed " }
            ]
        }

        function test_label(data) {
            compare(root.app.enabledDaysOfWeek(data.days), data.label)
        }

        function test_addOnceAlarm() {
            const alarm = createTemporaryObject(alarmComponent, root)
            const page = pushPage({ createAlarm: () => alarm }, null)
            const boxes = checkBoxes(page)
            compare(boxes.length, 7)
            for (const box of boxes) {
                verify(box.checked)
                box.checked = false
            }
            compare(page.daysOfWeek, "")
            compare(find(page, (item) => item.text === "Once").length, 1)

            const add = find(page, (item) => item.text === "Add" && item.clicked !== undefined)
            compare(add.length, 1)
            add[0].clicked()
            tryCompare(root.app.pageStack, "busy", false)
            compare(alarm.daysOfWeek, "")
            verify(alarm.enabled)
            compare(alarm.maximalTimeoutSnoozeCount, 2)
            compare(alarm.saves, 1)
            compare(root.app.pageStack.depth, 1)
        }

        // 25:99 is shown in red, does not move the dial and cannot be saved; the dial makes the field valid again
        function test_invalidTime() {
            const selected = createTemporaryObject(alarmComponent, root, { hour: 7, minute: 30, daysOfWeek: "" })
            const page = pushPage(null, selected)
            const field = find(page, (item) => item.inputMask !== undefined)[0]
            const picker = find(page, (item) => item instanceof TimePicker)[0]
            const save = find(page, (item) => item.text === "Update" && item.clicked !== undefined)[0]
            compare(field.text, "07:30")
            verify(save.enabled)

            field.forceActiveFocus()
            field.cursorPosition = 0
            for (const digit of "2599") {
                keyClick(digit)
            }
            keyClick(Qt.Key_Return)
            compare(field.text, "25:99")
            compare(Qt.formatTime(picker.currentTime, "hh:mm"), "07:30")
            verify(Qt.colorEqual(field.color, Theme.destructiveColor))
            verify(!save.enabled)

            picker.currentTime = new Date(2000, 1, 1, 8, 15)
            compare(field.text, "08:15")
            verify(Qt.colorEqual(field.color, Theme.textColor))
            verify(save.enabled)
            popPage()
        }

        // The days of the previous alarm must not stay selected for a new one
        function test_newAlarmAfterOnceAlarm() {
            const once = createTemporaryObject(alarmComponent, root, { daysOfWeek: "" })
            let page = pushPage(null, once)
            for (const box of checkBoxes(page)) {
                verify(!box.checked)
            }
            compare(page.daysOfWeek, "")
            popPage()

            page = pushPage(null, null)
            for (const box of checkBoxes(page)) {
                verify(box.checked)
            }
            compare(page.daysOfWeek, "mtwTfsS")
            compare(find(page, (item) => item.text === "Whole week").length, 1)
            popPage()
        }
    }
}
