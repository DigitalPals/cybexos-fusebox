pragma ComponentBehavior: Bound
import QtQuick
import "FuseboxHelpers.js" as Helpers

// A coding session pinned to an account: its program and model, since when,
// what it used of the account's windows and where it came from.
Column {
    id: sessionRow

    required property var modelData
    property var account: null
    readonly property var session: modelData
    readonly property string usage: Helpers.sessionQuota(sessionRow.account, sessionRow.session)
    readonly property string origin: Helpers.originText(sessionRow.session, Fusebox.hideEmails)

    width: parent ? parent.width : 0
    spacing: Theme.scaled(1)
    Accessible.role: Accessible.StaticText
    Accessible.name: (sessionRow.session.client || "Session") + (sessionRow.session.model ? ", " + sessionRow.session.model : "")
    Accessible.description: [sessionRow.session.active ? "a request in flight" : "", sessionRow.usage,
        sessionRow.origin].filter(part => part).join(", ")

    Item {
        width: parent.width
        height: sessionTitle.implicitHeight

        // The in-flight dot sits after the title, so every title starts at the same edge.
        Text {
            id: sessionTitle
            width: Math.min(implicitWidth, parent.width - sessionSince.implicitWidth - Theme.scaled(26))
            elide: Text.ElideRight
            textFormat: Text.PlainText
            text: [sessionRow.session.client || "Session", sessionRow.session.model || ""]
                .filter(part => part).join(" · ")
            font.family: Theme.fontMenu
            font.pixelSize: Theme.typography.metadata
            font.weight: Theme.weightMedium
            color: Theme.textHi
        }
        Rectangle {
            visible: sessionRow.session.active
            anchors.left: sessionTitle.right
            anchors.leftMargin: Theme.scaled(6)
            anchors.verticalCenter: sessionTitle.verticalCenter
            width: 6
            height: 6
            radius: 3
            color: Theme.ok
        }
        Caption {
            id: sessionSince
            anchors.right: parent.right
            font.features: Theme.tabularNumberFeatures
            color: Theme.textFaint
            text: sessionRow.session.since ? "since " + Helpers.when(sessionRow.session.since, Fusebox.now)
                : sessionRow.session.lastSeen ? "seen " + Helpers.ago(Fusebox.now - sessionRow.session.lastSeen) : ""
        }
    }
    Caption {
        visible: text !== ""
        width: parent.width
        font.features: Theme.tabularNumberFeatures
        color: Theme.textLow
        text: [sessionRow.usage, sessionRow.origin].filter(part => part).join(" · ")
    }
}
