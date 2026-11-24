pragma ComponentBehavior: Bound
import QtQuick
import "FuseboxHelpers.js" as Helpers

// One finished request on one line: the provider's mark, the model, its
// account and client key, status and time. A failure's reason follows in
// red; timing, tokens and tags are read to screen readers, and the typical
// time to first token is on the load card.
Item {
    id: requestLine

    required property var modelData
    readonly property var request: modelData
    readonly property var account: Fusebox.accountById(request.accountId)
    readonly property string result: Helpers.outcome(request)
    readonly property bool showError: result === "failed" && !!request.error
    readonly property real room: Math.max(0, statusPill.x - Theme.scaled(10) - Look.textX)

    width: parent ? parent.width : 0
    height: Look.lineHeight + (requestLine.showError ? requestError.implicitHeight + Theme.scaled(4) : 0)
    Accessible.role: Accessible.StaticText
    Accessible.name: Helpers.clientLabel(request) + " to " + request.model
    Accessible.description: ["status " + request.status, Helpers.requestMetrics(request),
        Helpers.requestTags(request).join(", "), Helpers.originText(request, Fusebox.hideEmails),
        requestLine.showError ? Fusebox.privateText(request.error) : ""].filter(part => part).join(", ")

    Item {
        width: parent.width
        height: Look.lineHeight

        ProviderMark {
            x: Look.pad
            anchors.verticalCenter: parent.verticalCenter
            provider: requestLine.request.provider
            size: Theme.iconSmall
        }
        Text {
            id: requestModel
            x: Look.textX
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, requestLine.room * 0.42)
            elide: Text.ElideRight
            textFormat: Text.PlainText
            text: requestLine.request.model || "—"
            font.family: Theme.fontMono
            font.pixelSize: Theme.typography.metadata
            font.weight: Theme.weightMedium
            color: Theme.textHi
        }
        // The account, then the named client key it came with.
        Caption {
            x: Look.textX + requestLine.room * 0.42 + Theme.scaled(8)
            anchors.baseline: requestModel.baseline
            width: Math.max(0, requestLine.room * 0.58 - Theme.scaled(8))
            color: Theme.textLow
            text: [requestLine.account ? Fusebox.accountName(requestLine.account)
                : Fusebox.privateText(requestLine.request.account) || "No account",
                requestLine.request.keyLabel ? (Fusebox.hideEmails ? Helpers.HIDDEN : requestLine.request.keyLabel) : ""]
                .filter(part => part).join(" · ")
        }
        Rectangle {
            id: statusPill
            anchors.right: requestTime.left
            anchors.rightMargin: Theme.scaled(8)
            anchors.verticalCenter: parent.verticalCenter
            width: Theme.scaled(36)
            height: statusText.implicitHeight + Theme.scaled(4)
            radius: height / 2
            color: requestLine.result === "failed" ? Theme.redBgSoft
                : requestLine.result === "cancelled" ? Theme.hairlineSoft : Theme.okBgSoft

            Text {
                id: statusText
                anchors.centerIn: parent
                text: requestLine.request.status
                font.family: Theme.fontNumeric
                font.pixelSize: Theme.typography.metadata
                font.weight: Theme.weightSemibold
                font.features: Theme.tabularNumberFeatures
                color: requestLine.result === "failed" ? Theme.redText
                    : requestLine.result === "cancelled" ? Theme.textDim : Theme.ok
            }
        }
        Caption {
            id: requestTime
            anchors.right: parent.right
            anchors.rightMargin: Look.pad
            anchors.baseline: requestModel.baseline
            width: Theme.scaled(38)
            horizontalAlignment: Text.AlignRight
            font.features: Theme.tabularNumberFeatures
            color: Theme.textFaint
            text: Helpers.when(requestLine.request.at, Fusebox.now)
        }
    }
    Caption {
        id: requestError
        visible: requestLine.showError
        x: Look.textX
        y: Look.lineHeight - Theme.scaled(4)
        width: parent.width - x - Look.pad
        font.family: Theme.fontMono
        color: Theme.redText
        text: requestLine.showError ? Fusebox.privateText(requestLine.request.error) : ""
    }
}
