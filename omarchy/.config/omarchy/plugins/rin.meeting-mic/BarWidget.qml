import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "rin.meeting-mic"

  readonly property string pluginDir: Color.home + "/.config/omarchy/plugins/rin.meeting-mic"
  readonly property string statusScript: pluginDir + "/lib/status.sh"
  readonly property string toggleScript: pluginDir + "/lib/toggle.sh"

  property var status: ({})
  property bool statusLoaded: false
  property int statusRevision: 0
  property string lastActionMessage: ""
  property bool actionBusy: false

  property bool meetingMode: false
  property string currentPreset: "office"
  property int attenuationDb: 24
  property bool filterInstalled: false
  property bool filterConfigured: false
  property bool filteredVisible: false

  property string pendingActionKind: ""
  property var pendingActionArgs: []

  readonly property bool ready: status.ready === true
  readonly property string tooltip: {
    if (!statusLoaded) return "Meeting Mic — Status lädt…"
    if (!ready) return "Meeting Mic — Setup nötig (Rechtsklick)"
    return meetingMode
      ? "Meeting Mic AN — " + (status.filtered_name || "Rin Meeting Mic")
      : "Meeting Mic AUS — Linksklick für Filter"
  }

  function injectPanel() {
    var target = panelLoader.item
    if (!target) return
    if ("bar" in target) target.bar = root.bar
    if ("settings" in target) target.settings = root.settings
    if ("anchorItem" in target) target.anchorItem = button
    if ("hostWidget" in target) target.hostWidget = root
    if ("refreshStatus" in target) target.refreshStatus()
  }

  function presetDb(preset) {
    if (preset === "light") return 12
    if (preset === "strong") return 36
    return 24
  }

  function applyStatusJson(raw) {
    var payload = String(raw || "").trim()
    if (payload === "") return
    try {
      var parsed = JSON.parse(payload)
      status = parsed
      meetingMode = parsed.meeting_mode === true
      currentPreset = String(parsed.preset || "office")
      attenuationDb = Number(parsed.attenuation_db || presetDb(currentPreset))
      filterInstalled = parsed.filter_installed === true
      filterConfigured = parsed.filter_configured === true
      filteredVisible = parsed.filtered_visible === true
      statusLoaded = true
      statusRevision++
    } catch (e) {
      status = {}
      statusLoaded = false
      lastActionMessage = "Status-JSON ungültig"
    }
  }

  function refreshStatus() {
    if (!statusProc.running) statusProc.running = true
  }

  function applyOptimisticActionResult() {
    if (pendingActionKind === "toggle")
      meetingMode = !meetingMode
    else if (pendingActionKind === "preset" && pendingActionArgs.length > 0) {
      currentPreset = String(pendingActionArgs[0])
      attenuationDb = presetDb(currentPreset)
    }
    statusRevision++
  }

  function runAction(scriptPath, args, label) {
    if (actionProc.running) return
    actionBusy = true
    lastActionMessage = label ? (label + "…") : "Aktion läuft…"
    pendingActionArgs = args ? args.slice(0) : []
    if (String(scriptPath).endsWith("/toggle.sh"))
      pendingActionKind = "toggle"
    else if (String(scriptPath).endsWith("/set-preset.sh"))
      pendingActionKind = "preset"
    else
      pendingActionKind = "other"

    var argv = ["bash", scriptPath]
    if (args && args.length) {
      for (var i = 0; i < args.length; i++)
        argv.push(String(args[i]))
    }
    actionProc.command = argv
    actionProc.running = true
  }

  function toggleMeetingMode() {
    runAction(toggleScript, [], meetingMode ? "Meeting-Filter aus" : "Meeting-Filter an")
  }

  function setMeetingMode(enabled) {
    if (enabled === meetingMode) return
    toggleMeetingMode()
  }

  function togglePanel() {
    var p = panelLoader.item
    if (!p) return
    if (p.opened) p.close()
    else if (p.open) p.open()
  }

  readonly property bool opened: panelLoader.item ? panelLoader.item.opened === true : false

  function open() {
    if (panelLoader.item && panelLoader.item.openFromHotkey) panelLoader.item.openFromHotkey()
  }

  function close() {
    if (panelLoader.item && panelLoader.item.close) panelLoader.item.close()
  }

  readonly property bool popoutSwitchClosing: panelLoader.item ? panelLoader.item.popoutSwitchClosing === true : false

  function closeForPopoutSwitch() {
    if (panelLoader.item) panelLoader.item.closeForPopoutSwitch()
  }

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  onBarChanged: injectPanel()
  onSettingsChanged: injectPanel()

  Component.onCompleted: refreshStatus()

  Timer {
    interval: 2500
    running: root.bar !== null
    repeat: true
    onTriggered: root.refreshStatus()
  }

  Process {
    id: statusProc
    command: ["bash", root.statusScript]
    stdout: StdioCollector {
      id: statusOut
      waitForEnd: true
      onStreamFinished: root.applyStatusJson(statusOut.text)
    }
    stderr: StdioCollector {
      id: statusErr
      waitForEnd: true
      onStreamFinished: {
        var err = String(statusErr.text || "").trim()
        if (err !== "") {
          root.statusLoaded = true
          root.lastActionMessage = err
        }
      }
    }
  }

  Process {
    id: actionProc
    stdout: StdioCollector { waitForEnd: true }
    stderr: StdioCollector {
      id: actionErr
      waitForEnd: true
      onStreamFinished: {
        var err = String(actionErr.text || "").trim()
        if (err !== "") root.lastActionMessage = err
      }
    }
    onExited: function(code) {
      root.actionBusy = false
      if (code === 0) {
        if (String(root.lastActionMessage || "").endsWith("…"))
          root.lastActionMessage = "Fertig."
        if (root.pendingActionKind === "toggle" || root.pendingActionKind === "preset")
          root.applyOptimisticActionResult()
      } else if (String(root.lastActionMessage || "").endsWith("…")) {
        root.lastActionMessage = "Fehler (Exit " + code + ")"
      }
      root.pendingActionKind = ""
      root.pendingActionArgs = []
      root.refreshStatus()
      refreshDelay.restart()
    }
  }

  Timer {
    id: refreshDelay
    interval: 400
    repeat: false
    onTriggered: root.refreshStatus()
  }

  Loader {
    id: panelLoader
    active: true
    source: Qt.resolvedUrl("Panel.qml")
    visible: false
    onLoaded: {
      root.injectPanel()
      Qt.callLater(root.injectPanel)
    }
  }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    slotSize: Style.bar.statusSlot
    text: "M"
    active: root.meetingMode
    dimmed: root.statusLoaded && !root.ready
    useActiveColor: true
    tooltipText: root.tooltip
    onPressed: function(b) {
      if (!root.bar) return
      if (b === Qt.RightButton) root.togglePanel()
      else if (b === Qt.MiddleButton) root.refreshStatus()
      else root.toggleMeetingMode()
    }
  }
}
