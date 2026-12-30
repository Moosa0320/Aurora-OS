import QtQuick
import QtQuick.Window
import QtQuick.Controls
Window {
    id: pet
    width: 80; height: 80
    visible: true
    flags: Qt.Tool | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint
    color: "transparent"
    title: "Aurora Pets"
    property bool fox: true
    property bool roaming: true
    property int tick: 0
    property int direction: -1
    property int jump: 0
    property int ground: 90
    property bool sleeping: false
    Component.onCompleted: { x = Screen.width - 112; y = ground }
    Timer {
        interval: 90; repeat: true; running: !pointer.pressed
        onTriggered: {
            pet.tick++
            if (pet.roaming && !pet.sleeping && pet.tick%120 < 44) {
                if (pet.x <= 10) pet.direction = 1
                if (pet.x >= pet.screen.width - 90) pet.direction = -1
                pet.x += 3 * pet.direction
            }
            if (pet.jump > 0) {
                pet.jump--
                pet.y = Math.max(0,pet.ground - Math.round(52*Math.sin(pet.jump*Math.PI/10)))
            }
            art.requestPaint()
        }
    }
    Canvas {
        id: art
        anchors.fill: parent
        onPaint: {
            let c = getContext("2d")
            c.reset()
            let outline = "#101b36", fur = pet.fox ? "#ff9750" : "#55dbcc"
            function box(x,y,w,h,color) { c.fillStyle=color; c.fillRect(x*4,y*4,w*4,h*4) }
            let step = pet.roaming && !pet.sleeping && pet.tick%120 < 44 && pet.tick%6 < 3
            let blink = pet.sleeping || pet.tick%43 < 2
            if (pet.direction > 0) {c.translate(80,0); c.scale(-1,1)}
            let wag = pet.tick%12 < 6 ? 0 : 1
            box(14,11+wag,5,6,outline); box(15,12+wag,3,4,fur); box(16,11+wag,2,2,"#fff8e0")
            box(5,11,10,7,outline); box(6,12,8,5,fur); box(7,13,5,4,"#fff8e0")
            box(5,17,4,step?1:2,outline); box(11,17,4,step?2:1,outline)
            if (step) c.translate(0,-3)
            for(let i of [3,12]) {
                let top=pet.fox?2:0
                box(i,top,4,7,outline);box(i+1,top+1,2,5,fur);box(i+1,top+2,2,3,"#ffbec3")
            }
            box(3,5,13,8,outline);box(2,7,15,5,outline);box(4,6,11,6,fur);box(3,8,13,3,fur)
            box(5,10,9,2,"#fff8e0");box(8,10,3,1,outline)
            for(let i of [5,12]) {
                box(i,blink?9:7,2,blink?1:3,outline)
                if(!blink)box(i,7,1,1,"white")
                box(i-1,10,2,1,"#ff7784")
            }
        }
    }
    MouseArea {
        id: pointer
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        property point origin
        property bool moved
        onPressed: function(m) { origin=Qt.point(m.x,m.y); moved=false }
        onPositionChanged: function(m) {
            if (!(pressedButtons & Qt.LeftButton)) return
            if (Math.abs(m.x-origin.x)+Math.abs(m.y-origin.y)>3) moved=true
            if (moved) {
                pet.jump=0
                pet.x=Math.max(0,Math.min(pet.screen.width-80,pet.x+m.x-origin.x))
                pet.y=Math.max(0,Math.min(pet.screen.height-120,pet.y+m.y-origin.y))
                pet.ground=pet.y
            }
        }
        onReleased: function(m) {
            if (m.button===Qt.RightButton) pet.menu()
            else if (!moved) {pet.sleeping=false;pet.jump=10}
        }
    }
    function menu() { options.visible=true; options.x=Math.min(pet.screen.width-180,pet.x); options.y=Math.min(pet.screen.height-240,pet.y+76); options.requestActivate() }
    Window {
        id: options
        width: 176; height: 182; flags: Qt.Popup | Qt.FramelessWindowHint
        color: "#17263d"
        Column {
            anchors.centerIn: parent
            Repeater {
                model: [pet.fox?"Switch to bunny":"Switch to fox",pet.roaming?"Stay here":"Walk around",pet.sleeping?"Wake up":"Sleep","Hide pet"]
                Button {
                    width: 158; height: 40
                    text: modelData
                    onClicked: {
                        if (index===0) pet.fox=!pet.fox
                        if (index===1) pet.roaming=!pet.roaming
                        if (index===2) pet.sleeping=!pet.sleeping
                        if (index===3) Qt.quit()
                        options.hide()
                    }
                }
            }
        }
    }
}
