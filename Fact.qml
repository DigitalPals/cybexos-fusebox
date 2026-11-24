pragma ComponentBehavior: Bound
import QtQuick

// A labelled figure on the recessed strip below the faults.
Item {
    id: fact

    property string label: ""
    property string value: ""
    property string level: "ok"
    property bool divider: true

    height: parent ? parent.height : 0
    Accessible.role: Accessible.StaticText
    Accessible.name: fact.label
    Accessible.description: fact.value

    Rectangle {
        visible: fact.divider
        anchors.verticalCenter: parent.verticalCenter
        width: 1
        height: parent.height - Theme.scaled(18)
        color: Theme.hairlineSoft
    }
    Caption {
        id: factLabel
        x: Theme.scaled(10)
        y: Theme.scaled(7)
        width: parent.width - x * 2
        text: fact.label
    }
    Figure {
        anchors.left: factLabel.left
        anchors.top: factLabel.bottom
        anchors.topMargin: 1
        width: factLabel.width
        elide: Text.ElideRight
        text: fact.value
        color: Look.tone(fact.level)
    }
}
