// Colored Pencils screensaver for Omarchy.
//
// A Quickshell overlay that shows the "Cyberpunk ion anti-gravity drone"
// lock-screen artwork with a live clock, date, battery, Wi-Fi, weather and
// now-playing card, drawn the way the artwork draws them: colored-pencil
// clock digits, Kalam handwriting and the artwork's own pencil icons. It keeps
// its own idle timer (IdleMonitor), honours idle inhibitors (video playback,
// apps that ask Omarchy to keep the screen on), Omarchy's stay-awake mode and
// its screensaver-off toggle, and disappears on input. It never
// handles passwords: Omarchy's lock screen still locks the session on its own
// timer and draws above this overlay.
//
// While music plays, the first input does not dismiss it straight away: the
// pointer appears and the previous / play-pause / next pencil icons work.
// A key, a click anywhere else, or a few quiet seconds bring the desktop back.
//
// Settings live in ~/.config/colored-pencils-screensaver/config.json and are
// picked up live; `colored-pencils-screensaver set <key> <value>` edits them.
//
// Run:      qs -p shell.qml
// Preview:  CP_SCREENSAVER_PREVIEW=1 qs -p shell.qml   (a key or a click quits)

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
  // Omarchy's stay-awake mode (`omarchy toggle idle`).
  readonly property string stayAwakePath: home + "/.local/state/omarchy/indicators/stay-awake"
  property bool stayAwake: false

  // Testing overrides: CP_SCREENSAVER_TIMEOUT=<seconds>, CP_SCREENSAVER_IGNORE_INHIBITORS=1
  readonly property int envTimeout: parseInt(Quickshell.env("CP_SCREENSAVER_TIMEOUT") || "0")
  property int timeoutSeconds: envTimeout > 0 ? envTimeout : 150
  property bool toggledOff: false

  // Settings (config.json); every key is optional.
  property bool clock24h: false
  property bool showDate: true
  property bool showBattery: true
  property bool showNetwork: true
  property bool weatherEnabled: true
  property string weatherLocation: ""
  property bool weatherImperial: false
  property int weatherRefreshMinutes: 30
  property bool showMedia: true
  property bool mediaControls: true
  property int wakeSeconds: 6

  // `showing`: the overlay is up because the session went idle. `awake`: input
  // arrived while music was playing, so it stays up for the media controls.
  property bool showing: false
  property bool awake: false
  readonly property bool active: preview || awake || showing
  readonly property bool controlsLive: mediaControls && showMedia && hasMusic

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
        const bool = (v, d) => typeof v === "boolean" ? v : d
        if (cfg.timeout > 0 && root.envTimeout <= 0) root.timeoutSeconds = cfg.timeout
        root.clock24h = cfg.clock === "24h"
        root.showDate = bool(cfg.showDate, true)
        root.showBattery = bool(cfg.showBattery, true)
        root.showNetwork = bool(cfg.showNetwork, true)
        root.weatherEnabled = bool(cfg.weather, true)
        root.weatherLocation = typeof cfg.weatherLocation === "string" ? cfg.weatherLocation : ""
        root.weatherImperial = cfg.weatherUnits === "imperial"
        root.weatherRefreshMinutes = cfg.weatherRefreshMinutes >= 10 ? cfg.weatherRefreshMinutes : 30
        root.showMedia = bool(cfg.showMedia, true)
        root.mediaControls = bool(cfg.mediaControls, true)
        root.wakeSeconds = cfg.wakeSeconds >= 2 ? cfg.wakeSeconds : 6
      } catch (e) {
        console.warn("config.json is not valid JSON, keeping the previous settings:", e)
      }
      root.refreshWeather()
    }
  }

  FileView {
    id: toggleFile
    path: root.toggleOffPath
    printErrors: false
    onLoaded: root.toggledOff = true
    onLoadFailed: root.toggledOff = false
  }

  FileView {
    path: root.stayAwakePath
    printErrors: false
    watchChanges: true
    onFileChanged: reload()
    onLoaded: root.stayAwake = true
    onLoadFailed: root.stayAwake = false
  }

  // Apps that keep the screen on through org.freedesktop.ScreenSaver (a
  // browser playing video, a presentation) tell Omarchy's idle service, not
  // the compositor, so ask it before appearing. Without Omarchy's shell the
  // answer is empty and only the stay-awake file counts.
  Process {
    id: idleCheck
    command: ["sh", "-c", "omarchy-shell idle status 2>/dev/null"]
    stdout: StdioCollector {
      onStreamFinished: {
        let held = root.stayAwake
        try {
          const st = JSON.parse(text)
          held = held || st.stayAwake === true || (st.appInhibitors || []).length > 0
        } catch (e) {}
        if (held) console.log("idle, but Omarchy is keeping the screen awake")
        root.showing = idle.isIdle && !root.toggledOff && !held
      }
    }
  }

  IdleMonitor {
    id: idle
    enabled: !root.preview
    respectInhibitors: Quickshell.env("CP_SCREENSAVER_IGNORE_INHIBITORS") !== "1"
    timeout: root.timeoutSeconds
    onIsIdleChanged: {
      console.log("idle:", isIdle, "timeout:", timeout, "toggledOff:", root.toggledOff)
      if (isIdle) {
        if (!root.toggledOff && !root.stayAwake) idleCheck.running = true
      } else {
        idleCheck.running = false
        if (root.showing && root.controlsLive) root.wake()
        root.showing = false
      }
    }
  }

  function wake() {
    root.awake = true
    wakeTimer.restart()
  }
  function dismiss() {
    root.awake = false
    if (root.preview) Qt.quit()
  }
  Timer {
    id: wakeTimer
    interval: root.wakeSeconds * 1000
    onTriggered: root.dismiss()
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

  // ---- Weather -------------------------------------------------------------
  // Same source as Omarchy's own weather: wttr.in, for the place
  // `omarchy-weather-location` reports unless config.json names one. Only
  // curl is needed. The last good answer is cached, so a cold start offline
  // still shows it (marked as old); without curl, or with "weather": false,
  // the row is hidden and nothing is ever requested.
  readonly property string weatherCachePath: home + "/.cache/colored-pencils-screensaver/weather.json"
  // "ok", "stale" (cached, refresh failed or old), "offline" (failed, no cache),
  // "unavailable" (no curl), "off" (disabled)
  property string weatherState: "offline"
  property real weatherTime: 0
  property bool curlMissing: false

  function applyWeather(temp, condition, time) {
    root.weatherTemp = temp.replace(/^\+/, "").replace(/^-0°/, "0°")
    root.weatherCondition = condition.trim()
    root.weatherTime = time
  }

  function refreshWeather() {
    if (!root.weatherEnabled) { root.weatherState = "off"; return }
    if (root.curlMissing) { root.weatherState = "unavailable"; return }
    if (!weatherProcess.running) weatherProcess.running = true
  }

  FileView {
    path: root.weatherCachePath
    printErrors: false
    onLoaded: {
      try {
        const c = JSON.parse(text())
        if (c.temp && root.weatherTime === 0) {
          root.applyWeather(c.temp, c.condition || "", c.time || 0)
          if (root.weatherState === "offline") root.weatherState = "stale"
        }
      } catch (e) {}
    }
  }

  Process {
    id: weatherProcess
    // Prints "missing", "failed", or "<temp>|<condition>".
    command: ["sh", "-c",
      'command -v curl >/dev/null || { echo missing; exit 0; }\n' +
      'loc="$1"; [ -n "$loc" ] || loc=$(omarchy-weather-location 2>/dev/null)\n' +
      'loc=$(printf %s "$loc" | od -An -tx1 -v | tr -d " \\n" | sed "s/../%&/g")\n' +
      'r=$(curl -fsS --max-time 10 -G --data-urlencode "format=%t|%C" "https://wttr.in/${loc}?$2" 2>/dev/null) && [ -n "$r" ] && case "$r" in *"|"*) printf "%s\\n" "$r"; exit 0;; esac\n' +
      'echo failed',
      "weather", root.weatherLocation, root.weatherImperial ? "u" : "m"]
    stdout: StdioCollector {
      onStreamFinished: {
        const out = text.trim()
        if (out === "missing") {
          root.curlMissing = true
          root.weatherState = "unavailable"
        } else if (out.includes("|") && !out.startsWith("failed")) {
          const [temp, condition] = out.split("|")
          const now = Date.now()
          root.applyWeather(temp, condition, now)
          root.weatherState = "ok"
          cacheWriter.command = ["sh", "-c", 'mkdir -p "$(dirname "$1")" && printf %s "$2" >"$1"', "cache",
            root.weatherCachePath, JSON.stringify({ temp: root.weatherTemp, condition: root.weatherCondition, time: now })]
          cacheWriter.running = true
        } else {
          root.weatherState = root.weatherTemp ? "stale" : "offline"
        }
      }
    }
  }
  Process { id: cacheWriter }

  Timer {
    interval: root.weatherRefreshMinutes * 60 * 1000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: root.refreshWeather()
  }
  // A good answer older than two refreshes counts as old.
  Timer {
    interval: 60 * 1000
    running: root.weatherState === "ok"
    repeat: true
    onTriggered: if (Date.now() - root.weatherTime > 2 * root.weatherRefreshMinutes * 60 * 1000) root.weatherState = "stale"
  }
  readonly property bool weatherVisible: weatherEnabled && weatherState !== "unavailable" && weatherState !== "off"
  readonly property string weatherLabel: {
    if (weatherState === "offline") return "Weather offline"
    if (!weatherTemp) return "—"
    return weatherTemp + "  " + shortCondition(weatherCondition)
  }
  // wttr.in says "Moderate or heavy rain shower" or "Patchy rain nearby";
  // the card has room for the weather itself: "Rain shower", "Rain".
  function shortCondition(c) {
    let t = (c || "").trim()
    let prev = ""
    while (t !== prev) {
      prev = t
      t = t.replace(/^(patchy|moderate or heavy|moderate|heavy|light|torrential|occasional|isolated)\s+/i, "")
           .replace(/\s+(in nearby|nearby|possible|at times|in area|in area with thunder)$/i, "")
    }
    return t ? t.charAt(0).toUpperCase() + t.slice(1) : c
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
        readonly property string hhmm: root.clock24h ? Qt.formatTime(root.now, "HH:mm") : Qt.formatTime(root.now, "hh:mm AP").split(" ")[0]
        readonly property string ampm: Qt.formatTime(root.now, "AP").toLowerCase().startsWith("p") ? "pm" : "am"
        readonly property var chars: hhmm.split("").map(c => c === ":" ? "colon" : c)
        function offset(i) {
          let w = 0
          for (let j = 0; j < i; j++) w += advance[chars[j]] + track
          return w
        }
        readonly property real digitsWidth: offset(chars.length) - track
        // Same spot as the artwork: digits centred on x 820, y 164.5 (with
        // the am/pm mark; a 24-hour clock is centred on the date instead).
        readonly property real originX: (root.clock24h ? 833 : 820) - digitsWidth / 2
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
          visible: !root.clock24h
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
        visible: root.showDate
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
        visible: root.showBattery && root.batteryPath !== ""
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
        visible: root.showNetwork
        cx: 1238.5
        cy: 129
        opacity: root.wifiConnected ? 1 : 0.3
      }
      Item {
        id: weatherIcon
        visible: root.weatherVisible
        opacity: root.weatherState === "ok" ? 1 : 0.45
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
          { rowY: 78, show: root.showBattery && root.batteryPath !== "", dim: false, label: root.batteryLevel >= 0 ? root.batteryLevel + "%" : "—" },
          { rowY: 129, show: root.showNetwork, dim: false, label: root.wifiInterface === "" ? "No Wi-Fi" : root.wifiConnected ? "Connected" : "Disconnected" },
          { rowY: 180, show: root.weatherVisible, dim: root.weatherState !== "ok", label: root.weatherLabel }
        ]
        Text {
          required property var modelData
          visible: modelData.show
          opacity: modelData.dim ? 0.6 : 1
          x: win.px(1273)
          y: win.py(modelData.rowY) - height / 2
          // The card's drawn border is at about x 1411: a long weather
          // condition shrinks to fit inside it before it is elided.
          width: win.px(1400) - x
          elide: Text.ElideRight
          fontSizeMode: Text.HorizontalFit
          minimumPixelSize: Math.round(17 * win.s)
          text: modelData.label
          font.family: root.handFont
          font.pixelSize: Math.round(24 * win.s)
          color: root.statusInk
        }
      }

      // ---- Now-playing card ---------------------------------------------------
      Item {
        anchors.fill: parent
        visible: root.showMedia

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

        MediaButton {
          source: Qt.resolvedUrl("sprites/prev.png"); cx: 196.5; cy: 950
          enabledHere: root.hasMusic && root.mprisPlayer.canGoPrevious
          onActivated: root.mprisPlayer.previous()
        }
        MediaButton {
          readonly property bool playing: root.hasMusic && root.mprisPlayer.isPlaying
          source: Qt.resolvedUrl(playing ? "sprites/pause.png" : "sprites/play.png")
          scaleDown: playing ? 2 : 1
          cx: 258.5; cy: 954.5
          enabledHere: root.hasMusic && root.mprisPlayer.canTogglePlaying
          onActivated: root.mprisPlayer.togglePlaying()
        }
        MediaButton {
          source: Qt.resolvedUrl("sprites/next.png"); cx: 320.5; cy: 954.5
          enabledHere: root.hasMusic && root.mprisPlayer.canGoNext
          onActivated: root.mprisPlayer.next()
        }
      }

      // A pencil icon that works as a button once the overlay is awake.
      component MediaButton: Sprite {
        id: button
        property bool enabledHere: false
        signal activated()
        readonly property bool live: (root.awake || root.preview) && root.controlsLive && enabledHere
        opacity: !root.awake || enabledHere ? 1 : 0.4
        scale: hit.containsMouse && live ? 1.12 : 1
        Behavior on scale { NumberAnimation { duration: 90 } }
        MouseArea {
          id: hit
          z: 10
          anchors.fill: parent
          anchors.margins: -10 * win.s
          enabled: button.live
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onPressed: mouse => mouse.accepted = true
          onClicked: {
            button.activated()
            if (root.awake) wakeTimer.restart()
          }
        }
      }

      // Shown only while awake, under the media card.
      Text {
        visible: root.awake
        x: win.px(166)
        y: win.py(992) - height / 2
        text: "Click anywhere or press a key to return"
        font.family: root.handFont
        font.pixelSize: Math.round(17 * win.s)
        color: root.subtitleInk
        opacity: 0.75
      }

      // ---- Dismissal ----------------------------------------------------------
      // While idle, input ends the idle state and hides the overlay by itself,
      // unless music plays: then the overlay stays awake for the media
      // controls until a key, a click off the buttons, or wakeSeconds of quiet.
      // In preview mode a key or a click quits; so does moving the pointer
      // when there is nothing to control.
      MouseArea {
        z: -1
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: root.awake || (root.preview && root.controlsLive) ? Qt.ArrowCursor : Qt.BlankCursor
        property point start: Qt.point(-1, -1)
        onPositionChanged: mouse => {
          if (root.awake) wakeTimer.restart()
          if (start.x < 0) { start = Qt.point(mouse.x, mouse.y); return }
          if (root.preview && !root.controlsLive && Math.abs(mouse.x - start.x) + Math.abs(mouse.y - start.y) > 24) Qt.quit()
        }
        onPressed: root.dismiss()
      }
      Item {
        anchors.fill: parent
        focus: true
        Keys.onPressed: event => { root.dismiss(); event.accepted = true }
      }
    }
  }
}
