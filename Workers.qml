import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
ColumnLayout {
    property var counts:[0,0,0]
    property bool activeQueue:false
    Component.onDestruction:{backend.workers(false);backend.child("Stop")}
    Label {text:"Child process   /   bidirectional pipes";font.pixelSize:19;font.bold:true}
    Row {
        spacing:6
        Repeater {model:["Start","Ping","Pause","Resume","Stop"]
            Button {text:modelData;onClicked:backend.child(modelData)}}
    }
    Connections {target:backend;function onEventLog(data){messages.text=(messages.text+"\n"+data).slice(-3000);messages.cursorPosition=messages.length}}
    ScrollView {Layout.fillHeight:true;Layout.fillWidth:true
        TextArea {id:messages;readOnly:true;textFormat:TextEdit.PlainText;text:"Start a child, pause it, then ping. Resume to receive the pending reply."}}
    Label {text:"Producer and consumer   /   bounded queue";font.pixelSize:19;font.bold:true}
    Row {spacing:10
        Repeater {model:4
            Rectangle {width:76;height:40;radius:9;color:index<counts[2]?accent:tile
                Text {anchors.centerIn:parent;text:index<counts[2]?counts[1]+index+1:"";color:surface}}}
        Button {text:activeQueue?"Stop workers":"Run workers";onClicked:{activeQueue=!activeQueue;backend.workers(activeQueue)}}
    }
    Timer {interval:120;running:true;repeat:true;onTriggered:counts=backend.stats()}
    Label {text:"Produced "+counts[0]+"    •    Consumed "+counts[1]+"    •    "+(counts[2]===4?"Full — producer waits":counts[2]+" queued");color:muted}
}
