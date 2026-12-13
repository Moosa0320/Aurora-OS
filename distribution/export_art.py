"""Render original QML boot assets with Qt's software renderer."""
import os,sys
from pathlib import Path
here=Path(__file__).resolve().parent
sys.path.insert(0,str(here.parent/'.preview'))
os.environ["QT_QUICK_BACKEND"]="software"
if os.name!='nt':os.environ['QT_QPA_PLATFORM']='offscreen'
from PySide6.QtQuick import QQuickView
from PySide6.QtGui import QGuiApplication,QImage
from PySide6.QtCore import QUrl,QTimer
app=QGuiApplication([])
view=QQuickView()
view.setResizeMode(QQuickView.SizeRootObjectToView)
view.setSource(QUrl.fromLocalFile(str(here/'BootArt.qml')))
if not view.rootObject():sys.exit(1)
view.setPosition(-3000,-3000)
view.show()
def frame(name):
    image=view.grabWindow().convertToFormat(QImage.Format_RGB888)
    if not image.save(str(here/name)): app.exit(1)
def mark():
    frame('mark.png')
    app.quit()
def splash():
    frame('bios.png')
    view.rootObject().setProperty("emblem",True)
    view.resize(256,256)
    QTimer.singleShot(350,mark)
QTimer.singleShot(500,splash)
sys.exit(app.exec())
