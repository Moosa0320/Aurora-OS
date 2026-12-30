import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
ColumnLayout {
    id: chat
    property bool busy: false
    spacing: 12
    Connections {
        target: backend
        function onAiText(text, done) {
            response.text = text
            chat.busy = !done
        }
    }
    Label { text: "Aurora AI"; font.pixelSize: 26; font.bold: true; color: shell.accent }
    Label { text: backend.hasAI() ? "Qwen 2.5   /   0.5B   /   Offline     ·     Ask one question at a time" : "Install the local Aurora model to start." }
    Flow {
        Layout.fillWidth: true
        spacing: 8
        Repeater {
            model: ["Explain a Linux process", "What is a deadlock?", "How does RAM work?"]
            Button { text: modelData; onClicked: prompt.text = modelData }
        }
    }
    ScrollView {
        Layout.fillWidth: true
        Layout.fillHeight: true
        TextArea {
            id: response
            textFormat: Text.PlainText
            readOnly: true
            selectByMouse: true
            wrapMode: Text.Wrap
            font.pixelSize: 16
            padding: 16
            placeholderText: "Your answer will appear here."
            background: Rectangle { radius: 14; color: shell.tile }
        }
    }
    RowLayout {
        TextField {
            id: prompt
            Layout.fillWidth: true
            maximumLength: 1200
            placeholderText: "Ask Aurora…"
            onAccepted: if (send.enabled && !chat.busy) send.clicked()
        }
        Button {
            id: send
            highlighted: true
            enabled: chat.busy || (backend.hasAI() && prompt.text.trim().length > 0)
            text: chat.busy ? "Stop" : "Ask"
            onClicked: {
                if (chat.busy) { backend.cancelAI(); return }
                response.text = "Thinking…"
                chat.busy = true
                backend.askAI(prompt.text)
            }
        }
    }
}
