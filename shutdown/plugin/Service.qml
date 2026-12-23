import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import qs.Commons

// Plays the vortex over Omarchy's shutdown screen, on every monitor.
//
// Omarchy maps a layer named omarchy-shutdown when a shutdown or restart
// begins; that is the cue. The effect ends transparent, which leaves that screen
// for Plymouth to take over. A logind delay lock keeps the power on until the
// last frame; logind itself ends the wait after InhibitDelayMaxSec at most.
Item {
  id: root

  readonly property string current: Quickshell.env("HOME") + "/.local/state/omarchy/current/"
  readonly property bool wanted: themeName.text().trim().startsWith("colored-pencils")
  property url picture
  property string phase: "idle"      // idle, playing, done
  property bool leaving: false       // logind is waiting for this lock
  property bool released: false
  property bool previewing: false
  property real t: 0

  function begin() {
    if (phase !== "idle" || !wanted || Style.reduceMotion || preload.status !== Image.Ready) return
    t = 0
    phase = "playing"
    clock.restart()
    // Plays only if the theme's sounds are installed and switched on.
    Quickshell.execDetached(["bash", "-c", 'c="$HOME/.local/bin/colored-pencils-sounds"; [[ ! -x $c ]] || exec "$c" animation' + (previewing ? " preview" : "")])
  }

  function finish() {
    phase = "done"
    if (leaving) released = true
    if (previewing) previewEnd.restart()
  }

  function reset() {
    clock.stop()
    phase = "idle"
    leaving = released = previewing = false
  }

  Component.onCompleted: findPicture.running = true

  FileView {
    id: themeName
    path: root.current + "theme.name"
    watchChanges: true
    onFileChanged: { reload(); findPicture.running = true }
  }

  // Kept decoded, so the first frame is there as the shutdown screen fades in.
  Image {
    id: preload
    source: root.wanted ? root.picture : ""
    asynchronous: true
    mipmap: true
    visible: false
  }

  Process {
    id: findPicture
    command: ["readlink", "-f", root.current + "background"]
    stdout: StdioCollector { onStreamFinished: if (text.trim() && root.phase === "idle") root.picture = Util.fileUrl(text.trim()) }
  }

  Connections {
    target: Hyprland
    function onRawEvent(event) {
      if (event.name === "openlayer") {
        if (event.data === "omarchy-shutdown") root.begin()
        // The wallpaper may have changed since; the menu is the way to shut down.
        else if (event.data === "omarchy-menu") findPicture.running = true
      } else if (event.name === "closelayer" && event.data === "omarchy-shutdown") {
        root.reset()                 // the shutdown was called off
      }
    }
  }

  // Holds the lock and reports the shutdown. setpriv ends it with the shell, so
  // a crashed or restarted shell cannot leave a lock behind.
  Process {
    id: lock
    running: root.wanted && !Style.reduceMotion && !root.released
    command: ["setpriv", "--pdeathsig", "TERM", "systemd-inhibit", "--what=shutdown", "--mode=delay", "--who=Colored Pencils", "--why=Shutdown animation",
      "gdbus", "monitor", "--system", "--dest", "org.freedesktop.login1", "--object-path", "/org/freedesktop/login1"]
    stdout: SplitParser {
      onRead: line => {
        if (!line.includes("PrepareForShutdown ")) return
        if (line.includes("false")) return root.reset()
        root.leaving = true
        if (root.phase === "done") root.released = true
        else if (root.phase === "idle") {
          // Not through Omarchy's menu or command: ask for its screen first.
          Quickshell.execDetached(["omarchy-shell", "shell", "showShutdownCover"])
          noCover.restart()
        }
      }
    }
    onExited: if (root.wanted && !root.released) relock.restart()
  }
  Timer { id: relock; interval: 5000; onTriggered: lock.running = Qt.binding(() => root.wanted && !Style.reduceMotion && !root.released) }
  Timer { id: noCover; interval: 1000; onTriggered: if (root.phase === "idle") root.released = true }
  // Whatever happens to the drawing, never hold the power for longer.
  Timer { interval: 5000; running: root.leaving; onTriggered: root.released = true }

  NumberAnimation {
    id: clock
    target: root
    property: "t"
    from: 0
    to: 2.95
    duration: 2950
    onFinished: root.finish()
  }

  Timer {
    id: previewEnd
    interval: 700
    onTriggered: Quickshell.execDetached(["omarchy-shell", "shell", "hideShutdownCover"])
  }

  IpcHandler {
    target: "colored-pencils-shutdown"
    function preview(): string {
      if (!root.wanted) return "Switch to a Colored Pencils theme first."
      if (Style.reduceMotion) return "Animations are switched off."
      if (root.phase !== "idle") return "Already playing."
      root.previewing = true
      Quickshell.execDetached(["omarchy-shell", "shell", "showShutdownCover"])
      return "ok"
    }
    function status(): string {
      return JSON.stringify({ wanted: root.wanted, picture: String(root.picture), ready: preload.status === Image.Ready, phase: root.phase, lock: lock.running, t: root.t })
    }
  }

  Variants {
    model: root.phase === "playing" ? Quickshell.screens : []

    PanelWindow {
      required property var modelData
      screen: modelData
      color: "transparent"
      anchors { top: true; bottom: true; left: true; right: true }
      exclusionMode: ExclusionMode.Ignore
      WlrLayershell.layer: WlrLayer.Overlay
      WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
      WlrLayershell.namespace: "colored-pencils-shutdown"
      // Input stays with Omarchy's screen, which also hides the pointer.
      mask: Region {}

      Vortex {
        anchors.fill: parent
        picture: root.picture
        t: root.t
        opacity: Math.min(1, root.t / 0.05)
      }
    }
  }
}
