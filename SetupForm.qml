pragma ComponentBehavior: Bound
import QtQuick
import qs.Ui as Ui
import "FuseboxHelpers.js" as Helpers

// The server address and management key, inside the dashboard. The built-in
// widget asked for these in Settings. A plugin's settings dialog can draw the
// address but has no secret field, so the key is entered here. It goes over
// stdin to scripts/fusebox.py, which keeps it in a private file, and the field
// empties as soon as it is sent.
Column {
    id: root

    property bool active: false
    property bool cancellable: false
    property string problem: ""
    signal done()

    spacing: Theme.scaled(8)

    function load() {
        urlField.text = Fusebox.url;
        keyField.text = "";
        problem = "";
        Fusebox.checkKey();
    }
    function submit() {
        const url = urlField.text.trim();
        if (!Helpers.validUrl(url)) {
            problem = "Enter the address of Fusebox's dashboard, such as https://fusebox.example.ts.net.";
            urlField.forceActiveFocus();
            return;
        }
        const key = keyField.text.trim();
        keyField.text = "";
        if (key === "" && !Fusebox.keySaved) {
            problem = "Enter Fusebox's management key.";
            keyField.forceActiveFocus();
            return;
        }
        if (url !== Fusebox.url && !Fusebox.saveOptions({ url: url })) {
            problem = "Could not save. Make sure the widget is enabled, then try again.";
            return;
        }
        problem = "";
        if (key !== "")
            Fusebox.storeKey(key);
        done();
    }

    onActiveChanged: {
        if (active) {
            load();
            Qt.callLater(() => urlField.forceActiveFocus());
        } else {
            keyField.text = "";
        }
    }

    component Label: Text {
        width: parent ? parent.width : 0
        textFormat: Text.PlainText
        font.family: Theme.fontMenu
        font.pixelSize: Theme.typography.metadata
        font.weight: Theme.weightSemibold
        color: Theme.textMid
    }
    component Hint: Text {
        width: parent ? parent.width : 0
        wrapMode: Text.Wrap
        textFormat: Text.PlainText
        font.family: Theme.fontMenu
        font.pixelSize: Theme.typography.metadata
        color: Theme.textDim
    }

    Label { text: "Server URL" }
    Ui.TextField {
        id: urlField
        width: parent.width
        placeholderText: "https://fusebox.example.ts.net"
        inputMethodHints: Qt.ImhUrlCharactersOnly | Qt.ImhNoAutoUppercase | Qt.ImhNoPredictiveText
        maximumLength: 512
        Accessible.name: "Fusebox server URL"
        onAccepted: root.submit()
    }
    Hint { text: "The address of Fusebox's dashboard." }

    Label {
        topPadding: Theme.scaled(4)
        text: "Management key"
    }
    Ui.TextField {
        id: keyField
        width: parent.width
        password: true
        enabled: !Fusebox.keyBusy
        placeholderText: Fusebox.keySaved ? "Saved · paste a new key to replace it" : "Fusebox's management-key"
        inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText | Qt.ImhHiddenText
        maximumLength: 8192
        Accessible.name: "Fusebox management key"
        onAccepted: root.submit()
    }
    Hint {
        text: Fusebox.keyNotice !== "" ? Fusebox.keyNotice
            : "Kept in a private file on this computer and sent only to this server."
        color: Fusebox.keyNotice !== "" && Fusebox.keyNotice !== "Key saved"
            && Fusebox.keyNotice !== "Key removed" ? Theme.redText : Theme.textDim
    }
    Text {
        visible: root.problem !== ""
        width: parent.width
        wrapMode: Text.Wrap
        textFormat: Text.PlainText
        text: root.problem
        font.family: Theme.fontMenu
        font.pixelSize: Theme.typography.metadata
        color: Theme.redText
    }
    Item {
        width: parent.width
        height: buttons.height

        LinkText {
            visible: Fusebox.keySaved
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: "Forget key"
            accessibleName: "Remove the saved management key"
            onClicked: Fusebox.forgetKey()
        }
        Row {
            id: buttons
            anchors.right: parent.right
            spacing: Theme.scaled(8)

            ActionButton {
                visible: root.cancellable
                label: "Cancel"
                onTriggered: root.done()
            }
            ActionButton {
                label: "Connect"
                tint: Theme.accentText
                enabled: !Fusebox.keyBusy
                onTriggered: root.submit()
            }
        }
    }
}
