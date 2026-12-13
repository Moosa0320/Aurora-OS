import QtQuick
Item {
    width:640;height:258
    Canvas {
        x:0;y:-120;width:640;height:498
        onPaint:{
            let c=getContext("2d");c.reset();c.translate(0,120)
            let aura=c.createRadialGradient(320,104,0,320,104,220)
            aura.addColorStop(0,"#4538cbdc");aura.addColorStop(1,"transparent")
            c.fillStyle=aura;c.fillRect(0,-120,width,height)
            c.translate(320,7);c.lineJoin="round";c.lineCap="round"
            let neon=c.createLinearGradient(-46,0,48,80)
            neon.addColorStop(0,"#93fff0");neon.addColorStop(0.5,"#45edff");neon.addColorStop(1,"#b18aff")
            for(let i=8;i>=0;i--){
                c.strokeStyle=neon;c.globalAlpha=i?0.045:1;c.lineWidth=5+i*3
                c.beginPath();c.moveTo(-49,87);c.lineTo(-2,5);c.lineTo(45,87);c.lineTo(23,80);c.lineTo(-2,36);c.lineTo(-24,74);c.lineTo(5,62);c.stroke()
            }
        }
    }
    Repeater {
        model:15
        Text {
            x:parent.width/2-width/2+7+(index===14?0:Math.sin(index*Math.PI/7)*3)
            y:110+(index===14?0:Math.cos(index*Math.PI/7)*3)
            text:"AURORA OS";font.pixelSize:58;font.letterSpacing:13;font.weight:Font.DemiBold
            color:index===14?"#f1ffff":"#24f6ff";opacity:index===14?1:0.059
        }
    }
    Text {
        anchors.horizontalCenter:parent.horizontalCenter;y:205
        text:"Developers: Moosa, Fatima, Manahil"
        color:"#c5edff";font.pixelSize:19;font.letterSpacing:1.5
    }
}
