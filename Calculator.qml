import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
ColumnLayout {
    property string display:"0"
    property real operand:0
    property string op:""
    property bool fresh:true
    function selfTest(){
        for(let k of ["2","+","3","="])press(k)
        let ok=display==="5";press("C");return ok
    }
    function show(value){
        display=isFinite(value)?String(Number(value.toPrecision(12))):"Error";fresh=true
    }
    function press(k){
        if(k==="C"){display="0";fresh=true;op="";return}
        if("0123456789.".includes(k)){
            if(fresh||display==="Error"){display="0";fresh=false}
            if(k==="."&&display.includes("."))return
            if(display.length<16)display=(display==="0"&&k!=="."?"":display)+k
            return
        }
        let v=Number(display)
        if(k==="√")show(Math.sqrt(v))
        else if(k==="±")show(-v)
        else if(k==="x²")show(v*v)
        else if(k==="sin")show(Math.sin(v))
        else if(k==="cos")show(Math.cos(v))
        else if(k==="ln")show(Math.log(v))
        else if(k==="π")show(Math.PI)
        else {
            if(op&&!fresh)show(op==="+"?operand+v:op==="−"?operand-v:op==="×"?operand*v:operand/v)
            operand=Number(display);op=k==="="?"":k;fresh=true
        }
    }
    Label {text:op+"  "+display;font.pixelSize:27;Layout.alignment:Qt.AlignRight}
    GridLayout {columns:4;Layout.fillWidth:true;Layout.fillHeight:true
        Repeater {model:["sin","cos","ln","π","C","√","x²","÷","7","8","9","×","4","5","6","−","1","2","3","+","±","0",".","="]
            Button {text:modelData;Layout.fillWidth:true;Layout.fillHeight:true;highlighted:modelData==="=";onClicked:press(text)}}
    }
}

