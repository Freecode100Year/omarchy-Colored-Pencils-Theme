import QtQuick

// The effect itself: `picture` at `t` seconds. Transparent around the drawing.
Item {
  id: root
  property url picture
  property real t: 0
  readonly property bool ready: image.status === Image.Ready

  Image {
    id: image
    source: root.picture
    asynchronous: true
    mipmap: true
    visible: false
  }

  ShaderEffect {
    anchors.fill: parent
    visible: root.ready
    property var pic: image
    property real t: root.t
    property real aspect: width / Math.max(1, height)
    property real picAspect: image.implicitWidth / Math.max(1, image.implicitHeight)
    fragmentShader: Qt.resolvedUrl("vortex.frag.qsb")
  }
}
