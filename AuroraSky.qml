import QtQuick

Canvas {
    id: sky
    property int variant: 0
    onVariantChanged:requestPaint()
    onWidthChanged:requestPaint()
    onHeightChanged:requestPaint()
    onPaint:{
        let g=getContext("2d"),w=width,h=height
        g.reset()
        let bg=g.createLinearGradient(0,0,0,h)
        bg.addColorStop(0,"#03091e");bg.addColorStop(0.60,"#10193c");bg.addColorStop(1,"#387393")
        g.fillStyle=bg;g.fillRect(0,0,w,h)
        let seed=256
        function random(){seed=seed*16807%2147483647;return seed/2147483647}
        for(let i=0;i<680;i++){
            g.globalAlpha=random()*0.75;g.fillStyle="#d6ffff"
            let s=random()*1.6;g.fillRect(random()*w,random()*h*0.83,s,s)
        }
        let tones=[["#29ffe2","#8469ff"],["#a4ff78","#23bbff"],["#f58cc4","#935fff"]][variant]
        for(let j=0;j<2;j++){
            let tint=tones[j]
            for(let i=0;i<w;i+=2){
                let t=i/w, u=j?1-t:t
                let y=h*(0.16+0.56*u+0.095*Math.sin(7*u+1)+0.022*Math.sin(19*u)+0.008*Math.cos(31*u))
                let len=h*(0.27+0.09*Math.sin(12*t)+random()*0.12)
                let streak=g.createLinearGradient(0,y-len,0,y+h*0.12)
                streak.addColorStop(0,"transparent");streak.addColorStop(0.59,tint)
                streak.addColorStop(0.74,tint);streak.addColorStop(1,"transparent")
                g.fillStyle=streak
                g.globalAlpha=(0.13+random()*0.2)*Math.pow(1-u,1.3)
                g.beginPath();g.moveTo(i,y+h*0.12);g.lineTo(i+4,y+h*0.12)
                g.lineTo(i+4+(t-0.5)*w*0.27,y-len);g.lineTo(i+(t-0.5)*w*0.27,y-len);g.fill()
            }
            for(let k=0;k<65;k++){
                g.strokeStyle=tint;g.globalAlpha=0.012;g.beginPath()
                for(let i=0;i<=140;i++){
                    let u=i/140
                    let y=0.16+0.56*u+0.095*Math.sin(7*u+1)+0.022*Math.sin(19*u)+0.008*Math.cos(31*u)
                    g.lineTo((j?1-u:u)*w,(y+(k-25)*0.0018)*h)
                }
                g.stroke()
            }
        }
        g.globalAlpha=1
        for(let layer=0;layer<4;layer++){
            g.beginPath();g.moveTo(0,h)
            for(let i=0;i<=w+3;i+=3){
                let t=i/w
                let y=0.83+layer*0.05-0.2*Math.abs(0.5-t)+0.035*Math.sin(19*t+layer*2)+0.018*Math.sin(53*t+layer)+random()*0.011
                g.lineTo(i,h*y)
            }
            g.lineTo(w,h);g.closePath();g.fillStyle=["#253e62","#172b4b","#0c1b36","#071127"][layer];g.fill()
        }
    }
}
