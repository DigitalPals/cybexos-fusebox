pragma ComponentBehavior: Bound
import QtQuick

// A row of choices with one picked: the Used / Left switch and an account's
// priority. Arrow keys move the choice and the focus together.
Rectangle {
    id: seg

    // [{ value, label, description }]
    property var options: []
    property var current
    property string accessibleName: ""
    signal picked(var value)

    width: segRow.implicitWidth + 4
    height: Theme.scaled(22)
    radius: Theme.chipRadius
    color: Theme.chip
    opacity: seg.enabled ? 1 : 0.5
    Accessible.role: Accessible.Grouping
    Accessible.name: seg.accessibleName

    Row {
        id: segRow
        anchors.centerIn: parent
        spacing: 2

        Repeater {
            id: segments
            model: seg.options

            Rectangle {
                id: segment

                required property var modelData
                required property int index
                readonly property bool chosen: seg.current === segment.modelData.value

                function pick(at) {
                    const option = seg.options[at];
                    if (option && seg.enabled && option.value !== seg.current)
                        seg.picked(option.value);
                }
                function step(delta) {
                    const next = Math.max(0, Math.min(seg.options.length - 1, segment.index + delta));
                    segment.pick(next);
                    const item = segments.itemAt(next);
                    if (item)
                        item.forceActiveFocus();
                }

                width: segmentText.implicitWidth + Theme.scaled(14)
                height: seg.height - 4
                radius: Theme.chipRadius - 2
                color: segment.chosen ? Theme.chipHover
                    : segmentMouse.containsMouse && seg.enabled ? Theme.hoverFill : "transparent"
                border.width: Theme.focusWidth(segment.activeFocus)
                border.color: Theme.focusRing
                activeFocusOnTab: segment.chosen && seg.enabled
                Accessible.role: Accessible.RadioButton
                Accessible.name: segment.modelData.description || segment.modelData.label
                Accessible.checked: segment.chosen
                Accessible.onPressAction: segment.pick(segment.index)
                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Left || event.key === Qt.Key_Right) {
                        segment.step(event.key === Qt.Key_Left ? -1 : 1);
                        event.accepted = true;
                    } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter
                            || event.key === Qt.Key_Space) {
                        segment.pick(segment.index);
                        event.accepted = true;
                    }
                }

                Behavior on color {
                    ColorAnimation { duration: Theme.chipFadeDuration }
                }

                Text {
                    id: segmentText
                    anchors.centerIn: parent
                    text: segment.modelData.label
                    font.family: Theme.fontMenu
                    font.pixelSize: Theme.typography.metadata
                    font.weight: segment.chosen ? Theme.weightSemibold : Theme.weightMedium
                    color: segment.chosen ? Theme.textHi : Theme.textDim
                }
                MouseArea {
                    id: segmentMouse
                    anchors.fill: parent
                    enabled: seg.enabled
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: segment.pick(segment.index)
                }
            }
        }
    }
}
