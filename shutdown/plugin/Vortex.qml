import QtQuick

// The effect itself: `picture` at `t` seconds. Transparent around the drawing.
Item {
  id: root
  property url picture
  property real t: 0
  property real logoSize: 180        // Omarchy's logo on this screen
  readonly property bool ready: image.status === Image.Ready && field.status === Image.Ready

  Image {
    id: image
    source: root.picture
    asynchronous: true
    mipmap: true
    visible: false
  }

  Image {
    id: field
    source: Qt.resolvedUrl("logo.png")
    visible: false
  }

  ShaderEffect {
    anchors.fill: parent
    visible: root.ready
    property var pic: image
    property var logo: field
    property real t: root.t
    property real aspect: width / Math.max(1, height)
    property real picAspect: image.implicitWidth / Math.max(1, image.implicitHeight)
    property real logoHalf: root.logoSize / Math.max(1, height)
    fragmentShader: Qt.resolvedUrl("vortex.frag.qsb")
  }
}
