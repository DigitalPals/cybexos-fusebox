pragma ComponentBehavior: Bound
import QtQuick
import "FuseboxHelpers.js" as Helpers

// An account on the shared grid: its name and status on the first line, its
// 5-hour and weekly meters filling the second, in the same columns on every
// row. The provider's mark is on its group's head, so the icon column is empty.
Rectangle {
    id: circuit

    required property var modelData
    // A group whose accounts share a plan names it once, on its head.
    property bool showPlan: true
    readonly property var account: modelData
    readonly property var circuitState: Helpers.accountState(account, Fusebox.load, Fusebox.now)
    readonly property bool open: Look.expanded === account.id
    readonly property int sessionCount: Helpers.sessions(account, Fusebox.load)
    readonly property bool metered: account.windows.length > 0
    readonly property var detail: Fusebox.activity[account.id] || null
    readonly property bool acting: Fusebox.actionBusy && Fusebox.actionAccount === account.id
    readonly property var result: Fusebox.actionResult && Fusebox.actionResult.account === account.id
        ? Fusebox.actionResult : null
    readonly property string plan: circuit.showPlan ? Helpers.planName(circuit.account) : ""

    width: parent ? parent.width : 0
    height: circuitBody.implicitHeight + Theme.scaled(14)
    radius: Theme.chipRadius
    color: circuit.open ? Theme.chip : circuitMouse.containsMouse ? Theme.hoverFill : "transparent"
    opacity: account.disabled ? 0.7 : 1

    Behavior on color {
        ColorAnimation { duration: Theme.chipFadeDuration }
    }

    // The name and meters are the disclosure; the breaker buttons below sit
    // outside it so they never also toggle the row.
    MouseArea {
        id: circuitMouse
        width: parent.width
        height: circuitBody.y + head.height + (meters.visible ? circuitBody.spacing + meters.height : 0)
            + Theme.scaled(6)
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: Look.toggle(circuit.account.id)
    }

    Column {
        id: circuitBody
        x: Look.textX
        y: Theme.scaled(7)
        width: parent.width - x - Look.pad
        spacing: Theme.scaled(5)

        Item {
            id: head
            width: parent.width
            height: Math.max(nameText.implicitHeight, statusRow.implicitHeight)
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: Fusebox.accountName(circuit.account) + ", " + Helpers.providerName(circuit.account)
                + (Helpers.planName(circuit.account) ? " " + Helpers.planName(circuit.account) : "")
            // The label shows sessions; a screen reader also hears requests in progress.
            Accessible.description: [circuit.circuitState.word,
                circuit.sessionCount > 0 ? Helpers.statusText(circuit.circuitState, circuit.sessionCount, 0) : "",
                circuit.open ? "details shown" : "show details"].filter(part => part).join(", ")
            Accessible.onPressAction: Look.toggle(circuit.account.id)
            Keys.onPressed: event => {
                if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
                    Look.toggle(circuit.account.id);
                    event.accepted = true;
                }
            }

            Rectangle {
                anchors.fill: parent
                anchors.margins: -3
                visible: head.activeFocus
                radius: Theme.chipRadius
                color: "transparent"
                border.width: 1
                border.color: Theme.accentText
            }
            Text {
                id: nameText
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, parent.width - planTag.width - reviewTag.width
                    - statusRow.width - Theme.scaled(20))
                elide: Text.ElideRight
                textFormat: Text.PlainText
                text: Fusebox.accountName(circuit.account)
                font.family: Theme.fontMenu
                font.pixelSize: Theme.typography.secondary
                font.weight: Theme.weightMedium
                color: Theme.textHi
            }
            Rectangle {
                id: planTag
                visible: circuit.plan !== ""
                anchors.left: nameText.right
                anchors.leftMargin: visible ? Theme.scaled(6) : 0
                anchors.verticalCenter: parent.verticalCenter
                width: visible ? planText.implicitWidth + Theme.scaled(10) : 0
                height: planText.implicitHeight + Theme.scaled(2)
                radius: Theme.scaled(4)
                color: Theme.hairlineSoft

                Text {
                    id: planText
                    anchors.centerIn: parent
                    text: circuit.plan
                    font.family: Theme.fontMenu
                    font.pixelSize: Theme.typography.section
                    font.weight: Theme.weightSemibold
                    color: Theme.textLow
                }
            }
            // An unresolved reset spend, as the dashboard's "Review reset".
            Rectangle {
                id: reviewTag
                visible: !!circuit.account.bankedReview
                anchors.left: planTag.right
                anchors.leftMargin: visible ? Theme.scaled(6) : 0
                anchors.verticalCenter: parent.verticalCenter
                width: visible ? reviewText.implicitWidth + Theme.scaled(10) : 0
                height: reviewText.implicitHeight + Theme.scaled(2)
                radius: Theme.scaled(4)
                color: Theme.amberBgSoft

                Text {
                    id: reviewText
                    anchors.centerIn: parent
                    text: "Review reset"
                    font.family: Theme.fontMenu
                    font.pixelSize: Theme.typography.section
                    font.weight: Theme.weightSemibold
                    color: Theme.amber
                }
            }
            Status {
                id: statusRow
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                word: Helpers.statusText(circuit.circuitState, circuit.sessionCount,
                    Helpers.inFlight(circuit.account, Fusebox.load))
                tint: Look.statusTone(circuit.circuitState)
            }
        }

        // The 5-hour and weekly meters, each filling half the row.
        Item {
            id: meters
            visible: circuit.metered
            width: parent.width
            height: shortMeter.implicitHeight

            QuotaMeter {
                id: shortMeter
                width: (parent.width - Look.meterGap) / 2
                account: circuit.account
                short: true
            }
            QuotaMeter {
                x: (parent.width + Look.meterGap) / 2
                width: (parent.width - Look.meterGap) / 2
                account: circuit.account
                short: false
            }
        }

        // ---- details ----
        Column {
            id: details
            visible: circuit.open
            width: parent.width
            topPadding: Theme.scaled(6)
            spacing: Theme.scaled(10)

            readonly property var series: circuit.detail && circuit.detail.series ? circuit.detail.series : []
            readonly property var accountBars: Helpers.bars(details.series, Fusebox.now)
            readonly property int accountTotal: details.accountBars.reduce((sum, b) => sum + b.requests, 0)
            readonly property string pauses: Helpers.pauseText(circuit.account, Fusebox.now)
            readonly property var windows: Helpers.windowDetails(circuit.account, Fusebox.now, Fusebox.hideEmails)
            readonly property var sessions: Helpers.namedSessions(circuit.detail)
            readonly property int pinned: circuit.detail && !circuit.detail.error ? circuit.detail.sessions.length : 0

            Caption {
                width: parent.width
                font.features: Theme.tabularNumberFeatures
                color: Theme.textLow
                text: Helpers.accountSubtitle(circuit.account, Fusebox.now)
            }

            Notice {
                visible: details.pauses !== ""
                tone: "warn"
                glyph: "schedule"
                title: circuit.account.cooldowns.some(c => c.kind === "quota" && c.until > Fusebox.now)
                    ? "Usage limit used up" : "Paused"
                body: details.pauses

                PillButton {
                    enabled: !Fusebox.actionBusy
                    label: circuit.acting && Fusebox.actionName === "reset" ? "Clearing…" : "Clear"
                    accessibleName: "Clear cooldowns of " + Fusebox.accountName(circuit.account)
                    onActivated: Fusebox.runAction(circuit.account.id, "reset")
                }
            }
            Notice {
                visible: !!circuit.account.lastError
                tone: "error"
                glyph: "error"
                mono: true
                title: circuit.circuitState.signin ? "Sign-in expired" : "Last error"
                body: Fusebox.privateText(circuit.account.lastError)

                // Signing in again needs the dashboard: its redirects go to the server.
                PillButton {
                    visible: !!circuit.circuitState.signin
                    label: "Sign in"
                    glyph: "open_in_new"
                    accessibleName: "Sign in to " + Fusebox.accountName(circuit.account) + " again in the Fusebox dashboard"
                    onActivated: Fusebox.openDashboard("#/accounts/" + encodeURIComponent(circuit.account.id))
                }
                PillButton {
                    visible: !circuit.circuitState.signin && details.pauses === ""
                    enabled: !Fusebox.actionBusy
                    label: circuit.acting && Fusebox.actionName === "reset" ? "Clearing…" : "Clear"
                    accessibleName: "Clear the error of " + Fusebox.accountName(circuit.account)
                    onActivated: Fusebox.runAction(circuit.account.id, "reset")
                }
            }
            FactStrip {
                fill: Theme.panelSurface
                facts: Helpers.accountFacts(circuit.account, circuit.detail, Fusebox.now)
            }

            // Each meter's window: its pace, when it resets or runs out, and
            // who used it. Keyed by count, as the clock moves the windows along.
            Repeater {
                model: details.windows.length

                Column {
                    id: windowBlock

                    required property int index
                    readonly property var entry: details.windows[index]
                        || ({ title: "", timing: "", level: "ok", rate: "", rows: [], meterLevel: "ok" })

                    width: details.width
                    spacing: Theme.scaled(4)

                    Item {
                        width: parent.width
                        height: windowName.implicitHeight

                        Text {
                            id: windowName
                            textFormat: Text.PlainText
                            text: windowBlock.entry.title
                            font.family: Theme.fontMenu
                            font.pixelSize: Theme.typography.metadata
                            font.weight: Theme.weightSemibold
                            color: Theme.textMid
                        }
                        Caption {
                            anchors.left: windowName.right
                            anchors.leftMargin: Theme.scaled(8)
                            anchors.baseline: windowName.baseline
                            width: Math.max(0, Math.min(implicitWidth, windowTiming.x - x - Theme.scaled(10)))
                            font.features: Theme.tabularNumberFeatures
                            color: Theme.textFaint
                            text: windowBlock.entry.rate
                        }
                        Caption {
                            id: windowTiming
                            anchors.right: parent.right
                            anchors.baseline: windowName.baseline
                            font.features: Theme.tabularNumberFeatures
                            color: windowBlock.entry.level === "warn" ? Theme.amber : Theme.textLow
                            text: windowBlock.entry.timing
                        }
                    }
                    Repeater {
                        model: windowBlock.entry.rows.length

                        ShareRow {
                            required property int index
                            readonly property var row: windowBlock.entry.rows[index] || ({})

                            name: row.name || ""
                            points: row.points || 0
                            other: !!row.other
                            level: windowBlock.entry.meterLevel
                        }
                    }
                }
            }
            Caption {
                visible: details.windows.some(w => w.rows.length > 0)
                width: parent.width
                wrapMode: Text.Wrap
                elide: Text.ElideNone
                color: Theme.textFaint
                text: details.windows.some(w => w.byTokens)
                    ? "Shares are Fusebox's estimate from its quota readings, partly by tokens."
                    : "Shares are Fusebox's estimate from its quota readings."
            }

            // The account's own hour, from its activity.
            Column {
                visible: details.series.length > 0
                width: parent.width
                spacing: Theme.scaled(5)

                SectionTitle {
                    inset: 0
                    label: "Load · last 60 min"
                    detail: Helpers.number(details.accountTotal) + (details.accountTotal === 1 ? " request" : " requests")
                }
                LoadBars {
                    width: parent.width
                    height: Theme.scaled(26)
                    bars: details.accountBars
                    peak: Math.max(2, ...details.accountBars.map(b => b.requests))
                    Accessible.role: Accessible.Graphic
                    Accessible.name: "Requests per minute on this account, last 60 minutes"
                    Accessible.description: Helpers.number(details.accountTotal) + " requests"
                }
            }

            Column {
                visible: details.sessions.length > 0
                width: parent.width
                spacing: Theme.scaled(6)

                SectionTitle {
                    inset: 0
                    readonly property int older: details.pinned - Math.min(4, details.sessions.length)
                    label: "Pinned sessions"
                    detail: older > 0 ? "+" + older + " older" : ""
                }
                Repeater {
                    model: details.sessions.slice(0, 4)

                    SessionRow { account: circuit.account }
                }
            }

            ResetPanel {
                account: circuit.account
                visible: Fusebox.resetsEnabled && Helpers.resetsSupported(circuit.account, true)
                    && (circuit.account.banked > 0 || circuit.account.bankedReview
                        || Fusebox.resetState(circuit.account.id) !== null)
            }
            Caption {
                visible: circuit.result !== null && !circuit.result.ok
                width: parent.width
                wrapMode: Text.Wrap
                elide: Text.ElideNone
                color: Theme.redText
                text: circuit.result ? circuit.result.error : ""
            }

            // Which accounts take new sessions first.
            Item {
                width: parent.width
                height: Math.max(priorityText.implicitHeight, prioritySwitch.height)

                Column {
                    id: priorityText
                    anchors.left: parent.left
                    anchors.right: prioritySwitch.left
                    anchors.rightMargin: Theme.scaled(10)
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Theme.scaled(1)

                    Text {
                        width: parent.width
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                        text: "New sessions"
                        font.family: Theme.fontMenu
                        font.pixelSize: Theme.typography.metadata
                        font.weight: Theme.weightSemibold
                        color: Theme.textMid
                    }
                    Caption {
                        width: parent.width
                        wrapMode: Text.Wrap
                        elide: Text.ElideNone
                        color: Theme.textFaint
                        text: circuit.acting && Fusebox.actionName === "priority" ? "Saving…"
                            : Helpers.priorityHelp(circuit.account.priority)
                    }
                }
                Segmented {
                    id: prioritySwitch
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    enabled: !Fusebox.actionBusy
                    accessibleName: "Priority for new sessions on " + Fusebox.accountName(circuit.account)
                    options: Look.priorityOptions
                    current: Helpers.priorityChoice(circuit.account.priority)
                    onPicked: value => Fusebox.runAction(circuit.account.id, "priority", value)
                }
            }

            // The breaker: reversible switches on the left, the dashboard on the right.
            Item {
                width: parent.width
                height: Theme.scaled(26)

                Row {
                    spacing: Theme.scaled(6)

                    PillButton {
                        visible: circuit.account.kind === "oauth"
                        enabled: !Fusebox.actionBusy
                        glyph: "refresh"
                        label: circuit.acting && Fusebox.actionName === "refresh" ? "Refreshing…" : "Refresh"
                        accessibleName: "Refresh the sign-in and quota of " + Fusebox.accountName(circuit.account)
                        onActivated: Fusebox.runAction(circuit.account.id, "refresh")
                    }
                    PillButton {
                        readonly property bool confirming: Look.confirmOff === circuit.account.id
                        enabled: !Fusebox.actionBusy
                        glyph: "power_settings_new"
                        danger: confirming
                        label: circuit.acting && Fusebox.actionName === "toggle" ? "Switching…"
                            : circuit.account.disabled ? "Turn on" : confirming ? "Confirm turn off" : "Turn off"
                        accessibleName: (circuit.account.disabled ? "Turn on " : "Turn off ")
                            + Fusebox.accountName(circuit.account)
                        onActivated: {
                            if (circuit.account.disabled) {
                                Fusebox.runAction(circuit.account.id, "toggle", false);
                            } else if (confirming) {
                                Look.confirmOff = "";
                                Fusebox.runAction(circuit.account.id, "toggle", true);
                            } else {
                                Look.confirmOff = circuit.account.id;
                            }
                        }
                    }
                }
                PillButton {
                    anchors.right: parent.right
                    glyph: "open_in_new"
                    label: "Open"
                    accessibleName: "Open " + Fusebox.accountName(circuit.account) + " in the Fusebox dashboard"
                    onActivated: Fusebox.openDashboard("#/accounts/" + encodeURIComponent(circuit.account.id))
                }
            }
        }
    }
}
