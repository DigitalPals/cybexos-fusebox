pragma ComponentBehavior: Bound
import QtQuick
import "FuseboxHelpers.js" as Helpers

Rectangle {
    id: faultRow

    required property var modelData
    readonly property var fault: modelData
    readonly property bool serious: fault.level === "err"
    readonly property var account: Fusebox.accountById(fault.accountId)
    readonly property string timing: Helpers.faultTiming(fault, Fusebox.now)
    readonly property color wash: serious ? Theme.redBgSoft : Theme.amberBgSoft

    width: parent ? parent.width : 0
    height: faultText.implicitHeight + Theme.scaled(18)
    radius: Theme.chipRadius
    color: faultMouse.containsMouse ? Qt.lighter(wash, 1.25) : wash
    border.width: Theme.focusWidth(faultRow.activeFocus)
    border.color: Theme.focusRing
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: faultRow.fault.title
    Accessible.description: [faultRow.account ? Fusebox.accountName(faultRow.account) : faultRow.fault.providerName,
        Fusebox.privateText(faultRow.fault.detail), faultRow.timing, "opens the Fusebox dashboard"]
        .filter(part => part).join(", ")
    Accessible.onPressAction: Fusebox.openDashboard(faultRow.fault.path)
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
            Fusebox.openDashboard(faultRow.fault.path);
            event.accepted = true;
        } else if (event.key === Qt.Key_Delete || event.key === Qt.Key_Backspace) {
            Fusebox.dismissFault(faultRow.fault);
            event.accepted = true;
        }
    }

    Sym {
        x: Look.pad
        y: Theme.scaled(9) + (faultTitle.implicitHeight - height) / 2
        name: Helpers.faultGlyph(faultRow.fault)
        size: Theme.iconMedium
        color: faultRow.serious ? Theme.redText : Theme.amber
    }
    Column {
        id: faultText
        x: Look.textX
        y: Theme.scaled(9)
        width: parent.width - x - dismissButton.width - Theme.scaled(36)
        spacing: Theme.scaled(2)

        Text {
            id: faultTitle
            width: parent.width
            elide: Text.ElideRight
            textFormat: Text.PlainText
            text: faultRow.fault.title + (faultRow.account
                ? " · " + Fusebox.accountName(faultRow.account) : "")
            font.family: Theme.fontMenu
            font.pixelSize: Theme.typography.secondary
            font.weight: Theme.weightSemibold
            color: faultRow.serious ? Theme.redText : Theme.amber
        }
        Text {
            visible: text !== ""
            width: parent.width
            wrapMode: Text.Wrap
            maximumLineCount: 2
            elide: Text.ElideRight
            textFormat: Text.PlainText
            text: [Fusebox.privateText(faultRow.fault.detail), faultRow.timing]
                .filter(part => part).join(" ")
            font.family: Theme.fontMenu
            font.pixelSize: Theme.typography.metadata
            font.features: Theme.tabularNumberFeatures
            color: Theme.textMid
        }
    }
    Sym {
        anchors.right: dismissButton.left
        anchors.rightMargin: Theme.scaled(6)
        anchors.verticalCenter: parent.verticalCenter
        name: "open_in_new"
        size: Theme.iconSmall
        color: Theme.textDim
    }
    MouseArea {
        id: faultMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: Fusebox.openDashboard(faultRow.fault.path)
    }
    // Above the row's own click area, so dismissing never opens the dashboard.
    Rectangle {
        id: dismissButton
        anchors.right: parent.right
        anchors.rightMargin: Theme.scaled(6)
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.scaled(26)
        height: width
        radius: Theme.chipRadius
        color: dismissMouse.containsMouse || dismissButton.activeFocus ? Theme.hoverFill : "transparent"
        border.width: Theme.focusWidth(dismissButton.activeFocus)
        border.color: Theme.focusRing
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: "Dismiss " + faultRow.fault.title
        Accessible.description: "Hidden until it clears or changes"
        Accessible.onPressAction: Fusebox.dismissFault(faultRow.fault)
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
                Fusebox.dismissFault(faultRow.fault);
                event.accepted = true;
            }
        }

        Sym {
            anchors.centerIn: parent
            name: "close"
            size: Theme.iconSmall
            color: dismissMouse.containsMouse ? Theme.textHi : Theme.textDim
        }
        MouseArea {
            id: dismissMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: Fusebox.dismissFault(faultRow.fault)
        }
    }
}
