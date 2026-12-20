// Colored Pencils screensaver for Omarchy.
//
// A Quickshell overlay that shows the "Cyberpunk ion anti-gravity drone"
// lock-screen artwork with a live clock, date, battery, Wi-Fi, weather and
// now-playing card. It keeps its own idle timer (IdleMonitor), honours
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
import QtQuick.Effects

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

  // ---- Fonts (Hei / sans-serif for all text, Nerd Font for icons) --------
  readonly property string textFont: "Noto Sans CJK SC"
  readonly property string iconFont: "JetBrainsMono Nerd Font"

  // ---- Colors sampled from the artwork ------------------------------------
  readonly property color clockTop: "#05a0f7"
  readonly property color clockMid: "#1f55cc"
  readonly property color clockBottom: "#d038d6"
  readonly property color clockOutline: "#143891"
  readonly property color dateInk: "#2b4096"
  readonly property color statusInk: "#2c4182"
  readonly property color statusIcon: "#2f4aa6"
  readonly property color titleInk: "#1a3575"
  readonly property color subtitleInk: "#2a4083"
  readonly property color controlInk: "#1567c8"
  readonly property color playInk: "#7642c0"
  readonly property color noteInk: "#4453ae"
  readonly property color noteUnderline: "#b597cc"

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

  function weatherGlyph(condition) {
    const c = (condition || "").toLowerCase()
    if (c.includes("thunder")) return "󰖓"
    if (c.includes("snow") || c.includes("sleet") || c.includes("ice")) return "󰖘"
    if (c.includes("rain") || c.includes("drizzle") || c.includes("shower")) return "󰖗"
    if (c.includes("fog") || c.includes("mist") || c.includes("haze")) return "󰖑"
    if (c.includes("partly")) return "󰖕"
    if (c.includes("sun") || c.includes("clear")) return "󰖙"
    return "󰖐"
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

      // ---- Clock: gradient-filled Hei digits with a navy outline ----------
      Item {
        id: clock
        readonly property string hhmm: Qt.formatTime(root.now, "hh:mm AP").split(" ")[0]
        readonly property string ampm: Qt.formatTime(root.now, "AP").toUpperCase()
        x: win.px(860) - width / 2
        y: win.py(162) - digits.ascentCap / 2 - digits.capTop
        width: digits.width + ampmText.anchors.leftMargin + ampmText.width
        height: digits.height

        Item {
          id: digits
          width: digitsText.width
          height: digitsText.height
          readonly property real capTop: digitsMetrics.tightBoundingRect.y + digitsText.baselineOffset
          readonly property real ascentCap: digitsMetrics.tightBoundingRect.height

          TextMetrics {
            id: digitsMetrics
            font: digitsText.font
            text: "0123456789"
          }

          Text {
            id: digitsText
            text: clock.hhmm
            font.family: root.textFont
            font.weight: Font.Black
            font.italic: true
            font.pixelSize: Math.round(166 * win.s)
            font.letterSpacing: 0
            color: "white"
            visible: false
            layer.enabled: true
          }

          Rectangle {
            id: clockGradient
            anchors.fill: digitsText
            visible: false
            layer.enabled: true
            gradient: Gradient {
              GradientStop { position: 0.18; color: root.clockTop }
              GradientStop { position: 0.52; color: root.clockMid }
              GradientStop { position: 0.86; color: root.clockBottom }
            }
          }

          MultiEffect {
            anchors.fill: digitsText
            source: clockGradient
            maskEnabled: true
            maskSource: digitsText
            maskThresholdMin: 0.4
            maskSpreadAtMin: 0.2
          }

          Text {
            anchors.fill: digitsText
            text: digitsText.text
            font: digitsText.font
            color: "transparent"
            style: Text.Outline
            styleColor: root.clockOutline
          }
        }

        Text {
          id: ampmText
          x: digits.width + anchors.leftMargin
          y: digitsText.baselineOffset - baselineOffset
          anchors.leftMargin: Math.round(2 * win.s)
          text: clock.ampm
          font.family: root.textFont
          font.weight: Font.Bold
          font.italic: true
          font.pixelSize: Math.round(52 * win.s)
          color: root.clockMid
          style: Text.Outline
          styleColor: root.clockOutline
        }
      }

      // ---- Date ---------------------------------------------------------------
      Text {
        x: win.px(838) - width / 2
        y: win.py(290) - height / 2
        text: Qt.locale("en_US").toString(root.now, "ddd, MMM d, yyyy")
        font.family: root.textFont
        font.weight: Font.Medium
        font.italic: true
        font.pixelSize: Math.round(38 * win.s)
        color: root.dateInk
      }

      // ---- Status card: battery, Wi-Fi, weather -------------------------------
      Repeater {
        model: [
          { rowY: 78, battery: true, glyph: "",
            label: root.batteryLevel >= 0 ? root.batteryLevel + "%" : "—" },
          { rowY: 129, battery: false, glyph: root.wifiConnected ? "󰖩" : "󰖪",
            label: root.wifiConnected ? "Connected" : "Disconnected" },
          { rowY: 180, battery: false, glyph: root.weatherGlyph(root.weatherCondition),
            label: root.weatherTemp ? root.weatherTemp + "  " + root.weatherCondition : "—" }
        ]

        Item {
          id: row
          required property var modelData
          x: win.px(1222)
          y: win.py(modelData.rowY) - height / 2
          width: win.px(1440) - x
          height: Math.round(30 * win.s)

          Text {
            visible: !row.modelData.battery
            anchors.verticalCenter: parent.verticalCenter
            width: Math.round(40 * win.s)
            horizontalAlignment: Text.AlignHCenter
            text: row.modelData.glyph
            font.family: root.iconFont
            font.pixelSize: Math.round(30 * win.s)
            color: root.statusIcon
          }

          // Battery drawn as an outline with a fill, like the artwork's icon.
          Item {
            visible: row.modelData.battery
            anchors.verticalCenter: parent.verticalCenter
            width: Math.round(40 * win.s)
            height: Math.round(19 * win.s)
            Rectangle {
              id: cell
              width: parent.width - Math.round(4 * win.s)
              height: parent.height
              radius: Math.round(2 * win.s)
              color: "transparent"
              border.color: root.statusIcon
              border.width: Math.max(1, Math.round(2.4 * win.s))
              Rectangle {
                x: Math.round(4 * win.s)
                y: Math.round(4 * win.s)
                height: parent.height - Math.round(8 * win.s)
                width: Math.max(0, (parent.width - Math.round(8 * win.s)) * Math.max(0, Math.min(100, root.batteryLevel)) / 100)
                color: root.statusIcon
              }
            }
            Rectangle {
              anchors.left: cell.right
              anchors.verticalCenter: cell.verticalCenter
              width: Math.round(4 * win.s)
              height: Math.round(8 * win.s)
              color: root.statusIcon
            }
          }

          Text {
            x: win.px(1273) - row.x
            anchors.verticalCenter: parent.verticalCenter
            text: row.modelData.label
            font.family: root.textFont
            font.weight: Font.Medium
            font.pixelSize: Math.round(23 * win.s)
            color: root.statusInk
          }
        }
      }

      // ---- Now-playing card ---------------------------------------------------
      Text {
        // Beamed notes with the artwork's soft violet underline.
        x: win.px(110) - width / 2
        y: win.py(890) - height / 2
        text: "󰝚"
        font.family: root.iconFont
        font.pixelSize: Math.round(54 * win.s)
        color: root.noteInk
      }
      Rectangle {
        x: win.px(86)
        y: win.py(940)
        width: Math.round(54 * win.s)
        height: Math.max(2, Math.round(4 * win.s))
        radius: height / 2
        color: root.noteUnderline
      }

      Text {
        x: win.px(165)
        y: win.py(875) - height / 2
        width: win.px(452) - x
        elide: Text.ElideRight
        text: root.hasMusic ? root.mprisPlayer.trackTitle : "No Music"
        font.family: root.textFont
        font.weight: Font.Medium
        font.pixelSize: Math.round(27 * win.s)
        color: root.titleInk
      }
      Text {
        x: win.px(165)
        y: win.py(911) - height / 2
        width: win.px(452) - x
        elide: Text.ElideRight
        text: root.hasMusic ? (root.mprisPlayer.trackArtist || root.mprisPlayer.identity || "") : "Enjoy the silence..."
        font.family: root.textFont
        font.pixelSize: Math.round(21 * win.s)
        color: root.subtitleInk
      }

      Row {
        x: win.px(196) - Math.round(14 * win.s)
        y: win.py(954) - height / 2
        spacing: Math.round(34 * win.s)
        Repeater {
          model: [
            { glyph: "󰒮", ink: root.controlInk },
            { glyph: root.hasMusic && root.mprisPlayer.isPlaying ? "󰏤" : "󰐊", ink: root.playInk },
            { glyph: "󰒭", ink: root.controlInk }
          ]
          Text {
            required property var modelData
            width: Math.round(29 * win.s)
            horizontalAlignment: Text.AlignHCenter
            text: modelData.glyph
            font.family: root.iconFont
            font.pixelSize: Math.round(28 * win.s)
            color: modelData.ink
          }
        }
      }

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
