// Colored Pencils screensaver for Omarchy.
//
// A Quickshell overlay that shows the "Cyberpunk ion anti-gravity drone"
// lock-screen artwork with a live clock, date, battery, Wi-Fi, weather and
// now-playing card, drawn the way the artwork draws them: colored-pencil
// clock digits, Kalam handwriting and the artwork's own pencil icons. It keeps its own idle timer (IdleMonitor), honours
// idle inhibitors (video playback) and Omarchy's screensaver-off toggle, and
// disappears on any input. It never handles passwords: Omarchy's lock screen
// still locks the session on its own timer and draws above this overlay.
//
// Run:      qs -p shell.qml
// Preview:  CP_SCREENSAVER_PREVIEW=1 qs -p shell.qml   (any input quits)

import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Mpris
import QtQuick

ShellRoot {
  id: root

  readonly property string home: Quickshell.env("HOME")
  readonly property bool preview: Quickshell.env("CP_SCREENSAVER_PREVIEW") === "1"
  readonly property string configPath: home + "/.config/colored-pencils-screensaver/config.json"
  readonly property string toggleOffPath: home + "/.local/state/omarchy/toggles/screensaver-off"

  // Testing overrides: CP_SCREENSAVER_TIMEOUT=<seconds>, CP_SCREENSAVER_IGNORE_INHIBITORS=1
  readonly property int envTimeout: parseInt(Quickshell.env("CP_SCREENSAVER_TIMEOUT") || "0")
  property int timeoutSeconds: envTimeout > 0 ? envTimeout : 150
  property bool toggledOff: false
  readonly property bool active: preview || (idle.isIdle && !toggledOff)

  // ---- Fonts ---------------------------------------------------------------
  // Kalam is the artwork's handwriting; CJK text (song titles) falls back to
  // the system's Hei (Noto Sans CJK SC).
  FontLoader { id: kalam; source: Qt.resolvedUrl("fonts/Kalam-Regular.ttf") }
  readonly property string handFont: kalam.status === FontLoader.Ready ? kalam.name : "Noto Sans CJK SC"

  // ---- Colors sampled from the artwork ------------------------------------
  readonly property color dateInk: "#2b4096"
  readonly property color statusInk: "#2c4182"
  readonly property color titleInk: "#1a3575"
  readonly property color subtitleInk: "#2a4083"

  // ---- Config and toggle -----------------------------------------------------
  FileView {
    id: configFile
    path: root.configPath
    watchChanges: true
    onFileChanged: reload()
    onLoaded: {
      try {
        const cfg = JSON.parse(text())
        if (cfg.timeout > 0 && root.envTimeout <= 0) root.timeoutSeconds = cfg.timeout
      } catch (e) {}
    }
  }

  FileView {
    id: toggleFile
    path: root.toggleOffPath
    printErrors: false
    onLoaded: root.toggledOff = true
    onLoadFailed: root.toggledOff = false
  }

  IdleMonitor {
    id: idle
    enabled: !root.preview
    respectInhibitors: Quickshell.env("CP_SCREENSAVER_IGNORE_INHIBITORS") !== "1"
    timeout: root.timeoutSeconds
    onIsIdleChanged: console.log("idle:", isIdle, "timeout:", timeout, "toggledOff:", root.toggledOff)
  }

  // ---- Live data ---------------------------------------------------------------
  property date now: new Date()
  property string batteryPath: ""
  property int batteryLevel: -1
  property string wifiInterface: ""
  property bool wifiConnected: false
  property string weatherTemp: ""
  property string weatherCondition: ""

  readonly property var mprisPlayer: {
    const players = Mpris.players.values
    for (let i = 0; i < players.length; i++) if (players[i].isPlaying) return players[i]
    return players.length > 0 ? players[0] : null
  }
  // CP_SCREENSAVER_HIDE_MEDIA=1 keeps the card on "No Music" (for screenshots).
  readonly property bool hideMedia: Quickshell.env("CP_SCREENSAVER_HIDE_MEDIA") === "1"
  readonly property bool hasMusic: !hideMedia && mprisPlayer !== null && (mprisPlayer.trackTitle || "").length > 0

  Timer {
    // Clock every second; battery, Wi-Fi and the toggle every 15 s.
    interval: 1000
    running: true
    repeat: true
    triggeredOnStart: true
    property int ticks: 0
    onTriggered: {
      root.now = new Date()
      if (ticks % 15 === 0) {
        toggleFile.reload()
        if (root.batteryPath) batteryFile.reload()
        if (root.wifiInterface) wifiFile.reload()
      }
      ticks++
    }
  }

  Process {
    // Find the first battery and wireless interface once.
    running: true
    command: ["sh", "-c", "for b in /sys/class/power_supply/BAT*; do [ -e \"$b/capacity\" ] && echo \"bat $b/capacity\" && break; done; for n in /sys/class/net/wl*; do [ -e \"$n\" ] && echo \"net $(basename $n)\" && break; done"]
    stdout: SplitParser {
      onRead: line => {
        const [kind, value] = line.split(" ")
        if (kind === "bat") root.batteryPath = value
        if (kind === "net") root.wifiInterface = value
      }
    }
  }

  FileView {
    id: batteryFile
    path: root.batteryPath
    printErrors: false
    onLoaded: root.batteryLevel = parseInt(text().trim())
  }

  FileView {
    id: wifiFile
    path: root.wifiInterface ? "/sys/class/net/" + root.wifiInterface + "/operstate" : ""
    printErrors: false
    onLoaded: root.wifiConnected = text().trim() === "up"
  }

  Process {
    // Same source and location as Omarchy's own weather: wttr.in for the
    // place `omarchy-weather-location` reports, in metric units.
    id: weatherProcess
    command: ["sh", "-c", "p=$(omarchy-weather-location 2>/dev/null); q=$(jq -rn --arg p \"$p\" '$p|@uri'); r=$(curl -fsS --max-time 10 \"https://wttr.in/${q}?m&format=%t|%C\") && [ -n \"$r\" ] && mkdir -p \"$(dirname \"$0\")\" && printf '%s' \"$r\" | tee \"$0\"", root.weatherCachePath]
    stdout: StdioCollector {
      onStreamFinished: root.applyWeather(text)
    }
  }

  readonly property string weatherCachePath: home + "/.cache/colored-pencils-screensaver/weather"

  function applyWeather(raw) {
    const parts = (raw || "").trim().split("|")
    if (parts.length === 2 && parts[0].length > 0) {
      root.weatherTemp = parts[0].replace(/^\+/, "").replace(/^-0°/, "0°")
      root.weatherCondition = parts[1].trim()
    }
  }

  FileView {
    path: root.weatherCachePath
    printErrors: false
    onLoaded: root.applyWeather(text())
  }

  Timer {
    interval: 30 * 60 * 1000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: weatherProcess.running = true
  }

  // clear, cloud, rain, snow, storm or fog: picks the strokes added to the
  // artwork's cloud icon.
  readonly property string weatherKind: {
    const c = (root.weatherCondition || "").toLowerCase()
    if (c.includes("thunder")) return "storm"
    if (c.includes("snow") || c.includes("sleet") || c.includes("ice") || c.includes("blizzard")) return "snow"
    if (c.includes("rain") || c.includes("drizzle") || c.includes("shower")) return "rain"
    if (c.includes("fog") || c.includes("mist") || c.includes("haze")) return "fog"
    if (c.includes("sun") || c.includes("clear")) return "clear"
    return "cloud"
  }

  // ---- One overlay per screen ----------------------------------------------
  Variants {
    model: Quickshell.screens

    PanelWindow {
      id: win
      required property var modelData
      screen: modelData
      visible: root.active
      color: "#f3e2d8"
      exclusionMode: ExclusionMode.Ignore
      WlrLayershell.layer: WlrLayer.Overlay
      WlrLayershell.namespace: "colored-pencils-screensaver"
      WlrLayershell.keyboardFocus: root.active ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
      anchors { top: true; bottom: true; left: true; right: true }

      // The artwork is laid out in a 1672×1045 design space (the image's
      // own proportions); everything below is positioned in that space and
      // mapped onto the screen with the same cover-scaling as the image.
      readonly property real designW: 1672
      readonly property real designH: 1045
      readonly property real s: Math.max(width / designW, height / designH)
      readonly property real ox: (width - designW * s) / 2
      readonly property real oy: (height - designH * s) / 2
      function px(x) { return ox + x * s }
      function py(y) { return oy + y * s }

      Image {
        anchors.fill: parent
        source: Qt.resolvedUrl("background.jpg")
        fillMode: Image.PreserveAspectCrop
        asynchronous: false
        smooth: true
        mipmap: true
      }

      // Sprites are drawn in design units: icon sprites are cut from the
      // artwork at 1 px per unit, clock sprites are rendered at 2 px per unit.
      component Sprite: Image {
        property real scaleDown: 1
        property real cx: 0
        property real cy: 0
        x: win.px(cx) - width / 2
        y: win.py(cy) - height / 2
        width: sourceSize.width / scaleDown * win.s
        height: sourceSize.height / scaleDown * win.s
        smooth: true
        mipmap: true
      }

      // ---- Clock: colored-pencil digits (sprites from tools/render-clock.py)
      Item {
        id: clock
        // Advance of each sprite in design units, and the tracking between them.
        readonly property var advance: ({ "0": 101.87, "1": 67.96, "2": 100.37, "3": 99.77, "4": 100.37,
          "5": 99.48, "6": 103.81, "7": 84.99, "8": 102.91, "9": 104.4, "colon": 39.08 })
        readonly property real track: -6
        readonly property real digitHeight: 128
        readonly property real pad: 10
        readonly property string hhmm: Qt.formatTime(root.now, "hh:mm AP").split(" ")[0]
        readonly property string ampm: Qt.formatTime(root.now, "AP").toLowerCase().startsWith("p") ? "pm" : "am"
        readonly property var chars: hhmm.split("").map(c => c === ":" ? "colon" : c)
        function offset(i) {
          let w = 0
          for (let j = 0; j < i; j++) w += advance[chars[j]] + track
          return w
        }
        readonly property real digitsWidth: offset(chars.length) - track
        // Same spot as the artwork: digits centred on x 820, y 164.5.
        readonly property real originX: 820 - digitsWidth / 2
        readonly property real originY: 164.5 - digitHeight / 2

        Repeater {
          model: clock.chars
          Image {
            required property var modelData
            required property int index
            source: Qt.resolvedUrl("sprites/clock-" + modelData + ".png")
            x: win.px(clock.originX + clock.offset(index) - clock.pad)
            y: win.py(clock.originY - 8)
            width: sourceSize.width / 2 * win.s
            height: sourceSize.height / 2 * win.s
            smooth: true
            mipmap: true
          }
        }

        Image {
          source: Qt.resolvedUrl("sprites/clock-" + clock.ampm + ".png")
          x: win.px(clock.originX + clock.digitsWidth + 10 - clock.pad)
          y: win.py(clock.originY + clock.digitHeight - 4 - 50)
          width: sourceSize.width / 2 * win.s
          height: sourceSize.height / 2 * win.s
          smooth: true
          mipmap: true
        }
      }

      // ---- Date ---------------------------------------------------------------
      Text {
        x: win.px(833) - width / 2
        y: win.py(302) - height / 2
        text: Qt.locale("en_US").toString(root.now, "ddd, MMM d, yyyy")
        font.family: root.handFont
        font.pixelSize: Math.round(40 * win.s)
        color: root.dateInk
      }

      // ---- Status card: battery, Wi-Fi, weather -------------------------------
      // Battery: the artwork's frame, with its hatched fill stretched to the level.
      Sprite {
        id: battery
        source: Qt.resolvedUrl("sprites/battery-frame.png")
        cx: 1241
        cy: 78
        Image {
          source: Qt.resolvedUrl("sprites/battery-fill.png")
          x: 11 * win.s
          y: 10 * win.s
          height: 14 * win.s
          width: 29 * Math.max(0.04, Math.min(1, root.batteryLevel / 100)) * win.s
          visible: root.batteryLevel >= 0
          smooth: true
        }
      }
      Sprite {
        source: Qt.resolvedUrl("sprites/wifi.png")
        cx: 1238.5
        cy: 129
        opacity: root.wifiConnected ? 1 : 0.3
      }
      Item {
        id: weatherIcon
        x: win.px(1239.5) - width / 2
        y: win.py(180) - height / 2
        width: 53 * win.s
        height: 39 * win.s

        Image {
          anchors.fill: parent
          visible: root.weatherKind !== "clear"
          source: Qt.resolvedUrl("sprites/cloud.png")
          smooth: true
          mipmap: true
        }
        // Extra pencil strokes in the cloud's own line weight and ink.
        Canvas {
          id: weatherStrokes
          anchors.fill: parent
          property string kind: root.weatherKind
          onKindChanged: requestPaint()
          onWidthChanged: requestPaint()
          onPaint: {
            const g = getContext("2d")
            const u = width / 53
            g.reset()
            g.strokeStyle = "#2c4190"
            g.fillStyle = "#2c4190"
            g.lineCap = "round"
            g.lineWidth = 2.6 * u
            const line = (x0, y0, x1, y1) => { g.beginPath(); g.moveTo(x0 * u, y0 * u); g.lineTo(x1 * u, y1 * u); g.stroke() }
            if (kind === "clear") {
              g.beginPath(); g.arc(26.5 * u, 19.5 * u, 8.5 * u, 0, Math.PI * 2); g.stroke()
              for (let i = 0; i < 8; i++) {
                const a = i * Math.PI / 4
                line(26.5 + Math.cos(a) * 12.5, 19.5 + Math.sin(a) * 12.5, 26.5 + Math.cos(a) * 17, 19.5 + Math.sin(a) * 17)
              }
            } else if (kind === "rain") {
              line(17, 35, 14, 41); line(27, 35, 24, 41); line(37, 35, 34, 41)
            } else if (kind === "snow") {
              for (const x of [16, 27, 38]) { g.beginPath(); g.arc(x * u, 38 * u, 1.8 * u, 0, Math.PI * 2); g.fill() }
            } else if (kind === "storm") {
              g.beginPath(); g.moveTo(28 * u, 31 * u); g.lineTo(23 * u, 38 * u); g.lineTo(28 * u, 38 * u); g.lineTo(24 * u, 45 * u); g.stroke()
            } else if (kind === "fog") {
              line(10, 36, 44, 36); line(15, 41, 40, 41)
            }
          }
        }
      }

      Repeater {
        model: [
          { rowY: 78, label: root.batteryLevel >= 0 ? root.batteryLevel + "%" : "—" },
          { rowY: 129, label: root.wifiConnected ? "Connected" : "Disconnected" },
          { rowY: 180, label: root.weatherTemp ? root.weatherTemp + "  " + root.weatherCondition : "—" }
        ]
        Text {
          required property var modelData
          x: win.px(1273)
          y: win.py(modelData.rowY) - height / 2
          width: win.px(1440) - x
          elide: Text.ElideRight
          text: modelData.label
          font.family: root.handFont
          font.pixelSize: Math.round(24 * win.s)
          color: root.statusInk
        }
      }

      // ---- Now-playing card ---------------------------------------------------
      Sprite { source: Qt.resolvedUrl("sprites/note.png"); cx: 107.5; cy: 887 }
      Sprite { source: Qt.resolvedUrl("sprites/underline.png"); cx: 112.5; cy: 941 }

      Text {
        x: win.px(166)
        y: win.py(873) - height / 2
        width: win.px(452) - x
        elide: Text.ElideRight
        text: root.hasMusic ? root.mprisPlayer.trackTitle : "No Music"
        font.family: root.handFont
        font.pixelSize: Math.round(26 * win.s)
        color: root.titleInk
      }
      Text {
        x: win.px(165)
        y: win.py(911.5) - height / 2
        width: win.px(452) - x
        elide: Text.ElideRight
        text: root.hasMusic ? (root.mprisPlayer.trackArtist || root.mprisPlayer.identity || "") : "Enjoy the silence..."
        font.family: root.handFont
        font.pixelSize: Math.round(21 * win.s)
        color: root.subtitleInk
      }

      Sprite { source: Qt.resolvedUrl("sprites/prev.png"); cx: 196.5; cy: 950 }
      Sprite {
        visible: !(root.hasMusic && root.mprisPlayer.isPlaying)
        source: Qt.resolvedUrl("sprites/play.png")
        cx: 258.5
        cy: 954.5
      }
      Sprite {
        visible: root.hasMusic && root.mprisPlayer.isPlaying
        source: Qt.resolvedUrl("sprites/pause.png")
        scaleDown: 2
        cx: 258.5
        cy: 954.5
      }
      Sprite { source: Qt.resolvedUrl("sprites/next.png"); cx: 320.5; cy: 954.5 }

      // ---- Dismissal ----------------------------------------------------------
      // While idle, any input ends the idle state and hides the overlay by
      // itself. In preview mode input quits the program instead.
      MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.BlankCursor
        property point start: Qt.point(-1, -1)
        onPositionChanged: mouse => {
          if (start.x < 0) { start = Qt.point(mouse.x, mouse.y); return }
          if (root.preview && Math.abs(mouse.x - start.x) + Math.abs(mouse.y - start.y) > 24) Qt.quit()
        }
        onPressed: if (root.preview) Qt.quit()
      }
      Item {
        anchors.fill: parent
        focus: true
        Keys.onPressed: event => { if (root.preview) Qt.quit(); event.accepted = true }
      }
    }
  }
}
