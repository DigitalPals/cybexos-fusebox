pragma ComponentBehavior: Bound
import QtQuick
import "FuseboxHelpers.js" as Helpers

// A provider's mark in the icon column: its brand, or a generic glyph.
Item {
    id: providerMark

    property string provider: ""
    property bool keys: false
    property int size: Theme.iconMedium

    width: Theme.iconMedium
    height: Theme.iconMedium

    BrandIcon {
        id: providerIcon
        visible: providerIcon.available
        anchors.centerIn: parent
        width: providerMark.size
        height: providerMark.size
        name: Helpers.providerMark(providerMark.provider)
    }
    Sym {
        visible: !providerIcon.available
        anchors.centerIn: parent
        name: providerMark.keys ? "key" : "account_circle"
        size: providerMark.size
        color: Theme.textLow
    }
}
