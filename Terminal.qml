import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
ColumnLayout {
    Label {text:"Linux /bin/sh   •   "+shell.workspacePath+"   •   Each command starts a new shell";color:muted}
    ScrollView {
        Layout.fillWidth:true;Layout.fillHeight:true
        TextArea {id:log;readOnly:true;selectByMouse:true;wrapMode:TextEdit.Wrap;font.family:"monospace"
            textFormat:TextEdit.PlainText;text:"Commands run with your Linux account permissions.\n"}
    }
    Connections {target:backend;function onOutput(data){log.text=(log.text+data).slice(-32000);log.cursorPosition=log.length}}
    RowLayout {
        TextField {id:cmd;Layout.fillWidth:true;placeholderText:"Try uname -a";onAccepted:run()
            function run(){if(!text.trim())return;log.append("$ "+text);backend.command(text);clear()}}
        Button {text:"Run";onClicked:cmd.run()}
        Button {text:"Stop shell";onClicked:backend.stopCommand()}
        Button {text:"Clear";onClicked:log.clear()}
    }
}
