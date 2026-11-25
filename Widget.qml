pragma ComponentBehavior: Bound
import QtQuick
import qs.Commons as Commons
import qs.Ui as Ui

// The Fusebox mark and one live figure, recent sessions by default. The
// mark carries a badge only when something needs attention: amber for a fault
// that clears by itself, red for one that fails requests, for a lost connection
// or a rejected key. Pace warnings stay in the dashboard. A healthy server is
// just its number. A click opens the dashboard under it.
Ui.Panel {
    id: root

    moduleName: "digitalpals.fusebox"
    ipcTarget: ""
    manageIpc: false

    readonly property string connection: Fusebox.connection
    readonly property bool configured: connection !== "setup"
    readonly property bool troubled: Fusebox.troubled
    readonly property string badge: troubled ? "critical" : Fusebox.faultLevel
    readonly property bool idle: Fusebox.options.metric !== "faults" && Fusebox.barValue === "0"
    readonly property bool compact: bar ? bar.vertical : false
    readonly property color barInk: bar ? bar.barForeground : Commons.Color.foreground
    readonly property color barInkLow: Qt.rgba(barInk.r, barInk.g, barInk.b, 0.74)
    readonly property color barInkFaint: Qt.rgba(barInk.r, barInk.g, barInk.b, 0.55)

    function save(changes) {
        return !!(bar && bar.shell && typeof bar.shell.updateEntryInline === "function"
            && bar.shell.updateEntryInline(moduleName, changes));
    }

    onSettingsChanged: Fusebox.settings = settings || ({})
    Component.onCompleted: Fusebox.register(root, settings, changes => root.save(changes))
    Component.onDestruction: Fusebox.unregister(root)

    Binding {
        target: Theme
        property: "reducedMotion"
        value: root.bar ? !root.bar.foregroundAnimationEnabled : false
    }

    Ui.WidgetButton {
        id: chip
        anchors.fill: parent
        bar: root.bar
        labelVisible: false
        hasVisualContent: true
        tooltipText: {
            if (!root.configured)
                return "Fusebox · Set up";
            const f = Fusebox.figures;
            const lines = ["Fusebox · " + Fusebox.status];
            if (Fusebox.hasData)
                lines.push((f.sessions === 1 ? "1 session" : f.sessions + " sessions") + " · "
                    + f.serving + " in progress · " + f.rpm + " requests/min");
            const shown = Fusebox.badgeFaults;
            if (shown.length)
                lines.push(shown.length === 1 ? "1 fault: " + shown[0].title
                    : shown.length + " faults · " + shown[0].title);
            if (Fusebox.resetReviews > 0)
                lines.push(Fusebox.resetReviews === 1 ? "A banked reset needs review"
                    : Fusebox.resetReviews + " banked resets need review");
            if (Fusebox.error)
                lines.push(Fusebox.error);
            return lines.join("\n");
        }
        onPressed: button => {
            if (button === Qt.RightButton)
                Fusebox.refresh();
            else
                root.toggle();
        }

        Row {
            anchors.centerIn: parent
            spacing: 6

            Item {
                anchors.verticalCenter: parent.verticalCenter
                width: Theme.barIconSize
                height: Theme.barIconSize

                FuseboxMark {
                    anchors.fill: parent
                    color: root.barInk
                }

                // Ringed in the bar surface so it reads as sitting on the mark.
                Rectangle {
                    visible: root.configured && root.badge !== "ok"
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.rightMargin: -3
                    anchors.topMargin: -3
                    width: 8
                    height: 8
                    radius: 4
                    color: Theme.barSurface

                    Rectangle {
                        anchors.centerIn: parent
                        width: 5
                        height: 5
                        radius: 3
                        color: root.badge === "critical" ? Theme.barRedText : Theme.barAmber
                    }
                }
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                visible: !root.compact
                text: !root.configured ? "Set up" : Fusebox.hasData ? Fusebox.barValue : "–"
                font.family: root.bar ? root.bar.fontFamily : Theme.fontNumeric
                font.pixelSize: Theme.typography.bar
                font.weight: Theme.weightSemibold
                font.features: Theme.tabularNumberFeatures
                color: !root.configured ? root.barInkLow
                    : root.troubled || !Fusebox.hasData ? root.barInkFaint
                    : root.idle ? root.barInkLow : root.barInk

                Behavior on color {
                    ColorAnimation { duration: Theme.chipFadeDuration }
                }
            }
        }
    }

    Ui.KeyboardPanel {
        id: panel
        anchorItem: chip
        owner: root
        bar: root.bar
        open: root.opened
        focusTarget: keyCatcher
        contentWidth: panel.fittedContentWidth(dashboard.preferredWidth)
        contentHeight: panel.fittedContentHeight(dashboard.implicitHeight)

        Ui.PanelKeyCatcher {
            id: keyCatcher
            anchors.fill: parent
            onCloseRequested: {
                if (!dashboard.handleEscape())
                    root.close();
            }
            onTabRequested: direction => {
                Theme.keyboardModality = true;
                const next = keyCatcher.nextItemInFocusChain(direction > 0);
                if (next)
                    next.forceActiveFocus(direction > 0 ? Qt.TabFocusReason : Qt.BacktabFocusReason);
            }
            onTextKey: text => {
                if (text === "r" || text === "R")
                    Fusebox.refresh();
            }

            Dashboard {
                id: dashboard
                anchors.fill: parent
                availableWidth: panel.availableCardWidth
                availableHeight: panel.availableCardHeight
                active: root.opened
            }
        }
    }

    onOpenedChanged: if (opened) Theme.keyboardModality = false

    Connections {
        target: Fusebox
        function onSetupRequested() {
            dashboard.setupOpen = true;
            root.open();
        }
    }
}
