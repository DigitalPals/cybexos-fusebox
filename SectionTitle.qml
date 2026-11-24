pragma ComponentBehavior: Bound
import QtQuick

// A section's small-caps title on the grid's edges, with an optional detail
// and link on the right.
Item {
    id: section

    property string label: ""
    property string detail: ""
    property string action: ""
    property string actionName: section.action
    // Top-level sections align with the rows' padding; details sit flush.
    property int inset: Look.pad
    signal acted()

    width: parent ? parent.width : 0
    height: sectionLabel.implicitHeight

    Text {
        id: sectionLabel
        x: section.inset
        text: section.label.toUpperCase()
        font.family: Theme.fontMenu
        font.pixelSize: Theme.typography.section
        font.weight: Theme.weightSemibold
        font.letterSpacing: 1
        color: Theme.textFaint
    }
    LinkText {
        id: sectionAction
        visible: section.action !== ""
        anchors.right: parent.right
        anchors.rightMargin: section.inset
        anchors.baseline: sectionLabel.baseline
        text: section.action
        font.pixelSize: Theme.typography.metadata
        accessibleName: section.actionName
        onClicked: section.acted()
    }
    Caption {
        anchors.right: sectionAction.visible ? sectionAction.left : parent.right
        anchors.rightMargin: sectionAction.visible ? Theme.scaled(8) : section.inset
        anchors.baseline: sectionLabel.baseline
        width: Math.max(0, Math.min(implicitWidth, parent.width - section.inset * 2 - sectionLabel.implicitWidth
            - (sectionAction.visible ? sectionAction.implicitWidth + Theme.scaled(8) : 0) - Theme.scaled(12)))
        horizontalAlignment: Text.AlignRight
        text: section.detail
        font.features: Theme.tabularNumberFeatures
        color: Theme.textFaint
    }
}
