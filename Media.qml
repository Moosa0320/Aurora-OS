import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs
import QtQuick.Layouts
import QtMultimedia
ColumnLayout {
    property bool photo:false
    FileDialog {
        id:picker;nameFilters:["Media (*.jpg *.jpeg *.png *.bmp *.gif *.mp3 *.wav *.ogg *.mp4 *.webm)"]
        onAccepted:{
            player.stop()
            photo=/\.(png|jpg|jpeg|bmp|gif)$/i.test(selectedFile.toString())
            if(photo)image.source=selectedFile
            else {player.source=selectedFile;player.play()}
        }
    }
    MediaPlayer {
        id:player;audioOutput:AudioOutput {volume:volumeSlider.value}
        videoOutput:video
        onErrorOccurred:function(error,message){shell.notify(message)}
    }
    Item {
        Layout.fillWidth:true;Layout.fillHeight:true
        Label {anchors.centerIn:parent;visible:!photo&&!player.hasVideo;text:player.source.toString().split("/").pop()||"Open an image, song or video";font.pixelSize:20}
        Image {id:image;visible:photo;anchors.fill:parent;fillMode:Image.PreserveAspectFit}
        VideoOutput {id:video;visible:!photo&&player.hasVideo;anchors.fill:parent}
    }
    Slider {visible:!photo;Layout.fillWidth:true;to:player.duration;value:player.position;onMoved:player.position=value}
    RowLayout {
        Button {text:"Open file";onClicked:picker.open()}
        Button {visible:!photo;text:player.playbackState===MediaPlayer.PlayingState?"Pause":"Play";onClicked:player.playbackState===MediaPlayer.PlayingState?player.pause():player.play()}
        Label {text:"Volume";visible:!photo}
        Slider {id:volumeSlider;visible:!photo;value:0.35}
    }
}

