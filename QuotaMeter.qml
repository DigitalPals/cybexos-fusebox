pragma ComponentBehavior: Bound
import QtQuick
import "FuseboxHelpers.js" as Helpers

// An account's 5-hour or weekly meter.
MeterBar {
    id: meter

    required property var account
    property bool short: true
    readonly property var window: Helpers.windowOf(meter.account, meter.short, Fusebox.now)
    readonly property var mark: Helpers.paceMark(meter.window, Fusebox.now, Fusebox.quotaDisplay)
    readonly property var runsOut: Helpers.runsOutAt(meter.window, Fusebox.now)

    label: Helpers.windowLabel(meter.window, meter.short)
    reading: Helpers.quota(meter.window, Fusebox.now)
    pace: meter.mark === null ? -1 : meter.mark
    early: meter.runsOut !== null
    Accessible.role: Accessible.StaticText
    Accessible.name: Helpers.windowTitle(meter.window || { name: meter.short ? "5h" : "week" }) + " quota"
    Accessible.description: !meter.reading ? "not reported"
        : [Helpers.percent(meter.share) + " " + Helpers.quotaWord(Fusebox.quotaDisplay),
            meter.runsOut !== null ? "runs out in " + Helpers.span(meter.runsOut - Fusebox.now) + " at this pace"
                : meter.window.resetsAt ? "resets in " + Helpers.span(meter.window.resetsAt - Fusebox.now) : "",
            Helpers.rateText(Helpers.burnRate(meter.window, Fusebox.now))].filter(part => part).join(", ")
}
