import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "Algorithms.js" as A

ColumnLayout {
    id:lab
    property int mode:tabs.currentIndex
    property var options:[["FCFS","Round Robin","SJF","Priority"],["FIFO","LRU","Optimal"],["FCFS","SSTF","SCAN","C-SCAN"],["Banker"],["Wait graph"],["First fit","Best fit","Worst fit"]]
    property var examples:[["0 0 0 0","6 3 5 2","3 2 1 4"],["7 0 1 2 0 3 0 4 2 3 0 3 2","",""],["98 183 37 122 14 124 65 67","",""],["1 1","1 0,0 1,1 1","2 1,1 2,2 2"],["2 3 1 0","",""],["100 500 200 300 600","212 417 112 426",""]]
    property var titles:[["Arrivals","Bursts","Priority"],["Pages"],["Cylinders"],["Available","Held","Maximum"],["Waits for"],["Blocks","Requests"]]
    property var bars:[]
    property string summary:""
    property string details:""
    property int step:0
    property bool ready:false
    property var links:[]
    property var waits:[]
    function selfTest(){
        let ok=true
        for(let i=0;i<6;i++){
            tabs.currentIndex=i
            reset()
            if(i===4 ? links.length!==4 : !bars.length){console.warn("Lab failed",i,summary);ok=false}
        }
        tabs.currentIndex=0;reset()
        return ok
    }
    spacing:12
    function reset(){
        if(!ready)return
        policy.currentIndex=mode===0?1:0
        let row=examples[mode];a.text=row[0];b.text=row[1];c.text=row[2]
        parameter.value=[2,3,53,1,1,1][mode];run()
    }
    Component.onCompleted:{ready=true;reset()}
    onModeChanged:reset()
    function run(){
        let out=[], p=policy.currentIndex
        replay.stop();details="";links=[]
        try {
            if(mode===0){
                let r=A.cpu(p,A.numbers(a.text,30,4),A.numbers(b.text,20,4),A.numbers(c.text,20,4),parameter.value)
                out=r.steps.map(s=>({label:s.job<0?"Idle":"P"+(s.job+1),size:s.duration,sub:String(s.start),key:s.job}))
                summary="Mean wait  "+r.mean.toFixed(2)+" ticks      •      Finish  "+r.total+"      •      Dispatches  "+r.steps.filter(s=>s.job>=0).length
                waits=r.waits
                details="Waiting time by job   /   ticks"
            } else if(mode===1){
                let r=A.pages(A.numbers(a.text,99),parameter.value,p)
                out=r.history.map(s=>({label:String(s.value),sub:s.frames.join("\n"),size:1,key:s.miss?2:0}))
                summary=r.faults+" faults     •     "+(out.length-r.faults)+" hits"
                details="Orange = fault. Green = hit. Read each column vertically."
            } else if(mode===2){
                let r=A.disk(A.numbers(a.text,199),parameter.value,p)
                out=r.path.map((v,i)=>({label:String(v),sub:String(i),size:1,key:i%6}))
                summary="Total head movement   "+r.distance+" cylinders"
                details="Starts at the leftmost entry. SCAN begins upward. Wrap distance counts."
            } else if(mode===3){
                let parse=s=>s.split(",").map(row=>A.numbers(row,99,2))
                let held=parse(b.text),max=parse(c.text)
                if(held.length!==max.length||held.length>8)throw Error("Use matching matrices up to 8 rows")
                let r=A.banker(A.numbers(a.text,99,2),held,max)
                summary=r.safe?"Safe sequence":"Unsafe state • no complete safe sequence"
                out=r.sequence.map((v,i)=>({label:v,sub:String(i+1),key:i%6,size:1}))
                details="Each pair describes resources A and B. Separate processes with commas."
            } else if(mode===4){
                let waits=A.numbers(a.text,4,4),cycle=false
                for(let i=1;i<=4;i++){
                    let seen=[],j=i
                    while(j && !seen.includes(j)){seen.push(j);j=waits[j-1]}
                    if(j)cycle=true
                }
                links=waits
                summary=cycle?"Cycle detected • deadlock in the single-instance model":"No wait cycle"
                details="P1–P4 each wait for one process. Enter 0 for no dependency."
                graph.requestPaint()
            } else {
                let space=A.numbers(a.text,9999), jobs=A.numbers(b.text,9999)
                let misses=0
                jobs.forEach((job,i)=>{
                    let ids=space.map((x,k)=>k).filter(k=>space[k]>=job)
                    if(p)ids.sort((x,y)=>(space[x]-space[y])*(p===1?1:-1))
                    if(ids.length)space[ids[0]]-=job
                    else misses++
                    out.push({label:"J"+(i+1),sub:ids.length?"B"+(ids[0]+1):"Fail",size:1,key:ids.length?0:2})
                })
                summary=misses+" unallocated requests"
                details="Remaining space by block    "+space.join("  /  ")
            }
        }catch(e){summary=e.message;out=[]}
        bars=out;step=out.length
    }
    TabBar {id:tabs;Layout.fillWidth:true
        Repeater {model:["CPU","Paging","Disk","Banker","Deadlock","Memory"];TabButton {text:modelData}}
    }
    RowLayout {
        ComboBox {id:policy;model:options[mode]||[];Layout.preferredWidth:148;onActivated:run()}
        Label {visible:mode<3;text:["Quantum","Frames","Head"][mode]||""}
        SpinBox {id:parameter;visible:mode<3;from:mode===2?0:1;to:mode===2?199:mode===1?5:20;onValueModified:run()}
        Item {Layout.fillWidth:true}
        Button {text:"Reset";onClicked:reset()}
        Button {text:"Run";highlighted:true;onClicked:run()}
        Button {text:"Replay";enabled:bars.length>0;onClicked:{step=0;replay.restart()}}
    }
    RowLayout {
        Layout.fillWidth:true
        ColumnLayout {Layout.fillWidth:true
            Label {text:titles[mode][0];color:muted}
            TextField {id:a;Layout.fillWidth:true;onAccepted:run()}}
        ColumnLayout {visible:titles[mode].length>1;Layout.fillWidth:true
            Label {text:titles[mode][1]||"";color:muted}
            TextField {id:b;Layout.fillWidth:true;onAccepted:run()}}
        ColumnLayout {visible:titles[mode].length>2;Layout.fillWidth:true
            Label {text:titles[mode][2]||"";color:muted}
            TextField {id:c;Layout.fillWidth:true;onAccepted:run()}}
    }
    Label {text:summary;font.pixelSize:17;font.bold:true;color:accent}
    Timer {id:replay;interval:350;repeat:true;onTriggered:{step++;if(step>=bars.length)stop()}}
    Flickable {
        id:strip;visible:mode!==4;Layout.fillWidth:true;Layout.fillHeight:true;clip:true
        contentWidth:chart.width;contentHeight:chart.height
        Layout.maximumHeight:mode===0||mode===2?90:200
        ScrollBar.horizontal:ScrollBar {}
        property real unit:Math.max(34,(width-bars.length*3)/Math.max(1,bars.reduce((n,x)=>n+x.size,0)))
        Row {
            id:chart;spacing:3
            Repeater {model:bars
                Column {spacing:5;opacity:index<step?1:0.1
                    Rectangle {
                        width:Math.floor(strip.unit*modelData.size);height:40;radius:7
                        color:modelData.key<0?"#8292ac":hues[modelData.key]
                        Text {anchors.centerIn:parent;text:modelData.label;font.bold:true;color:"#14223a"}
                    }
                    Label {text:modelData.sub;color:muted;anchors.horizontalCenter:parent.horizontalCenter}
                }
            }
        }
    }
    Item {
        visible:mode===2;Layout.fillWidth:true;Layout.preferredHeight:50
        Rectangle {height:4;width:parent.width-30;x:15;y:16;color:tile}
        Rectangle {
            width:16;height:16;radius:8;color:accent;y:10
            x:7+(parent.width-30)*(bars.length&&step?Number(bars[Math.min(step,bars.length)-1].label):0)/199
            Behavior on x {NumberAnimation {duration:280}}
        }
        Label {y:29;text:"0";color:muted}
        Label {y:29;text:"199";color:muted;anchors.right:parent.right}
    }
    Canvas {
        id:graph;visible:mode===4;Layout.fillWidth:true;Layout.fillHeight:true
        onWidthChanged:requestPaint()
        onPaint:{
            let g=getContext("2d");g.reset();g.strokeStyle="#7786bf";g.lineWidth=2
            links.forEach((v,i)=>{
                let x=55+i*width/4,y=height-24,end=55+(v-1)*width/4
                if(v){
                    g.beginPath();g.moveTo(x,y);g.bezierCurveTo(x-30,0,end+30,0,end,y-20);g.stroke()
                    g.beginPath();g.moveTo(end-4,y-30);g.lineTo(end,y-20);g.lineTo(end+9,y-27);g.stroke()
                }
                g.fillStyle="#76ecd3";g.beginPath();g.arc(x,y,19,0,Math.PI*2);g.fill()
                g.fillStyle="#102238";g.font="14px sans-serif";g.fillText("P"+(i+1),x-9,y+5)
            })
        }
    }
    Label {text:details;color:muted;Layout.fillWidth:true;wrapMode:Text.Wrap}
    RowLayout {
        visible:mode===0;Layout.fillWidth:true;spacing:10
        Repeater {
            model:waits
            Rectangle {
                Layout.fillWidth:true;height:60;radius:10;color:tile
                Label {x:14;y:10;text:"P"+(index+1);color:muted}
                Label {anchors.right:parent.right;anchors.rightMargin:14;y:9;text:modelData;font.bold:true}
                Rectangle {x:14;y:39;width:(parent.width-28)*modelData/Math.max(1,Math.max.apply(null,waits));height:5;radius:3;color:hues[index]}
            }
        }
    }
}
