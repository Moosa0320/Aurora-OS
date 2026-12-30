import QtQuick
Canvas {
    property int kind:0
    width:34;height:width
    onKindChanged:requestPaint()
    onPaint:{
        let c=getContext("2d")
        c.reset();c.scale(width/40,height/40)
        let tone=["#61edff","#71ffd1","#82baff","#ccafff","#a1ffec","#ffacdc","#9acaff","#ffbc85","#cb9bff","#93f4bb","#9ce2ff","#ffd180","#88ffff"][kind]
        let brush=c.createLinearGradient(0,0,40,40)
        brush.addColorStop(0,tone);brush.addColorStop(1,"#545bde")
        c.lineJoin="round";c.lineCap="round"
        function path(p,fill){
            c.beginPath();c.moveTo(p[0],p[1])
            for(let n=2;n<p.length;n+=2)c.lineTo(p[n],p[n+1])
            if(fill){c.closePath();c.fill()}else c.stroke()
        }
        function circle(x,y,r,fill){
            c.beginPath();c.arc(x,y,r,0,2*Math.PI);if(fill)c.fill();else c.stroke()
        }
        function outline(){
            switch(kind){
            case 0:path([6,30,6,10,15,10,19,14,33,14,33,19]);path([6,30,11,19,35,19,30,30,6,30]);break
            case 1:path([7,12,16,20,7,28]);path([19,28,32,28]);break
            case 2:path([5,21,12,21,16,10,22,30,26,17,29,21,35,21]);break
            case 3:path([9,31,11,24,27,8,32,13,16,29,9,31]);path([23,12,28,17]);path([22,31,32,31]);break
            case 4:path([20,5,33,13,33,27,20,35,7,27,7,13,20,5]);path([7,13,20,21,33,13]);path([20,21,20,35]);break
            case 5:circle(20,9,4);circle(9,29,4);circle(31,29,4);path([20,13,20,19,9,19,9,25]);path([20,19,31,19,31,25]);break
            case 6:path([9,6,31,6,31,34,9,34,9,6]);path([14,13,26,13]);for(let x of [15,20,25])for(let y of [21,27])circle(x,y,1,true);break
            case 7:path([7,32,11,20,21,16,25,20,21,29,7,32]);path([7,32,15,24]);path([21,16,29,7,34,12,25,20]);break
            case 8:circle(20,20,14);path([17,13,27,20,17,27],true);break
            case 9:path([5,28,9,13,14,11,26,11,31,13,35,28,31,30,25,24,15,24,9,30,5,28]);path([11,18,17,18]);path([14,15,14,21]);circle(25,19,1,true);circle(29,16,1,true);break
            case 12:path([20,4,24,16,36,20,24,24,20,36,16,24,4,20,16,16,20,4]);break
            case 11:path([20,5,33,10,32,22,27,30,20,35,13,30,8,22,7,10,20,5]);path([14,20,18,24,26,15]);break
            case 10:circle(20,20,6);for(let i=0;i<6;i++){path([15,9,17,5,23,5,25,9,27,10,29.5,10.2]);c.translate(20,20);c.rotate(Math.PI/3);c.translate(-20,-20)}break
            }
        }
        c.strokeStyle=brush;c.fillStyle=brush;c.lineWidth=5;c.globalAlpha=0.22;outline()
        c.globalAlpha=1;c.lineWidth=2.35;c.strokeStyle=tone;c.fillStyle=tone;outline()
    }
}
