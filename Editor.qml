import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
ColumnLayout {
    property string original: ""
    property string saved: ""
    Connections {target:backend;function onFolderChanged(){setDocument("","")}}
    function setDocument(name,data){original=name;saved=data;filename.text=name;body.text=data;shell.dirty=false}
    function newDocument(){if(shell.dirty)shell.notify("Save or discard edits first");else setDocument("","")}
    function loadFile(name){
        if(shell.dirty){shell.notify("Save or discard edits first");return}
        let r=backend.file("read",name,"")
        if(r.ok)setDocument(name,r.text)
        else shell.notify(r.text)
    }
    function save(){
        let update=original!=="" && original===filename.text
        if(update){
            let existing=backend.file("read",original,"")
            if(!existing.ok || existing.text!==saved){shell.notify("File changed. Save under a new name.");return}
        }
        let r=backend.file(update?"save":"create",filename.text,body.text)
        if(r.ok)setDocument(filename.text,body.text)
        shell.notify(r.ok?"Saved to "+backend.folder():r.text)
    }
    RowLayout {
        TextField {id:filename;Layout.fillWidth:true;placeholderText:"notes.txt"}
        Button {text:"New";onClicked:newDocument()}
        Button {text:"Discard";enabled:shell.dirty;onClicked:setDocument(original,saved)}
        Button {text:"Save";highlighted:true;onClicked:save()}
    }
    ScrollView {
        Layout.fillWidth:true;Layout.fillHeight:true
        TextArea {id:body;textFormat:TextEdit.PlainText;wrapMode:TextEdit.Wrap;selectByMouse:true
            placeholderText:"Write something…";onTextChanged:shell.dirty=text!==saved}
    }
    Label {text:(shell.dirty?"Unsaved changes   •   ":"")+body.length+" characters   /   UTF-8";color:muted}
}
