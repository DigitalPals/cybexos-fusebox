pragma ComponentBehavior: Bound
import QtQuick

// One 8px state dot and its word, as Fusebox's own status column.
Row {
    id: status

    property string word: ""
    property color tint: Theme.textDim

    spacing: Theme.scaled(6)

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: 7
        height: 7
        radius: 3.5
        color: status.tint
    }
    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: status.word
        textFormat: Text.PlainText
        font.family: Theme.fontMenu
        font.pixelSize: Theme.typography.metadata
        font.weight: Theme.weightMedium
        font.features: Theme.tabularNumberFeatures
        color: Theme.textMid
    }
}
