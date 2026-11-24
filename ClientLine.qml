pragma ComponentBehavior: Bound
import QtQuick
import "FuseboxHelpers.js" as Helpers

// A key and address using Fusebox now: requests in flight, an open socket, or
// a request in the last five minutes.
Item {
    id: clientLine

    required property var modelData
    readonly property var entry: modelData

    width: parent ? parent.width : 0
    height: Look.lineHeight
    Accessible.role: Accessible.StaticText
    Accessible.name: clientLine.entry.name
    Accessible.description: [clientLine.entry.full, Helpers.connectedState(clientLine.entry, Fusebox.now)]
        .filter(part => part).join(", ")

    Rectangle {
        x: Look.pad + (Theme.iconMedium - width) / 2
        anchors.verticalCenter: parent.verticalCenter
        width: 7
        height: 7
        radius: 3.5
        color: clientLine.entry.busy ? Theme.ok : Theme.textFaint
    }
    Text {
        id: clientName
        x: Look.textX
        anchors.verticalCenter: parent.verticalCenter
        width: Math.min(implicitWidth, (parent.width - x - Look.pad) * 0.45)
        elide: Text.ElideRight
        textFormat: Text.PlainText
        text: clientLine.entry.name
        font.family: Theme.fontMenu
        font.pixelSize: Theme.typography.metadata
        font.weight: Theme.weightMedium
        color: Theme.textHi
    }
    Caption {
        anchors.left: clientName.right
        anchors.leftMargin: Theme.scaled(8)
        anchors.baseline: clientName.baseline
        width: Math.max(0, clientState.x - x - Theme.scaled(10))
        font.features: Theme.tabularNumberFeatures
        color: Theme.textLow
        text: clientLine.entry.where
    }
    Caption {
        id: clientState
        anchors.right: parent.right
        anchors.rightMargin: Look.pad
        anchors.baseline: clientName.baseline
        font.features: Theme.tabularNumberFeatures
        color: clientLine.entry.busy ? Theme.ok : Theme.textFaint
        text: Helpers.connectedState(clientLine.entry, Fusebox.now)
    }
}
