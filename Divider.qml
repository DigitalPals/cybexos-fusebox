pragma ComponentBehavior: Bound
import QtQuick

// A thin rule between the Activity card's blocks.
Item {
    width: parent ? parent.width : 0
    height: Theme.scaled(9)

    Rectangle {
        x: Look.pad
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width - Look.pad * 2
        height: 1
        color: Theme.hairlineSoft
    }
}
