pragma ComponentBehavior: Bound
import QtQuick
import "FuseboxHelpers.js" as Helpers

// One client's share of a window: its name, a bar across the whole window in
// the meter's colour, and the points. Other use is greyed.
Item {
    id: shareRow

    property string name: ""
    property real points: 0
    property bool other: false
    property string level: "ok"

    width: parent ? parent.width : 0
    height: shareName.implicitHeight
    Accessible.role: Accessible.StaticText
    Accessible.name: shareRow.name
    Accessible.description: Helpers.percent(shareRow.points) + " of the window"

    Caption {
        id: shareName
        width: Math.round(parent.width * 0.4)
        text: shareRow.name
        color: shareRow.other ? Theme.textFaint : Theme.textMid
    }
    Rectangle {
        anchors.left: shareName.right
        anchors.leftMargin: Theme.scaled(8)
        anchors.right: sharePercent.left
        anchors.rightMargin: Theme.scaled(8)
        anchors.verticalCenter: parent.verticalCenter
        height: 4
        radius: 2
        color: Theme.hairline

        Rectangle {
            width: Math.max(2, parent.width * Math.min(100, shareRow.points) / 100)
            height: parent.height
            radius: 2
            color: shareRow.other ? Theme.textFaint : Look.meterTone(shareRow.level)
        }
    }
    Caption {
        id: sharePercent
        anchors.right: parent.right
        width: Theme.scaled(34)
        horizontalAlignment: Text.AlignRight
        font.features: Theme.tabularNumberFeatures
        text: Helpers.percent(shareRow.points)
    }
}
