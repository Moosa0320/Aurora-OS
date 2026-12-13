import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
ColumnLayout {
    Label {text:"Appearance";font.pixelSize:22;font.bold:true}
    Row {spacing:8
        Repeater {model:["Polar","Boreal","Violet"]
            Button {text:modelData;highlighted:prefs.wall===index;onClicked:prefs.wall=index}}
    }
    Switch {text:"Light windows";checked:prefs.light;onClicked:prefs.light=checked}
    Switch {text:"Startup sound";checked:prefs.sound;onClicked:prefs.sound=checked}
    Label {text:shell.nativeSession?"Linux account   /   "+shell.accountName:"Local profiles";font.bold:true;font.pixelSize:19}
    Flow {
        visible:shell.nativeSession
        Layout.fillWidth:true
        Layout.preferredHeight:width<550?82:44
        spacing:6
        Repeater {model:["Display","Sound","Network","Settings","Terminal","Files"]
            Button {text:modelData;onClicked:shell.systemTool(modelData.toLowerCase())}
        }
    }
    Label {visible:!shell.nativeSession;text:"Profiles share this Linux account, files and settings.";color:muted}
    Row {visible:!shell.nativeSession;spacing:8
        TextField {id:nickname;placeholderText:"New profile";maximumLength:18}
        Button {text:"Add";onClicked:{
            let s=nickname.text.trim()
            if(!/^[a-zA-Z0-9 _-]+$/.test(s)||prefs.profiles.split("|").includes(s)){shell.notify("Choose a unique profile name");return}
            prefs.profiles+="|"+s;nickname.clear();shell.notify("Profile added")
        }}
        Button {text:"Switch profile";onClicked:shell.phase=1}
        Button {text:"Remove current";enabled:prefs.profile!=="Guest";onClicked:{
            let old=prefs.profile;prefs.profile="Guest";prefs.profiles=prefs.profiles.split("|").filter(s=>s!==old).join("|")
        }}
    }
    Item {Layout.fillHeight:true}
    Label {text:"Aurora OS 1.0 Polaris   /   Qt Quick   /   Linux";color:muted}
}
