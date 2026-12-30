import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "SecurityCases.js" as Cases

Item {
    id: panel
    property var processes: []
    property var selection: null
    property int newlyObserved: 0
    property string sampledAt: ""
    property int revealed: 0
    property int evidenceIndex: -1
    property var finding: null
    property var prediction: null
    property bool waiting: false
    property string modelStatus: ""
    readonly property var incident: Cases.cases[casePicker.currentIndex]
    readonly property var filtered: {
        let term = processFilter.text.trim().toLowerCase()
        return processes.filter(p => !term || String(p.pid) === term || p.name.toLowerCase().includes(term))
    }

    function refresh() {
        const previous = new Set(processes.map(p => p.pid + "/" + p.started))
        const fresh = securityLab.processSnapshot()
        newlyObserved = sampledAt ? fresh.filter(p => !previous.has(p.pid + "/" + p.started)).length : 0
        sampledAt = Qt.formatTime(new Date(), "HH:mm:ss")
        processes = fresh
        selection = null
    }

    function resetCase() {
        revealed = 0
        evidenceIndex = -1
        finding = null
        prediction = null
        modelStatus = ""
    }

    function showAnswer(topic) {
        finding = Cases.answer(casePicker.currentIndex, topic)
    }

    function selfTest() {
        refresh()
        showAnswer("link")
        const citesProcess = finding.refs.includes(3)
        finding = null
        return citesProcess && processes.some(p => p.pid > 0 && p.name.length > 0 && p.started.length > 0)
            && Cases.answer(0, "link").text.includes("unconfirmed")
            && Cases.answer(1, "link").text.includes("S31")
            && Cases.answer(0, "unknown").refs.length === 0
    }

    Component.onCompleted: refresh()

    Connections {
        target: securityLab
        function onModelResult(route, error) {
            if (!panel.waiting)
                return
            panel.waiting = false
            panel.modelStatus = error || "Ollama selected a case topic."
            if (!error)
                panel.showAnswer(route)
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 8

        TabBar {
            id: tabs
            Layout.fillWidth: true
            TabButton { text: "Process Detective" }
            TabButton { text: "Incident Replay" }
            TabButton { text: "AI Evidence Tutor" }
        }

        StackLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            currentIndex: tabs.currentIndex

            ColumnLayout {
                spacing: 7
                Label {
                    text: "Linux process snapshot at " + panel.sampledAt
                          + " · " + panel.newlyObserved + " first seen since the previous sample"
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                }
                RowLayout {
                    Layout.fillWidth: true
                    TextField {
                        id: processFilter
                        Layout.fillWidth: true
                        placeholderText: "Filter by PID or process name"
                    }
                    Label { text: panel.filtered.length + " visible" }
                    Button { text: "Refresh"; onClicked: panel.refresh() }
                }
                ListView {
                    id: processList
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    model: panel.filtered
                    ScrollBar.vertical: ScrollBar {}
                    delegate: ItemDelegate {
                        required property var modelData
                        width: processList.width - 12
                        highlighted: panel.selection && panel.selection.pid === modelData.pid
                        text: modelData.pid + "    " + modelData.name + "    PPID " + modelData.parent
                        contentItem: Label {
                            text: parent ? parent.text : ""
                            textFormat: Text.PlainText
                            elide: Text.ElideRight
                            verticalAlignment: Text.AlignVCenter
                        }
                        onClicked: panel.selection = modelData
                    }
                }
                Frame {
                    Layout.fillWidth: true
                    Label {
                        width: parent.width
                        wrapMode: Text.Wrap
                        textFormat: Text.PlainText
                        text: {
                            const p = panel.selection
                            if (!p) return panel.processes.length ? "Select a process to inspect its parent and record." : "No readable process records in this environment."
                            const parentProcess = panel.processes.find(row => row.pid === p.parent)
                            return p.name + " (PID " + p.pid + ")    State " + p.state
                                + "\nParent: " + (parentProcess ? parentProcess.name + " (PID " + p.parent + ")" : p.parent + " (not present in snapshot)")
                                + "\n/proc/" + p.pid + "/stat    Start time: " + p.started + " clock ticks since boot"
                        }
                    }
                }
            }

            ColumnLayout {
                spacing: 7
                RowLayout {
                    Label { text: "Synthetic training case"; font.bold: true }
                    ComboBox {
                        id: casePicker
                        Layout.fillWidth: true
                        model: Cases.cases.map(item => item.name)
                        enabled: !panel.waiting
                        onActivated: panel.resetCase()
                    }
                    Button { text: "Reset"; enabled: !panel.waiting; onClicked: panel.resetCase() }
                }
                Label {
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    text: "Do the records tie the process to the successful login session?"
                }
                RowLayout {
                    Button {
                        text: "Linked"; checkable: true; checked: panel.prediction === true
                        enabled: !panel.revealed
                        onClicked: panel.prediction = true
                    }
                    Button {
                        text: "Unconfirmed"; checkable: true; checked: panel.prediction === false
                        enabled: !panel.revealed
                        onClicked: panel.prediction = false
                    }
                    Item { Layout.fillWidth: true }
                    Button {
                        text: "Reveal next record"
                        enabled: panel.prediction !== null && panel.revealed < panel.incident.events.length
                        onClicked: panel.revealed++
                    }
                }
                ListView {
                    id: eventList
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    model: panel.incident.events.slice(0, panel.revealed)
                    onCountChanged: if (count) positionViewAtEnd()
                    ScrollBar.vertical: ScrollBar {}
                    delegate: ItemDelegate {
                        required property var modelData
                        required property int index
                        width: eventList.width - 10
                        highlighted: index === panel.evidenceIndex
                        text: modelData.id + "   " + modelData.time + "   " + modelData.source + "\n" + modelData.detail
                        contentItem: Label {
                            text: parent ? parent.text : ""
                            wrapMode: Text.WordWrap
                            textFormat: Text.PlainText
                        }
                    }
                }
                Label {
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    text: panel.revealed < panel.incident.events.length
                        ? panel.revealed + " of " + panel.incident.events.length + " records revealed"
                        : (panel.prediction === panel.incident.linked ? "Prediction matched. " : "Review your prediction. ")
                          + Cases.answer(casePicker.currentIndex, "link").text
                }
            }

            ScrollView {
                id: tutor
                contentWidth: availableWidth
                clip: true
                ColumnLayout {
                    width: tutor.availableWidth
                    spacing: 8

                    Label {
                        Layout.fillWidth: true
                        text: panel.revealed < panel.incident.events.length
                              ? "Finish Incident Replay to unlock evidence questions."
                              : "Case: " + panel.incident.name + ". Select a question or use your local model."
                        wrapMode: Text.WordWrap
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        enabled: panel.revealed === panel.incident.events.length && !panel.waiting
                        Flow {
                            Layout.fillWidth: true
                            spacing: 6
                            Button { text: "What happened at login?"; onClicked: panel.showAnswer("logins") }
                            Button { text: "Is the process linked?"; onClicked: panel.showAnswer("link") }
                            Button { text: "What can’t we tell?"; onClicked: panel.showAnswer("limits") }
                        }
                        Label {
                            Layout.fillWidth: true
                            wrapMode: Text.WordWrap
                            text: "Optional Ollama model. Your typed question goes to the local server. Case records and live process data stay in Aurora."
                        }
                        TextField {
                            id: modelName
                            Layout.fillWidth: true
                            maximumLength: 128
                            placeholderText: "Installed Ollama model name"
                        }
                        RowLayout {
                            Layout.fillWidth: true
                            TextField {
                                id: question
                                Layout.fillWidth: true
                                maximumLength: 300
                                placeholderText: "Ask about the selected case"
                            }
                            Button {
                                text: "Ask local AI"
                                enabled: modelName.text.trim() !== "" && question.text.trim() !== ""
                                onClicked: {
                                    panel.finding = null
                                    panel.waiting = securityLab.askModel(modelName.text.trim(), question.text)
                                    panel.modelStatus = panel.waiting ? "Waiting for Ollama…" : "Enter a valid local model name."
                                }
                            }
                        }
                    }
                    Label {
                        visible: text !== ""
                        Layout.fillWidth: true
                        wrapMode: Text.WordWrap
                        text: panel.modelStatus
                    }
                    Label {
                        visible: panel.finding !== null
                        Layout.fillWidth: true
                        wrapMode: Text.WordWrap
                        text: panel.finding ? panel.finding.text : ""
                    }
                    Flow {
                        Layout.fillWidth: true
                        spacing: 6
                        Repeater {
                            model: panel.finding ? panel.finding.refs : []
                            Button {
                                required property int modelData
                                text: "View " + panel.incident.events[modelData].id
                                onClicked: {
                                    panel.evidenceIndex = modelData
                                    tabs.currentIndex = 1
                                    eventList.positionViewAtIndex(modelData, ListView.Contain)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
