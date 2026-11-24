pragma ComponentBehavior: Bound
import QtQuick
import "FuseboxHelpers.js" as Helpers

// The Fusebox dashboard, read like the fusebox it is named after. The header
// says whether the main line is live. Anything that has tripped comes first,
// with when it comes back; then the hour of load, every account as a circuit
// with its quota meters and breaker, and the latest requests. Removing
// accounts, signing in and spending banked resets stay in Fusebox's own
// dashboard, one click away.
//
// Ported from Cybex OS's Popovers/FuseboxPopover.qml, split into one file per
// part; Look holds the grid and view state they share. The plugin card
// (Ui.KeyboardPanel) draws the surface and padding, so this view draws no
// background or gutter of its own, and adds the server and key setup form.
FocusScope {
    id: root

    // What the hosting card can offer, and whether it is open.
    property real availableWidth: 0
    property real availableHeight: 0
    property bool active: false
    readonly property color surfaceColor: Theme.panelSurface
    // The URL and key form, over the dashboard.
    property bool setupOpen: false
    readonly property bool showSetup: setupOpen || !configured

    // Escape closes the form first, then the panel.
    function handleEscape() {
        if (setupOpen && configured) {
            setupOpen = false;
            return true;
        }
        return false;
    }
    onActiveChanged: {
        if (!active) {
            setupOpen = false;
            Look.reset();
        }
    }

    readonly property bool configured: Fusebox.connection !== "setup"
    readonly property bool dimmed: Fusebox.stale && Fusebox.longDown
    readonly property double now: Fusebox.now
    // Accounts by provider; recomputed when the accounts change, not by the clock.
    readonly property var groups: Helpers.accountGroups(Fusebox.accounts)
    readonly property var latest: Fusebox.requests.slice(0, 5)
    readonly property var loadBars: Helpers.bars(Fusebox.series, now)
    readonly property int loadPeak: Math.max(4, ...loadBars.map(b => b.requests))
    readonly property int loadTotal: loadBars.reduce((sum, b) => sum + b.requests, 0)
    readonly property var connected: Helpers.connectedRows(Fusebox.clients, Fusebox.hideEmails)
    readonly property var budgets: Helpers.budgets(Fusebox.clients, Fusebox.hideEmails)
    readonly property var loadFigures: [
        { value: String(Fusebox.figures.serving), label: "in progress" },
        { value: String(Fusebox.figures.rpm), label: "req/min" },
        { value: String(Fusebox.figures.failed), label: "failed", level: Fusebox.figures.failed > 0 ? "critical" : "ok" },
        { value: Helpers.seconds(Fusebox.figures.ttft), label: "first token" }
    ]
    readonly property int gutter: 0
    readonly property int gap: Theme.scaled(12)
    readonly property int preferredWidth: Theme.scaled(444)
    implicitWidth: Math.min(preferredWidth, availableWidth > 0 ? availableWidth : preferredWidth)
    implicitHeight: Math.min(gutter * 2 + header.height + gap + body.implicitHeight + gap + footer.height,
        availableHeight > 0 ? availableHeight : 860)

    Claim {
        active: root.active
        onClaimed: Fusebox.acquire()
        onReleased: Fusebox.release()
    }

    // ---- header ----------------------------------------------------------
    Item {
        id: header

        x: root.gutter
        y: root.gutter
        width: root.width - root.gutter * 2
        height: Theme.scaled(42)

        Rectangle {
            id: mark
            anchors.verticalCenter: parent.verticalCenter
            width: Theme.scaled(38)
            height: width
            radius: Theme.chipRadius
            color: Theme.chip

            BrandIcon {
                anchors.centerIn: parent
                width: Theme.iconLarge
                height: Theme.iconLarge
                name: "fusebox"
                colorized: !root.configured
                tint: Theme.textDim
            }
        }
        Column {
            anchors.left: mark.right
            anchors.leftMargin: Theme.scaled(12)
            anchors.right: pill.left
            anchors.rightMargin: Theme.scaled(10)
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.scaled(2)

            Text {
                width: parent.width
                elide: Text.ElideRight
                textFormat: Text.PlainText
                text: "Fusebox"
                font.family: Theme.fontMenu
                font.pixelSize: Theme.typography.title
                font.weight: Theme.weightSemibold
                color: Theme.textHi
            }
            Text {
                width: parent.width
                elide: Text.ElideRight
                textFormat: Text.PlainText
                text: {
                    if (!Fusebox.url)
                        return "All your AI subscriptions, one API";
                    const o = Fusebox.overview;
                    return [Fusebox.host, o && o.version ? o.version.replace(/\+.*/, "") : "",
                        o && o.startedAt ? "up " + Helpers.span(Fusebox.now - o.startedAt) : ""]
                        .filter(part => part !== "").join(" · ");
                }
                font.family: Theme.fontMenu
                font.pixelSize: Theme.typography.secondary
                color: Theme.textLow
            }
        }
        Rectangle {
            id: pill

            readonly property string connection: Fusebox.connection
            readonly property color tint: connection === "live" ? Theme.ok
                : Fusebox.troubled ? Theme.redText : connection === "restarting" ? Theme.amber : Theme.textDim

            visible: root.configured
            anchors.right: privacy.left
            anchors.rightMargin: Theme.scaled(6)
            anchors.verticalCenter: parent.verticalCenter
            width: pillRow.implicitWidth + Theme.scaled(18)
            height: Theme.scaled(24)
            radius: height / 2
            color: connection === "live" ? Theme.okBgSoft
                : Fusebox.troubled ? Theme.redBgSoft : connection === "restarting" ? Theme.amberBgSoft : Theme.chip
            Accessible.role: Accessible.StaticText
            Accessible.name: "Connection"
            Accessible.description: Fusebox.status

            Row {
                id: pillRow
                anchors.centerIn: parent
                spacing: Theme.scaled(6)

                Rectangle {
                    id: pillDot
                    anchors.verticalCenter: parent.verticalCenter
                    width: 6
                    height: 6
                    radius: 3
                    color: pill.tint

                    SequentialAnimation on opacity {
                        running: (pill.connection === "connecting" || pill.connection === "restarting"
                            || (pill.connection === "offline" && !Fusebox.troubled)) && !Theme.reducedMotion
                        loops: Animation.Infinite
                        onRunningChanged: if (!running) pillDot.opacity = 1
                        NumberAnimation { from: 1; to: 0.3; duration: 700; easing.type: Easing.InOutSine }
                        NumberAnimation { from: 0.3; to: 1; duration: 700; easing.type: Easing.InOutSine }
                    }
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: ({ live: "Live", offline: Fusebox.hasData ? "Reconnecting" : "Offline",
                        auth: "Key rejected", locked: "Locked out", restarting: "Restarting",
                        connecting: "Connecting" })[pill.connection] || ""
                    font.family: Theme.fontMenu
                    font.pixelSize: Theme.typography.metadata
                    font.weight: Theme.weightSemibold
                    color: pill.tint
                }
            }
        }
        // Account labels are usually emails: hide them before sharing a screen.
        Rectangle {
            id: privacy
            visible: root.configured
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: visible ? Theme.scaled(28) : 0
            height: Theme.scaled(28)
            radius: Theme.chipRadius
            color: privacyMouse.containsMouse || privacy.activeFocus ? Theme.hoverFill : "transparent"
            border.width: Theme.focusWidth(privacy.activeFocus)
            border.color: Theme.focusRing
            activeFocusOnTab: visible
            Accessible.role: Accessible.CheckBox
            Accessible.name: "Hide account emails"
            Accessible.checkable: true
            Accessible.checked: Fusebox.hideEmails
            Accessible.onPressAction: Fusebox.setOption("hideEmails", !Fusebox.hideEmails)
            Keys.onPressed: event => {
                if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
                    Fusebox.setOption("hideEmails", !Fusebox.hideEmails);
                    event.accepted = true;
                }
            }

            Sym {
                anchors.centerIn: parent
                name: Fusebox.hideEmails ? "visibility_off" : "visibility"
                size: Theme.iconMedium
                color: Theme.textLow
            }
            MouseArea {
                id: privacyMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Fusebox.setOption("hideEmails", !Fusebox.hideEmails)
            }
        }
    }

    // ---- body ------------------------------------------------------------
    Flickable {
        id: scroll

        x: root.gutter
        y: header.y + header.height + root.gap
        width: header.width
        height: footer.y - root.gap - y
        contentWidth: width
        contentHeight: body.implicitHeight
        boundsBehavior: Flickable.StopAtBounds
        clip: true

        Column {
            id: body

            width: scroll.width
            spacing: Theme.panelSectionSpacing

            // Nothing to connect to yet, or a new server or key.
            Column {
                visible: root.showSetup
                width: parent.width
                topPadding: Theme.scaled(10)
                bottomPadding: Theme.scaled(6)
                spacing: Theme.scaled(10)

                Text {
                    width: parent.width
                    wrapMode: Text.Wrap
                    horizontalAlignment: Text.AlignHCenter
                    textFormat: Text.PlainText
                    text: Fusebox.url && Fusebox.error ? Fusebox.error
                        : "Enter your Fusebox server's address and management key. The key is kept in a private file on this computer and only ever sent to that server."
                    lineHeight: Theme.proseLineHeight
                    font.family: Theme.fontMenu
                    font.pixelSize: Theme.typography.secondary
                    color: Theme.textLow
                }
                SetupForm {
                    width: parent.width
                    active: root.showSetup && root.active
                    cancellable: root.configured
                    onDone: root.setupOpen = false
                }
            }

            // Why the readings are missing or old. A rejected key, a lockout or a
            // lost connection is red wherever it shows: here, the pill and the
            // badge. A restart is amber: Fusebox said it is coming back.
            Rectangle {
                id: problemBox

                readonly property bool restart: Fusebox.connection === "restarting"
                readonly property bool lockedOut: Fusebox.connection === "locked"
                readonly property bool needsKey: Fusebox.connection === "auth" || Fusebox.connection === "locked"

                visible: root.configured && Fusebox.problemShown
                width: parent.width
                height: problem.implicitHeight + Theme.scaled(22)
                radius: Theme.chipRadius
                color: problemBox.restart ? Theme.amberBgSoft : Theme.redBgSoft
                border.width: 1
                border.color: problemBox.restart ? Theme.amberBorder : Theme.redBorder

                Sym {
                    x: Look.pad
                    y: Theme.scaled(11) + (problemTitle.implicitHeight - height) / 2
                    name: problemBox.restart ? "restart_alt" : problemBox.lockedOut ? "lock" : "error"
                    size: Theme.iconMedium
                    color: problemBox.restart ? Theme.amber : Theme.redText
                }
                Column {
                    id: problem
                    x: Look.textX
                    y: Theme.scaled(11)
                    width: parent.width - x - (problemAction.visible ? problemAction.width : 0) - Theme.scaled(22)
                    spacing: Theme.scaled(3)

                    Text {
                        id: problemTitle
                        width: parent.width
                        wrapMode: Text.Wrap
                        textFormat: Text.PlainText
                        text: {
                            switch (Fusebox.connection) {
                            case "auth": return "Fusebox didn't accept the key";
                            case "locked": return "Locked out after wrong keys";
                            case "restarting": return "Fusebox is restarting";
                            default: return Fusebox.hasData ? "Connection lost · showing the last update"
                                : "Can't reach " + Fusebox.host;
                            }
                        }
                        font.family: Theme.fontMenu
                        font.pixelSize: Theme.typography.secondary
                        font.weight: Theme.weightSemibold
                        color: problemBox.restart ? Theme.amber : Theme.redText
                    }
                    Text {
                        width: parent.width
                        wrapMode: Text.Wrap
                        textFormat: Text.PlainText
                        text: {
                            switch (Fusebox.connection) {
                            case "auth":
                                return Fusebox.error + " The widget won't try this key again, so Fusebox doesn't lock this computer out. Enter the right key with Change key.";
                            case "locked":
                                return "Fusebox turns this computer away for "
                                    + (Fusebox.lockedUntil > Fusebox.now ? Helpers.span(Fusebox.lockedUntil - Fusebox.now) : "a moment")
                                    + " more, then the widget tries once. Each wrong key locks it out for longer.";
                            case "restarting":
                                return Fusebox.hasData ? "Showing the last update until it's back." : "Reconnecting as soon as it's back.";
                            default:
                                return Fusebox.error;
                            }
                        }
                        font.family: Theme.fontMenu
                        font.pixelSize: Theme.typography.metadata
                        color: Theme.textMid
                    }
                }
                ActionButton {
                    id: problemAction
                    visible: !problemBox.restart
                    anchors.right: parent.right
                    anchors.rightMargin: Look.pad
                    anchors.verticalCenter: parent.verticalCenter
                    label: problemBox.needsKey ? "Change key" : "Retry"
                    tint: Theme.redText
                    onTriggered: {
                        if (problemBox.needsKey)
                            root.setupOpen = true;
                        else
                            Fusebox.refresh();
                    }
                }
            }

            Rectangle {
                visible: root.configured && Fusebox.connection === "connecting" && !Fusebox.hasData
                width: parent.width
                height: Theme.scaled(64)
                radius: Theme.chipRadius
                color: Theme.chip

                Caption {
                    anchors.centerIn: parent
                    width: Math.min(implicitWidth, parent.width - Theme.scaled(24))
                    text: "Connecting to " + Fusebox.host + "…"
                    color: Theme.textLow
                }
            }

            Column {
                visible: root.configured && Fusebox.hasData
                width: parent.width
                spacing: Theme.panelSectionSpacing
                opacity: root.dimmed ? 0.6 : 1

                Behavior on opacity {
                    NumberAnimation { duration: Theme.chipFadeDuration }
                }

                // ---- what has tripped ----
                Column {
                    visible: Fusebox.faults.length > 0
                    width: parent.width
                    spacing: Theme.scaled(6)

                    // Dismissed faults are one click from coming back.
                    SectionTitle {
                        label: "Faults"
                        detail: Fusebox.dismissedCount > 0 ? Fusebox.dismissedCount + " dismissed" : ""
                        action: Fusebox.dismissedCount > 0 ? "Show" : ""
                        actionName: "Show dismissed faults again"
                        onActed: Fusebox.restoreFaults()
                    }
                    Repeater {
                        model: Fusebox.shownFaults
                        FaultRow {}
                    }
                    Caption {
                        visible: Fusebox.faultSource === "accounts" && Fusebox.shownFaults.length > 0
                        x: Look.pad
                        width: parent.width - Look.pad * 2
                        wrapMode: Text.Wrap
                        elide: Text.ElideNone
                        color: Theme.textFaint
                        text: "From account state. Update Fusebox to also see failed-request and provider faults."
                    }
                }

                // ---- load: the figures over the hour's chart, on one card ----
                Rectangle {
                    width: parent.width
                    height: loadCard.implicitHeight + Look.pad * 2
                    radius: Theme.chipRadius
                    color: Theme.chip

                    Column {
                        id: loadCard
                        x: Look.pad
                        y: Look.pad
                        width: parent.width - Look.pad * 2
                        spacing: Theme.scaled(8)

                        // Keyed by count: the values move with every request.
                        Flow {
                            width: parent.width
                            spacing: Theme.scaled(14)

                            Repeater {
                                model: root.loadFigures.length

                                Item {
                                    id: loadFigure

                                    required property int index
                                    readonly property var fact: root.loadFigures[index] || ({ value: "", label: "" })

                                    width: figureValue.implicitWidth + Theme.scaled(4) + figureLabel.implicitWidth
                                    height: figureValue.implicitHeight
                                    Accessible.role: Accessible.StaticText
                                    Accessible.name: loadFigure.fact.value + " " + loadFigure.fact.label

                                    Figure {
                                        id: figureValue
                                        text: loadFigure.fact.value
                                        color: Look.tone(loadFigure.fact.level || "ok")
                                    }
                                    Caption {
                                        id: figureLabel
                                        anchors.left: figureValue.right
                                        anchors.leftMargin: Theme.scaled(4)
                                        anchors.baseline: figureValue.baseline
                                        color: Theme.textLow
                                        text: loadFigure.fact.label
                                    }
                                }
                            }
                        }
                        LoadBars {
                            width: parent.width
                            height: Theme.scaled(40)
                            bars: root.loadBars
                            peak: root.loadPeak
                            Accessible.role: Accessible.Graphic
                            Accessible.name: "Requests per minute, last 60 minutes"
                            Accessible.description: Helpers.number(root.loadTotal) + " requests, at most "
                                + root.loadPeak + " in a minute"
                        }
                        Item {
                            width: parent.width
                            height: axisStart.implicitHeight

                            Caption {
                                id: axisStart
                                font.features: Theme.tabularNumberFeatures
                                color: Theme.textFaint
                                text: "Last 60 min · " + Helpers.number(root.loadTotal)
                                    + (root.loadTotal === 1 ? " request" : " requests")
                            }
                            Caption {
                                anchors.right: parent.right
                                text: "now"
                                color: Theme.textFaint
                            }
                        }
                    }
                }

                // ---- accounts, by provider ----
                Column {
                    width: parent.width
                    spacing: Theme.scaled(2)

                    Item {
                        width: parent.width
                        height: Math.max(accountsTitle.height, quotaSwitch.visible ? quotaSwitch.height : 0)

                        SectionTitle {
                            id: accountsTitle
                            anchors.verticalCenter: parent.verticalCenter
                            label: "Accounts"
                        }
                        QuotaSwitch {
                            id: quotaSwitch
                            visible: Fusebox.accounts.some(a => a.windows.length > 0)
                            anchors.right: parent.right
                            anchors.rightMargin: Look.pad
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                    Caption {
                        visible: Fusebox.accounts.length === 0
                        x: Look.pad
                        width: parent.width - Look.pad * 2
                        color: Theme.textLow
                        text: "No accounts yet. Connect one in the Fusebox dashboard."
                    }
                    Repeater {
                        model: root.groups

                        Column {
                            id: groupBlock

                            required property var modelData

                            width: parent ? parent.width : 0

                            GroupHead { group: groupBlock.modelData }
                            Repeater {
                                model: groupBlock.modelData.accounts
                                AccountRow { showPlan: !groupBlock.modelData.uniformPlan }
                            }
                        }
                    }
                }

                // ---- activity: who is connected, budgets and the latest requests ----
                Column {
                    width: parent.width
                    spacing: Theme.scaled(6)

                    SectionTitle {
                        label: "Activity"
                        detail: [Fusebox.clients !== null
                            ? root.connected.length + (root.connected.length === 1 ? " client" : " clients") : "",
                            Fusebox.totals ? Helpers.number(Fusebox.totals.requests) + " requests since start" : ""]
                            .filter(part => part).join(" · ")
                    }
                    Caption {
                        visible: !activityCard.visible
                        x: Look.pad
                        width: parent.width - Look.pad * 2
                        color: Theme.textLow
                        text: "Requests appear here as they finish."
                    }
                    Rectangle {
                        id: activityCard
                        visible: root.latest.length > 0 || root.connected.length > 0 || root.budgets.length > 0
                        width: parent.width
                        height: activityRows.implicitHeight + Theme.scaled(8)
                        radius: Theme.chipRadius
                        color: Theme.chip

                        Column {
                            id: activityRows
                            y: Theme.scaled(4)
                            width: parent.width

                            Repeater {
                                model: root.connected
                                ClientLine {}
                            }
                            Divider { visible: root.connected.length > 0 && (root.budgets.length > 0 || root.latest.length > 0) }
                            Repeater {
                                model: root.budgets
                                BudgetLine {}
                            }
                            Divider { visible: root.budgets.length > 0 && root.latest.length > 0 }
                            Repeater {
                                model: root.latest
                                RequestLine {}
                            }
                        }
                    }
                }
            }
        }
    }
    ScrollChrome {
        x: scroll.x
        y: scroll.y
        width: scroll.width
        height: scroll.height
        target: scroll
        edgeColor: root.surfaceColor
    }

    // ---- footer ----------------------------------------------------------
    Item {
        id: footer

        x: root.gutter
        y: root.height - root.gutter - height
        width: header.width
        height: Theme.panelFooterHeight

        Rectangle {
            width: parent.width
            height: 1
            color: Theme.hairlineSoft
        }
        Caption {
            anchors.left: parent.left
            anchors.leftMargin: Look.pad
            anchors.right: actions.left
            anchors.rightMargin: Theme.scaled(10)
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 1
            text: {
                switch (Fusebox.connection) {
                case "setup": return "Not connected yet";
                case "connecting": return "Connecting…";
                case "live": return "Live · updated " + Helpers.ago(Fusebox.now - Fusebox.updatedAt);
                case "auth": return "Waiting for a new key";
                case "locked": return Fusebox.lockedUntil > 0 ? "Trying again at " + Helpers.when(Fusebox.lockedUntil, Fusebox.now)
                    : "Locked out";
                default: return Fusebox.hasData ? "Last update " + Helpers.ago(Fusebox.now - Fusebox.updatedAt)
                    : "Retrying automatically";
                }
            }
            color: Theme.textFaint
        }
        Row {
            id: actions
            anchors.right: parent.right
            anchors.rightMargin: Look.pad
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 1
            spacing: Theme.scaled(16)

            LinkText {
                visible: Fusebox.url !== ""
                text: "Dashboard ↗"
                accessibleName: "Open the Fusebox dashboard"
                onClicked: Fusebox.openDashboard("")
            }
            LinkText {
                visible: root.configured && !root.setupOpen
                text: "Server"
                accessibleName: "Change the Fusebox server or key"
                onClicked: root.setupOpen = true
            }
            LinkText {
                text: "Settings"
                accessibleName: "Fusebox settings in Cybex OS Settings"
                onClicked: Fusebox.openSettings()
            }
        }
    }
}
