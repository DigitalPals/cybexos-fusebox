pragma ComponentBehavior: Bound
import QtQuick

// A named client's daily token or monthly spending limit, and how far through it is.
Item {
    id: budgetLine

    required property var modelData
    readonly property var entry: modelData

    width: parent ? parent.width : 0
    height: Look.lineHeight
    Accessible.role: Accessible.StaticText
    Accessible.name: budgetLine.entry.name
    Accessible.description: budgetLine.entry.text

    Sym {
        x: Look.pad + (Theme.iconMedium - Theme.iconSmall) / 2
        anchors.verticalCenter: parent.verticalCenter
        name: "speed"
        size: Theme.iconSmall
        color: Theme.textFaint
    }
    Text {
        id: budgetName
        x: Look.textX
        anchors.verticalCenter: parent.verticalCenter
        width: Math.min(implicitWidth, (parent.width - x - Look.pad) * 0.3)
        elide: Text.ElideRight
        textFormat: Text.PlainText
        text: budgetLine.entry.name
        font.family: Theme.fontMenu
        font.pixelSize: Theme.typography.metadata
        font.weight: Theme.weightMedium
        color: Theme.textHi
    }
    BlockMeter {
        x: Look.textX + (parent.width - Look.textX - Look.pad) * 0.3 + Theme.scaled(8)
        anchors.verticalCenter: parent.verticalCenter
        width: Math.max(0, budgetText.x - x - Theme.scaled(10))
        height: 5
        blockWidth: 3
        gap: 2
        value: budgetLine.entry.share
        fillColor: Look.meterTone(budgetLine.entry.level)
    }
    Caption {
        id: budgetText
        anchors.right: parent.right
        anchors.rightMargin: Look.pad
        anchors.verticalCenter: parent.verticalCenter
        font.features: Theme.tabularNumberFeatures
        color: budgetLine.entry.level === "ok" ? Theme.textLow : Look.tone(budgetLine.entry.level)
        text: budgetLine.entry.text
    }
}
