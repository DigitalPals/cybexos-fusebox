pragma Singleton
import QtQuick
import "FuseboxHelpers.js" as Helpers

// The dashboard's shared grid, tones and view state. These were properties of
// the built-in popover's root; with the dashboard split over several files
// they live here so every part reads the same values.
QtObject {
    id: root

    // One grid for every row: content starts at `pad`, names and text at
    // `textX` after the icon column, and right-hand values end at `pad` from
    // the right edge. Meters split the text column in two.
    readonly property int pad: Theme.scaled(10)
    readonly property int textX: pad + Theme.iconMedium + Theme.scaled(8)
    readonly property int meterGap: Theme.scaled(16)
    readonly property int lineHeight: Theme.scaled(30)

    readonly property var pools: Helpers.weeklyPools(Fusebox.accounts, Fusebox.now)
    readonly property var priorityOptions: [
        { value: 10, label: "First", description: "Take new sessions first" },
        { value: 0, label: "Normal", description: "Take new sessions by the routing strategy" },
        { value: -10, label: "Last", description: "Take new sessions only when no other account can" }
    ]

    // The account whose details are open, and one awaiting a second click to
    // switch off: turning a circuit off moves its traffic elsewhere.
    property string expanded: ""
    property string confirmOff: ""

    function tone(level) {
        return level === "critical" ? Theme.redText : level === "warn" ? Theme.amber
            : level === "idle" ? Theme.textDim : Theme.textHi;
    }
    function meterTone(level) {
        return level === "critical" ? Theme.red : level === "warn" ? Theme.amber : Theme.accent;
    }
    function statusTone(state) {
        return state.cls === "serving" || state.cls === "ready" ? Theme.ok : root.tone(state.level);
    }
    function toggle(id) {
        root.confirmOff = "";
        root.expanded = root.expanded === id ? "" : id;
        if (root.expanded !== "")
            Fusebox.loadActivity(id);
    }
    // A closed dashboard opens fresh, as the built-in popout did.
    function reset() {
        expanded = "";
        confirmOff = "";
    }

    // A turn-off confirmation lapses rather than lingering armed.
    readonly property Timer confirmTimer: Timer {
        interval: 4000
        running: root.confirmOff !== ""
        onTriggered: root.confirmOff = ""
    }
}
