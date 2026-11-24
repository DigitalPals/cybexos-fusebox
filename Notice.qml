pragma ComponentBehavior: Bound
import QtQuick

// Something about an account worth a box of its own, with its action on
// the right, as the dashboard's drawer shows cooldowns and errors.
Rectangle {
    id: notice

    property string tone: "info"
    property string glyph: "info"
    property string title: ""
    property string body: ""
    property bool mono: false
    default property alias actions: noticeActions.data
    readonly property color ink: tone === "error" ? Theme.redText : tone === "warn" ? Theme.amber : Theme.textMid

    width: parent ? parent.width : 0
    height: Math.max(noticeText.implicitHeight, noticeActions.height) + Theme.scaled(18)
    radius: Theme.chipRadius
    color: tone === "error" ? Theme.redBgSoft : tone === "warn" ? Theme.amberBgSoft : Theme.panelSurface
    border.width: 1
    border.color: tone === "error" ? Theme.redBorder : tone === "warn" ? Theme.amberBorder : Theme.hairlineSoft
    Accessible.role: Accessible.StaticText
    Accessible.name: notice.title
    Accessible.description: notice.body

    Sym {
        x: Theme.scaled(10)
        y: Theme.scaled(10)
        name: notice.glyph
        size: Theme.iconSmall
        color: notice.ink
    }
    Column {
        id: noticeText
        x: Theme.scaled(32)
        y: Theme.scaled(9)
        width: parent.width - x - noticeActions.width - Theme.scaled(20)
        spacing: Theme.scaled(2)

        Text {
            width: parent.width
            elide: Text.ElideRight
            textFormat: Text.PlainText
            text: notice.title
            font.family: Theme.fontMenu
            font.pixelSize: Theme.typography.metadata
            font.weight: Theme.weightSemibold
            color: notice.ink
        }
        Text {
            visible: text !== ""
            width: parent.width
            wrapMode: Text.Wrap
            maximumLineCount: 4
            elide: Text.ElideRight
            textFormat: Text.PlainText
            text: notice.body
            lineHeight: 1.15
            font.family: notice.mono ? Theme.fontMono : Theme.fontMenu
            font.pixelSize: Theme.typography.metadata
            font.features: Theme.tabularNumberFeatures
            color: Theme.textMid
        }
    }
    Row {
        id: noticeActions
        anchors.right: parent.right
        anchors.rightMargin: Theme.scaled(9)
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.scaled(6)
    }
}
