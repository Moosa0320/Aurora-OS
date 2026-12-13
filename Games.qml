import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
ColumnLayout {
    id:game
    property int kind:select.currentIndex
    property var cells:[]
    property var bombs:[]
    property var snake:[44,43,42]
    property int food:76
    property int dir:1
    property int nextDir:1
    property string turn:"X"
    property string message:""
    property bool over:false
    property bool playing:false
    function selfTest(){
        reset()
        ;[0,3,1,4,2].forEach(i=>choose(i))
        let ok=over && message==="X wins"
        select.currentIndex=1;reset();choose(bombs[0])
        ok=ok && over
        select.currentIndex=0;reset()
        return ok
    }
    function reset(){
        playing=false;over=false;turn="X";cells=Array(kind===0?9:100).fill("")
        message=kind===0?"X to move":kind===1?"Reveal 88 safe squares":"Use arrow keys to steer"
        bombs=[];snake=[44,43,42];food=76;dir=1;nextDir=1
        while(bombs.length<12){let n=Math.floor(Math.random()*100);if(!bombs.includes(n))bombs.push(n)}
    }
    Component.onCompleted:reset()
    function choose(i){
        if(over||cells[i]||kind===2)return
        let copy=cells.slice()
        if(kind===0){
            copy[i]=turn
            let wins=[[0,1,2],[3,4,5],[6,7,8],[0,3,6],[1,4,7],[2,5,8],[0,4,8],[2,4,6]]
            if(wins.some(row=>row.every(k=>copy[k]===turn))){over=true;message=turn+" wins"}
            else if(!copy.includes("")){over=true;message="Draw"}
            else {turn=turn==="X"?"O":"X";message=turn+" to move"}
        }else if(bombs.includes(i)){
            bombs.forEach(b=>copy[b]="✹");over=true;message="Mine hit"
        }else{
            let near=bombs.filter(b=>Math.abs(b%10-i%10)<=1&&Math.abs(Math.floor(b/10)-Math.floor(i/10))<=1)
            copy[i]=String(near.length)
            if(copy.filter(x=>x==="").length===12){message="Board cleared";over=true}
        }
        cells=copy
    }
    Timer {
        running:playing&&kind===2&&game.visible&&shell.current===9&&shell.phase===2
        repeat:true;interval:235
        onTriggered:{
            dir=nextDir
            let h=snake[0]+dir,body=snake.slice()
            if(h!==food)body.pop()
            if(h<0||h>99||Math.abs(h%10-snake[0]%10)>1||body.includes(h)){over=true;playing=false;message="Game over";return}
            body.unshift(h);snake=body
            if(h===food){
                if(body.length===100){over=true;playing=false;message="You win";return}
                while(body.includes(food))food=Math.floor(Math.random()*100)
                message="Score "+(body.length-3)
            }
        }
    }
    RowLayout {
        ComboBox {id:select;model:["Tic-Tac-Toe","Minesweeper","Snake"];onActivated:reset()}
        Button {text:"Reset";onClicked:reset()}
        Button {visible:kind===2;enabled:!over;text:playing?"Pause":"Start";onClicked:{playing=!playing;board.forceActiveFocus()}}
        Label {text:message;color:accent}
    }
    Item {
        Layout.fillWidth:true;Layout.fillHeight:true
        Grid {
            id:board;anchors.centerIn:parent;columns:kind===0?3:10;spacing:3
            Keys.onPressed:function(e){
                let move=({16777234:-1,16777235:-10,16777236:1,16777237:10})[e.key]
                if(move&&move!==-dir){nextDir=move;e.accepted=true}
            }
            Repeater {model:cells.length
                Rectangle {
                    width:Math.floor((board.parent.height+3)/board.columns)-3;height:width;radius:5
                    color:kind===2?(snake.includes(index)?accent:food===index?"#ff8054":tile):tile
                    Label {anchors.centerIn:parent;text:cells[index]||"";font.pixelSize:kind===0?32:14}
                    MouseArea {anchors.fill:parent;onClicked:{board.forceActiveFocus();choose(index)}}
                }
            }
        }
    }
}
