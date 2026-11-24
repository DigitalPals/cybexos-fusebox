pragma ComponentBehavior: Bound
import QtQuick

// Requests per minute for the last hour: sixty fixed slots that read their
// minute, so the bars persist while the clock moves them along. Failures
// stack in red, and the current minute is lit.
Item {
    id: chart

    property var bars: []
    property real peak: 4

    Row {
        id: barRow
        readonly property real slot: width / 60
        anchors.fill: parent

        Repeater {
            model: 60

            Item {
                id: barSlot
                required property int index
                readonly property var bucket: chart.bars[index] || ({ requests: 0, failed: 0, current: false })

                width: barRow.slot
                height: barRow.height

                Rectangle {
                    anchors.bottom: parent.bottom
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: Math.max(1, barRow.slot - 2)
                    height: barSlot.bucket.requests > 0
                        ? Math.max(2, barSlot.bucket.requests / chart.peak * parent.height) : 1
                    radius: 1
                    color: barSlot.bucket.requests === 0 ? Theme.hairline
                        : barSlot.bucket.current ? Theme.accentText : Qt.alpha(Theme.accentText, 0.45)
                }
                Rectangle {
                    visible: barSlot.bucket.failed > 0
                    anchors.bottom: parent.bottom
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: Math.max(1, barRow.slot - 2)
                    height: Math.max(2, barSlot.bucket.failed / chart.peak * parent.height)
                    radius: 1
                    color: Theme.red
                }
            }
        }
    }
}
