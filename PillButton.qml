pragma ComponentBehavior: Bound
import QtQuick

// A small button with an icon: the breaker's switches and the links out.
Rectangle {
    id: pill

    property string label: ""
    property string glyph: ""
    property bool danger: false
    property string accessibleName: label
    readonly property color ink: pill.danger ? Theme.redText : Theme.textMid
    signal activated()

    implicitWidth: pillRow.implicitWidth + Theme.scaled(18)
    width: implicitWidth
    height: Theme.scaled(26)
    radius: Theme.chipRadius
    opacity: pill.enabled ? 1 : 0.45
    color: pill.danger ? Theme.redBgSoft : pillMouse.containsMouse && pill.enabled ? Theme.chipHover : Theme.hoverFill
    border.width: 1
    border.color: pill.activeFocus ? Theme.accentText : pill.danger ? Theme.redBorder : Theme.hairline
    activeFocusOnTab: pill.enabled && pill.visible
    Accessible.role: Accessible.Button
    Accessible.name: pill.accessibleName
    Accessible.onPressAction: if (pill.enabled) pill.activated()
    Keys.onPressed: event => {
        if (pill.enabled && (event.key === Qt.Key_Return || event.key === Qt.Key_Enter
                || event.key === Qt.Key_Space)) {
            pill.activated();
            event.accepted = true;
        }
    }

    Behavior on color {
        ColorAnimation { duration: Theme.chipFadeDuration }
    }

    Row {
        id: pillRow
        anchors.centerIn: parent
        spacing: Theme.scaled(5)

        Sym {
            visible: pill.glyph !== ""
            anchors.verticalCenter: parent.verticalCenter
            name: pill.glyph
            size: Theme.iconSmall
            color: pill.ink
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: pill.label
            textFormat: Text.PlainText
            font.family: Theme.fontMenu
            font.pixelSize: Theme.typography.metadata
            font.weight: Theme.weightSemibold
            color: pill.ink
        }
    }
    MouseArea {
        id: pillMouse
        anchors.fill: parent
        enabled: pill.enabled
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: pill.activated()
    }
}
