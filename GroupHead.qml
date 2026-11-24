pragma ComponentBehavior: Bound
import QtQuick
import "FuseboxHelpers.js" as Helpers

// A provider's accounts together: its mark, name and plan, and for two or
// more subscriptions their combined weekly use, its meter in the accounts'
// weekly column, and how far that is from even pace.
Item {
    id: groupHead

    property var group: ({ provider: "", name: "", keys: false, summary: "", accounts: [] })
    readonly property var pool: groupHead.group.keys ? null
        : Look.pools.find(p => p.provider === groupHead.group.provider) || null
    readonly property var gap: groupHead.pool ? Helpers.poolGap(groupHead.pool) : null

    width: parent ? parent.width : 0
    height: groupLine.height + (groupHead.pool ? Theme.scaled(6) + poolLine.height : 0) + Theme.scaled(12)
    Accessible.role: Accessible.StaticText
    Accessible.name: groupHead.group.name + ", " + groupHead.group.summary
    Accessible.description: groupHead.pool ? [Helpers.percent(Helpers.quotaShare({ used: groupHead.pool.used },
        Fusebox.quotaDisplay)) + " of the combined weekly quota " + Helpers.quotaWord(Fusebox.quotaDisplay),
        Helpers.poolBasis([groupHead.pool]), groupHead.gap ? groupHead.gap.text : ""].filter(part => part).join(", ") : ""

    Item {
        id: groupLine
        y: Theme.scaled(8)
        width: parent.width
        height: Math.max(groupName.implicitHeight, Theme.iconMedium)

        ProviderMark {
            x: Look.pad
            anchors.verticalCenter: parent.verticalCenter
            provider: groupHead.group.provider
            keys: groupHead.group.keys
        }
        Text {
            id: groupName
            x: Look.textX
            anchors.verticalCenter: parent.verticalCenter
            textFormat: Text.PlainText
            text: groupHead.group.name
            font.family: Theme.fontMenu
            font.pixelSize: Theme.typography.secondary
            font.weight: Theme.weightSemibold
            color: Theme.textHi
        }
        Caption {
            anchors.left: groupName.right
            anchors.leftMargin: Theme.scaled(8)
            anchors.baseline: groupName.baseline
            width: Math.min(implicitWidth, parent.width - x - groupGap.implicitWidth - Look.pad - Theme.scaled(12))
            color: Theme.textLow
            text: groupHead.group.summary
        }
        Caption {
            id: groupGap
            anchors.right: parent.right
            anchors.rightMargin: Look.pad
            anchors.baseline: groupName.baseline
            font.features: Theme.tabularNumberFeatures
            color: groupHead.gap && groupHead.gap.level === "warn" ? Theme.amber : Theme.textLow
            text: groupHead.gap ? groupHead.gap.text : ""
        }
    }
    Item {
        id: poolLine
        visible: groupHead.pool !== null
        x: Look.textX
        anchors.top: groupLine.bottom
        anchors.topMargin: Theme.scaled(6)
        width: parent.width - x - Look.pad
        height: poolMeter.implicitHeight

        Caption {
            anchors.verticalCenter: parent.verticalCenter
            width: (parent.width - Look.meterGap) / 2
            color: Theme.textFaint
            text: "Combined"
        }
        MeterBar {
            id: poolMeter
            x: (parent.width + Look.meterGap) / 2
            width: (parent.width - Look.meterGap) / 2
            label: "WK" // i18n: untranslated
            reading: groupHead.pool ? Helpers.quota({ name: "week", used: groupHead.pool.used }, Fusebox.now) : null
            pace: !groupHead.pool || groupHead.pool.pace === null ? -1
                : Fusebox.quotaDisplay === "remaining" ? 1 - groupHead.pool.pace : groupHead.pool.pace
        }
    }
}
