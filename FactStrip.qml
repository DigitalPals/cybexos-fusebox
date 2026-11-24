pragma ComponentBehavior: Bound
import QtQuick

// A run of labelled figures on one recessed strip. Keyed by count, so values
// that move with the clock update in place instead of rebuilding.
Rectangle {
    id: strip

    property var facts: []
    property color fill: Theme.chip

    width: parent ? parent.width : 0
    height: Theme.scaled(46)
    radius: Theme.chipRadius
    color: strip.fill

    Row {
        anchors.fill: parent

        Repeater {
            model: strip.facts.length

            Fact {
                required property int index
                readonly property var fact: strip.facts[index] || ({})

                width: strip.width / Math.max(1, strip.facts.length)
                divider: index > 0
                label: fact.label || ""
                value: fact.value || ""
                level: fact.level || "ok"
            }
        }
    }
}
