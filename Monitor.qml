import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
ColumnLayout {
    Label {text:shell.readings.split("\n")[0];font.bold:true;color:accent}
    TextField {id:query;Layout.fillWidth:true;placeholderText:"Filter by process name or PID"}
    ScrollView {
        Layout.fillWidth:true;Layout.fillHeight:true
        TextArea {
            readOnly:true;textFormat:TextEdit.PlainText;font.family:"monospace";selectByMouse:true
            text:shell.readings.split("\n").slice(2).filter((line,i)=>!i||line.toLowerCase().includes(query.text.toLowerCase())).join("\n")
        }
    }
    Label {text:"Live Linux snapshot   /   Sample interval 2 seconds";color:muted}
}
