pragma ComponentBehavior: Bound
import QtQuick

Text {
    textFormat: Text.PlainText
    font.family: Theme.fontNumeric
    font.pixelSize: Theme.typography.secondary
    font.weight: Theme.weightSemibold
    font.features: Theme.tabularNumberFeatures
    color: Theme.textHi
}
