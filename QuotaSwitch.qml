pragma ComponentBehavior: Bound
import QtQuick

// Fusebox's Used / Left switch for every meter.
Segmented {
    accessibleName: "Quota meters"
    options: [
        { value: "used", label: "Used", description: "Show quota used" },
        { value: "remaining", label: "Left", description: "Show quota remaining" }
    ]
    current: Fusebox.quotaDisplay
    onPicked: value => Fusebox.setQuotaDisplay(value)
}
