import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ColumnLayout {
    id: browser
    property bool trash: false
    function refresh(){ listing.model=backend.files(trash); listing.currentIndex=-1 }
    function perform(action) {
        if(listing.currentIndex<0)return
        let source=listing.model[listing.currentIndex]
        if(action==="open"){shell.openApp(3).loadFile(source);return}
        let r=backend.file(action,source,destination.text)
        shell.notify(r.ok?(action==="lock"?"Owner write disabled":action==="unlock"?"Owner write enabled":"Workspace updated"):r.text)
        refresh()
    }
    Component.onCompleted:refresh()
    Connections {target:shell;function onCurrentChanged(){if(shell.current===0)browser.refresh()}}
    RowLayout {
        Button {text:"Workspace";highlighted:!trash;onClicked:{trash=false;refresh()}}
        Button {text:"Trash";highlighted:trash;onClicked:{trash=true;refresh()}}
        Button {text:"Refresh";onClicked:refresh()}
        Item {Layout.fillWidth:true}
        Button {text:"+ New text file";onClicked:shell.openApp(3).newDocument()}
    }
    RowLayout {
        Label {text:shell.workspacePath+(trash?"/.Trash":"");color:muted;Layout.fillWidth:true;elide:Text.ElideMiddle}
        TextField {id:folderName;placeholderText:"Folder or blank for home";maximumLength:40}
        Button {text:"Open / create";onClicked:{
            if(shell.dirty){shell.notify("Save changes first");return}
            if(!backend.workspace(folderName.text)){shell.notify("Use letters, digits, underscores or dashes");return}
            trash=false;refresh()
        }}
    }
    ListView {
        id:listing;Layout.fillWidth:true;Layout.fillHeight:true;clip:true
        ScrollBar.vertical:ScrollBar {}
        Label {anchors.centerIn:parent;visible:listing.count===0;text:trash?"Trash is empty":"Create your first text file to get started";color:muted}
        delegate:ItemDelegate {
            width:listing.width;text:modelData;highlighted:listing.currentIndex===index
            onClicked:listing.currentIndex=index
            onDoubleClicked:if(!trash)perform("open")
        }
    }
    RowLayout {
        visible:!trash
        Label {text:"Owner write access (.txt)";color:muted}
        Button {text:"Disable";enabled:listing.currentIndex>=0;onClicked:perform("lock")}
        Button {text:"Enable";enabled:listing.currentIndex>=0;onClicked:perform("unlock")}
    }
    RowLayout {
        enabled:listing.currentIndex>=0
        Button {visible:!trash;text:"Open";onClicked:perform("open")}
        TextField {id:destination;visible:!trash;Layout.fillWidth:true;placeholderText:"Destination name"}
        Button {visible:!trash;text:"Rename";onClicked:perform("rename")}
        Button {visible:!trash;text:"Copy";onClicked:perform("copy")}
        Button {text:trash?"Restore":"Move to Trash";onClicked:perform(trash?"restore":"trash")}
    }
}
