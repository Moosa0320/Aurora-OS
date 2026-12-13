import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
ColumnLayout {
    property color pen:"#152440"
    RowLayout {
        Repeater {model:["#152440","#008a83","#fb7457","#8959fa","#ffffff"]
            Rectangle {width:30;height:30;radius:15;color:modelData;border.width:pen==color?3:1;border.color:"#929eae"
                MouseArea {anchors.fill:parent;onClicked:pen=modelData}}}
        Slider {id:brush;from:2;to:30;value:6;Layout.preferredWidth:110}
        Button {text:"Clear";onClicked:{canvas.paths=[];canvas.requestPaint()}}
        Button {text:"Save PNG";onClicked:{
            let name=backend.folder()+"/drawing-"+Date.now()+".png"
            shell.notify(canvas.save(name)?"Saved "+name:"Could not save")
        }}
    }
    Canvas {
        id:canvas;Layout.fillWidth:true;Layout.fillHeight:true
        property var paths:[]
        onPaint:{
            let g=getContext("2d");g.fillStyle="white";g.fillRect(0,0,width,height);g.lineCap="round";g.lineJoin="round"
            paths.forEach(s=>{
                g.strokeStyle=s.color;g.lineWidth=s.size;g.beginPath();g.moveTo(s.xy[0],s.xy[1])
                for(let i=2;i<s.xy.length;i+=2)g.lineTo(s.xy[i],s.xy[i+1])
                g.stroke()
            })
        }
        MouseArea {
            anchors.fill:parent
            onPressed:function(m){canvas.paths.push({xy:[m.x,m.y,m.x+0.1,m.y],color:pen.toString(),size:brush.value});canvas.requestPaint()}
            onPositionChanged:function(m){if(pressed){canvas.paths[canvas.paths.length-1].xy.push(m.x,m.y);canvas.requestPaint()}}
        }
    }
}
