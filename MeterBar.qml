pragma ComponentBehavior: Bound
import QtQuick
import "FuseboxHelpers.js" as Helpers

// A quota meter: 20 blocks of 5%, as wide as its column allows, filled and
// labelled with the share used or left. Amber from 75% used and red from 95%,
// either way. A thin mark stands where even pace would be by now; it turns
// amber when this pace uses the window up before it resets.
Item {
    id: bar

    property string label: ""
    property var reading: null
    // 0 to 1 in the meter's own direction, or -1 without a reset time.
    property real pace: -1
    property bool early: false
    readonly property var share: Helpers.quotaShare(bar.reading, Fusebox.quotaDisplay)

    implicitHeight: barPercent.implicitHeight

    Text {
        id: barLabel
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.scaled(24)
        text: bar.label
        font.family: Theme.fontMenu
        font.pixelSize: Theme.typography.section
        font.weight: Theme.weightSemibold
        font.letterSpacing: 0.5
        color: Theme.textFaint
    }
    Item {
        id: blocks

        readonly property int room: bar.width - barLabel.width - barPercent.width - Theme.scaled(12)
        readonly property int blockWidth: Math.max(2, Math.floor((blocks.room + 2) / 20) - 2)

        x: barLabel.width + Theme.scaled(6)
        anchors.verticalCenter: parent.verticalCenter
        // Exactly twenty blocks of five percent.
        width: 20 * (blocks.blockWidth + 2) - 2
        height: 7

        BlockMeter {
            anchors.fill: parent
            blockWidth: blocks.blockWidth
            gap: 2
            value: bar.reading ? bar.share / 100 : 0
            fillColor: Look.meterTone(bar.reading ? bar.reading.level : "ok")
        }
        Rectangle {
            visible: bar.reading !== null && bar.pace >= 0
            x: Math.round(Math.max(0, bar.pace) * (parent.width - width))
            y: -2
            width: 2
            height: parent.height + 4
            radius: 1
            color: bar.early ? Theme.amber : Theme.textMid
        }
    }
    Text {
        id: barPercent
        anchors.left: blocks.right
        anchors.leftMargin: Theme.scaled(6)
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.scaled(34)
        text: bar.reading ? Helpers.percent(bar.share) : "–"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.fontNumeric
        font.pixelSize: Theme.typography.metadata
        font.weight: Theme.weightMedium
        font.features: Theme.tabularNumberFeatures
        color: bar.reading ? Look.tone(bar.reading.level) : Theme.textFaint
    }
}
