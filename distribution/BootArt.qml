import QtQuick
import ".."

Rectangle {
    width:640;height:480;color:"#071329"
    property bool emblem:false
    AuroraSky {anchors.fill:parent;visible:!parent.emblem}
    Rectangle {anchors.fill:parent;visible:!parent.emblem;color:"#81051225"}
    Signature {y:-34;scale:0.63;visible:!parent.emblem}
    Canvas {
        visible:parent.emblem;anchors.fill:parent
        onPaint:{
            let c=getContext("2d");c.reset()
            c.translate(128,38);c.scale(1.95,1.95)
            c.lineCap="round";c.lineJoin="round"
            let neon=c.createLinearGradient(-46,0,48,80)
            neon.addColorStop(0,"#93fff0");neon.addColorStop(0.5,"#45edff");neon.addColorStop(1,"#b18aff")
            c.strokeStyle=neon;c.lineWidth=6
            c.beginPath();c.moveTo(-49,87);c.lineTo(-2,5);c.lineTo(45,87);c.lineTo(23,80);c.lineTo(-2,36);c.lineTo(-24,74);c.lineTo(5,62);c.stroke()
        }
    }
}
