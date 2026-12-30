import QtQuick
import QtQuick.Controls
import QtQuick.Window
import Qt.labs.settings
import QtMultimedia

ApplicationWindow {
    id: shell
    readonly property bool nativeSession: backend.desktopSession()
    readonly property bool live: backend.liveSession()
    readonly property string accountName: backend.account()
    property string pendingAction: ""
    function systemTool(tool) {
        if(!backend.systemApp(tool))notify("Could not start "+tool)
    }
    function requestPower(tool) {
        if(dirty){openApp(3);notify("Save changes before ending your session.");return}
        pendingAction=tool
        confirmPower.open()
    }
    readonly property bool direct: appIndexArg >= 0
    Component.onCompleted: {
        if (direct) {
            phase = 2
            openApp(appIndexArg)
        }
    }
    flags: nativeSession && !direct ? Qt.Window | Qt.FramelessWindowHint : Qt.Window
    visibility: nativeSession && !direct ? Window.Maximized : Window.Windowed
    visible: true
    width: direct ? 880 : 1240; height: direct ? 540 : 800
    minimumWidth: nativeSession?760:850; minimumHeight: nativeSession?530:650
    title: direct && current >= 0 ? names[current] : "Aurora OS • Desktop"
    Settings {
        id: prefs
        property bool light: false
        property int wall: 0
        property string profile: "Guest"
        property string profiles: "Guest"
        property bool sound: true
    }
    property color ink: prefs.light?"#16263e":"#edf5ff"
    property color muted: prefs.light?"#50627b":"#acbdd6"
    property color surface: prefs.light?"#f4f7fc":"#101c32"
    property color tile: prefs.light?"#dde6f3":"#21314d"
    property color accent: prefs.light?"#006d69":"#76ecd3"
    property var hues: ["#75e6cb","#b4acff","#ffb78c","#fa99c5","#9dceff","#f1db80"]
    property var names: ["Files","Terminal","Monitor","Editor","OS Lab","Processes","Calculator","Paint","Media","Games","Settings","Security Lab","Aurora AI"]
    property var sources: ["Files","Terminal","Monitor","Editor","Lab","Workers","Calculator","Paint","Media","Games","Preferences","SecurityLab","Assistant"]
    property int highest: 1
    property int current: -1
    property int phase: 0
    property string notification: ""
    property string readings: "Reading system counters…"
    property bool allowExit: false
    property bool dirty: false
    property string workspacePath: backend.folder()
    property bool restarting: false
    property bool quitting: false
    property bool checking: false
    property bool passed: true
    palette.window: surface
    palette.windowText: ink
    palette.button: tile
    palette.buttonText: ink
    palette.base: prefs.light?"#ffffff":"#0b1629"
    palette.text: ink
    palette.placeholderText: muted
    palette.highlight: "#248581"
    palette.highlightedText: "white"
    font.pixelSize: 14
    function enter(){prefs.profile=profiles.currentText;phase=2}
    function notify(message) { notification=message; fade.restart() }
    function openApp(i) {
        if (direct) {
            current = i
            standalone.source = sources[i] + ".qml"
            return standalone.item
        }
        let w=panels.itemAt(i)
        w.opened=true; w.visible=true; w.raisePanel()
        return w.content
    }
    function exportBranding(){
        boot.stop()
        sky.grabToImage(function(wall){
            if(!wall.saveToFile("sky.png"))return
            signature.grabToImage(function(logo){
                if(logo.saveToFile("signature.png")) Qt.quit()
            })
        })
    }
    function checkAll() {
        checking=true; phase=2; boot.stop()
        for(let i=0;i<names.length;i++) {
            let app=openApp(i)
            if(!app)passed=false
            panels.itemAt(i).visible=false
        }
        let lab=openApp(4)
        if(!lab || !lab.selfTest())passed=false
        let security=openApp(11)
        if(!security || !security.selfTest())passed=false
        if(!panels.itemAt(9).content.selfTest())passed=false
        if(!panels.itemAt(6).content.selfTest())passed=false
    }
    function power(reboot) {
        if(dirty) {notify("Save or discard your editor changes first.");openApp(3);return}
        restarting=reboot; quitting=true; phase=3
        if(reboot){
            for(let i=0;i<names.length;i++){let w=panels.itemAt(i);w.visible=false;w.opened=false}
            backend.stopCommand()
        }
        boot.restart()
    }
    onClosing: function(e) {
        if (direct) {
            if (dirty) { e.accepted=false; notify("Save or discard your edits first") }
            return
        }
        if(!allowExit){e.accepted=false; power(false)} }
    Connections { target: backend
        function onReport(data){readings=data}
        function onFolderChanged(){workspacePath=backend.folder()}
    }
    onFrameSwapped: if(phase===0 && !boot.running)boot.start()
    SoundEffect { id: chime; source: "start.wav"; volume: 0.18 }
    Timer { id: fade; interval: 3300; onTriggered: notification="" }
    Timer {
        id: boot; interval: quitting?850:3000
        onTriggered: {
            if(quitting && !restarting){allowExit=true; shell.close();return}
            if(quitting){quitting=false;restarting=false;phase=0;return}
            phase=nativeSession?2:1
            if(live && Qt.application.arguments.indexOf("--install")>=0)systemTool("install")
            if(prefs.sound && !checking) chime.play()
        }
    }
    component LabelText: Text {
        color: shell.ink; font.pixelSize: 15; textFormat: Text.PlainText
    }
    AuroraSky {id:sky;anchors.fill:parent;variant:prefs.wall}
    Rectangle {anchors.fill:parent;color:"#52030a21";visible:phase!==2}
    Dialog {
        id:confirmPower
        anchors.centerIn:parent;modal:true
        title:pendingAction==="shutdown"?"Shut down?":pendingAction==="reboot"?"Restart the computer?":"End the session?"
        standardButtons: Dialog.Ok | Dialog.Cancel
        Label {text:live?"The live session will end. Temporary files will be lost.":"Save your work in other applications first."}
        onAccepted:systemTool(pendingAction)
    }
    Signature {id:signature;anchors.centerIn:parent;visible:phase===0}
    Item {
        anchors.fill: parent; visible: phase===2 && !direct
        Rectangle {
            height:44;width:parent.width;color:"#b510192f"
            Row {
                x:14;anchors.verticalCenter:parent.verticalCenter;spacing:18
                LabelText {color:"white";text:"✦   Aurora OS";font.bold:true;anchors.verticalCenter:parent.verticalCenter
                    MouseArea {anchors.fill:parent;onClicked:menu.open()} }
                LabelText {color:"#c8d4ef";text:current<0?"Desktop":names[current];anchors.verticalCenter:parent.verticalCenter}
            }
            Row {
                anchors.right:parent.right;anchors.rightMargin:14;anchors.verticalCenter:parent.verticalCenter;spacing:12
                LabelText {id:clock;color:"white";anchors.verticalCenter:parent.verticalCenter
                    Timer {interval:1000;running:true;repeat:true;triggeredOnStart:true
                        onTriggered:clock.text=Qt.formatDateTime(new Date(),"ddd, d MMM    hh:mm")}}
                Button {text:(nativeSession?accountName:prefs.profile)+"   ▾"; flat:true; palette.buttonText:"white";onClicked:menu.open()}
            }
        }
        Menu {
            id:menu;x:shell.width-width-12;y:44
            MenuItem {text:"Settings";onTriggered:openApp(10)}
            MenuItem {visible:live;height:visible?implicitHeight:0;text:"Install Aurora OS";onTriggered:systemTool("install")}
            MenuItem {visible:nativeSession;height:visible?implicitHeight:0;text:"Linux terminal";onTriggered:systemTool("terminal")}
            MenuItem {visible:nativeSession;height:visible?implicitHeight:0;text:"System files";onTriggered:systemTool("files")}
            MenuItem {visible:!nativeSession;height:visible?implicitHeight:0;text:"Switch profile";onTriggered:phase=1}
            MenuItem {text:"Restart desktop";onTriggered:power(true)}
            MenuItem {visible:nativeSession;height:visible?implicitHeight:0;text:"Log out";onTriggered:requestPower("logout")}
            MenuItem {visible:nativeSession;height:visible?implicitHeight:0;text:"Reboot";onTriggered:requestPower("reboot")}
            MenuItem {visible:nativeSession;height:visible?implicitHeight:0;text:"Shut down";onTriggered:requestPower("shutdown")}
            MenuItem {text:nativeSession?"Show LXQt desktop":"Exit Aurora OS";onTriggered:power(false)}
        }
        Button {
            visible:live;z:8
            anchors.horizontalCenter:parent.horizontalCenter;y:4;height:36
            text:"Install Aurora OS 1.0";highlighted:true
            onClicked:systemTool("install")
        }
        Item {
            id:desk;anchors.fill:parent;anchors.topMargin:48;anchors.bottomMargin:82
            MouseArea {anchors.fill:parent;acceptedButtons:Qt.RightButton;onClicked:context.popup()}
            Column {
                x:12;y:22;spacing:16
                Repeater {
                    model:[0,1,4,11]
                    Rectangle {
                        width:78;height:68;radius:14;color:shortcut.containsMouse?"#44364969":"transparent"
                        Column {
                            anchors.centerIn:parent;spacing:5
                            AuroraIcon {anchors.horizontalCenter:parent.horizontalCenter;kind:modelData;width:42}
                            LabelText {anchors.horizontalCenter:parent.horizontalCenter;text:names[modelData];color:"white";font.pixelSize:13}
                        }
                        MouseArea {id:shortcut;anchors.fill:parent;hoverEnabled:true;onDoubleClicked:openApp(modelData)}
                    }
                }
            }
            Menu {id:context
                MenuItem {text:"New text file";onTriggered:openApp(3).newDocument()}
                MenuItem {text:"Change wallpaper";onTriggered:openApp(10)}
                MenuItem {text:"Hide windows";onTriggered:{for(let i=0;i<names.length;i++)panels.itemAt(i).visible=false;current=-1}}
            }
            Repeater {
                id:panels;model:names
                Rectangle {
                    id:win
                    property int appIndex:index
                    property bool opened:false
                    property bool zoom:false
                    property real wantedW: (appIndex===4||appIndex===11)?810:appIndex===6?410:680
                    property real wantedH: (appIndex===4||appIndex===11)?540:462
                    property real px:(desk.width-width)/2+(appIndex%4-1)*26
                    property real py:(desk.height-height)/2+(appIndex%3-1)*24
                    property alias content:loader.item
                    visible:false
                    opacity:visible?1:0
                    Behavior on opacity {NumberAnimation {duration:155}}
                    width:zoom?desk.width:Math.min(desk.width,wantedW)
                    height:zoom?desk.height:Math.min(desk.height,wantedH)
                    x:zoom?0:Math.min(Math.max(0,px),desk.width-width)
                    y:zoom?0:Math.min(Math.max(0,py),desk.height-height)
                    color:surface;radius:18;border.color:current===appIndex?accent:"#65749a"
                    function raisePanel(){z=++highest;current=appIndex;forceActiveFocus()}
                    TapHandler {onPressedChanged:if(pressed){win.z=++highest;current=win.appIndex}}
                    MouseArea {
                        width:parent.width-140;height:52
                        property point start
                        onPressed:function(m){win.raisePanel();start=mapToItem(desk,m.x,m.y)}
                        onPositionChanged:function(m){
                            if(!pressed||win.zoom)return
                            let p=mapToItem(desk,m.x,m.y)
                            win.px=win.x+p.x-start.x;win.py=win.y+p.y-start.y;start=p
                        }
                        onDoubleClicked:win.zoom=!win.zoom
                    }
                    AuroraIcon {x:16;y:10;kind:appIndex;width:30}
                    LabelText {x:56;y:17;text:names[appIndex];font.bold:true}
                    Row {anchors.right:parent.right;anchors.rightMargin:10;y:9;spacing:4
                        Button {width:34;text:"−";onClicked:{win.visible=false;current=-1}}
                        Button {width:34;text:"□";onClicked:win.zoom=!win.zoom}
                        Button {width:34;text:"×";onClicked:{
                            if(appIndex===3&&dirty){notify("Save or discard changes first");return}
                            win.visible=false;win.opened=false;current=-1
                        }}
                    }
                    Rectangle {y:51;width:parent.width;height:1;color:tile}
                    Loader {
                        id:loader;active:win.opened;source:sources[win.appIndex]+".qml"
                        anchors.fill:parent;anchors.margins:18;anchors.topMargin:65;clip:true
                        onStatusChanged:if(status===Loader.Error)notify("Unable to load "+names[win.appIndex])
                    }
                    LabelText {visible:!win.zoom;anchors.bottom:parent.bottom;anchors.right:parent.right;anchors.margins:4;text:"◢";color:muted
                        MouseArea {anchors.fill:parent;anchors.margins:-5;cursorShape:Qt.SizeFDiagCursor
                            onPressed:{win.px=win.x;win.py=win.y}
                            onPositionChanged:function(m){
                                if(!pressed)return
                                let p=mapToItem(win,m.x,m.y)
                                win.wantedW=Math.min(desk.width-win.x,Math.max(win.appIndex===6?390:650,p.x+5))
                                win.wantedH=Math.min(desk.height-win.y,Math.max(450,p.y+5))
                            }
                        }
                    }
                }
            }
        }
        Rectangle {
            anchors.horizontalCenter:parent.horizontalCenter;anchors.bottom:parent.bottom;anchors.bottomMargin:10
            width:dock.width+22;height:69;radius:21;color:"#e6111d34";border.color:"#617198"
            Row {id:dock;anchors.centerIn:parent;spacing:6
                Repeater {model:names
                    Rectangle {
                        width:Math.min(64,Math.floor((shell.width-90)/names.length));height:54;radius:13;color:hover.containsMouse||current===index?"#3b4e70":"transparent"
                        Column {anchors.centerIn:parent;spacing:2
                            AuroraIcon {kind:index;anchors.horizontalCenter:parent.horizontalCenter
                                scale:hover.containsMouse?1.16:1
                                Behavior on scale {NumberAnimation {duration:140}}
                            }
                            LabelText {text:index===11?"Security":modelData;color:"white";font.pixelSize:11;anchors.horizontalCenter:parent.horizontalCenter}
                        }
                        MouseArea {id:hover;anchors.fill:parent;hoverEnabled:true;cursorShape:Qt.PointingHandCursor;onClicked:openApp(index)}
                    }
                }
            }
        }
    }
    Rectangle {
        anchors.centerIn:parent;width:430;height:300;radius:28;color:"#db0a152d";border.color:"#46597d";visible:phase===1||phase===3
        Column {anchors.centerIn:parent;spacing:18
            opacity:phase===3?0.35:1
            Behavior on opacity {NumberAnimation {duration:600}}
            LabelText {text:"AURORA OS";font.letterSpacing:5;font.pixelSize:31;font.bold:true;color:"#aafaff";anchors.horizontalCenter:parent.horizontalCenter}
            LabelText {text:phase===0?"Starting desktop…":phase===3?"Closing session…":"Choose a local profile";color:"white";anchors.horizontalCenter:parent.horizontalCenter}
            BusyIndicator {running:phase!==1;visible:running;anchors.horizontalCenter:parent.horizontalCenter}
            ComboBox {id:profiles;visible:phase===1;model:prefs.profiles.split("|");currentIndex:model.indexOf(prefs.profile);width:260;height:40;anchors.horizontalCenter:parent.horizontalCenter}
            Button {visible:phase===1;width:260;height:44;highlighted:true;anchors.horizontalCenter:parent.horizontalCenter;text:"Enter desktop  →";onClicked:shell.enter()}
            Shortcut {sequence:"Return";enabled:phase===1;onActivated:shell.enter()}
        }
    }
    Rectangle {
        anchors.fill: parent
        visible: direct
        color: shell.surface
        Rectangle { width: parent.width; height: 3; color: shell.accent }
        Loader {
            id: standalone
            anchors.fill: parent
            anchors.margins: 14
            anchors.topMargin: back.visible ? 50 : 14
        }
        Button {
            id: back
            visible: appIndexArg === 0 && current === 3
            x: 12; y: 9
            text: "<  Files"
            onClicked: dirty ? notify("Save or discard your edits first") : openApp(0)
        }
    }
    Rectangle {visible:notification!=="";anchors.right:parent.right;anchors.rightMargin:18;y:55;radius:10;color:tile
        width:notice.width+28;height:notice.height+24
        LabelText {id:notice;anchors.centerIn:parent;text:notification;width:Math.min(420,implicitWidth);wrapMode:Text.Wrap}
    }
}

