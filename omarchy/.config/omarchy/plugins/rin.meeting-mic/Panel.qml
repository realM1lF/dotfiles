import QtQuick
import QtQuick.Controls
import Quickshell
import qs.Commons
import qs.Ui

Panel {
  id: root
  moduleName: "rin.meeting-mic"
  ipcTarget: "rin.meeting-mic"
  manageIpc: false

  property var anchorItem: null
  property var hostWidget: null

  readonly property var barIdentity: hostWidget || root
  readonly property string pluginDir: Color.home + "/.config/omarchy/plugins/rin.meeting-mic"
  readonly property color fg: bar ? bar.foreground : Color.foreground
  readonly property color dim: Color.muted
  readonly property string fontFamily: bar ? bar.fontFamily : Style.font.family
  readonly property color selectedFill: bar ? Style.selectedFillFor(bar.foreground, Color.accent) : "transparent"

  readonly property bool statusLoaded: hostWidget ? hostWidget.statusLoaded : false
  readonly property bool actionBusy: hostWidget ? hostWidget.actionBusy : false
  readonly property string actionMessage: hostWidget ? hostWidget.lastActionMessage : ""
  readonly property bool meetingMode: hostWidget ? hostWidget.meetingMode : false
  readonly property string currentPreset: hostWidget ? hostWidget.currentPreset : "office"
  readonly property int attenuationDb: hostWidget ? hostWidget.attenuationDb : 24
  readonly property bool ready: hostWidget ? hostWidget.ready : false
  readonly property bool filterInstalled: hostWidget ? hostWidget.filterInstalled : false
  readonly property bool filterConfigured: hostWidget ? hostWidget.filterConfigured : false
  readonly property bool filteredVisible: hostWidget ? hostWidget.filteredVisible : false
  readonly property int statusRevision: hostWidget ? hostWidget.statusRevision : 0

  readonly property var status: hostWidget ? hostWidget.status : ({})

  readonly property string statusLine: {
    if (!statusLoaded)
      return "Status: wird geladen…"
    if (!filterInstalled)
      return "Status: DeepFilterNet fehlt — Paket: deepfilternet-plus-bin"
    if (!filterConfigured)
      return "Status: PipeWire-Config fehlt — Setup klicken"
    if (!filteredVisible)
      return "Status: Virtual Mic fehlt — Setup klicken"
    if (meetingMode)
      return "Status: AN — " + (status.filtered_name || "Rin Meeting Mic")
    return "Status: AUS — " + (status.default_name || "Standard-Mikro")
  }

  function open() {
    refreshStatus()
    root.controller.show()
  }

  function openFromHotkey() {
    open()
  }

  function close() {
    root.controller.hide()
  }

  function toggle() {
    if (root.opened) root.close()
    else root.open()
  }

  function refreshStatus() {
    if (hostWidget && hostWidget.refreshStatus) hostWidget.refreshStatus()
  }

  function runScript(scriptPath, args, label) {
    if (!hostWidget || !hostWidget.runAction) return
    hostWidget.runAction(scriptPath, args || [], label || "Aktion")
  }

  onOpenedChanged: if (opened) refreshStatus()

  component ChoicePill: Button {
    id: pill
    required property bool chosen

    fontSize: Style.font.bodySmall
    foreground: root.fg
    fontFamily: root.fontFamily
    horizontalPadding: Style.spacing.controlPaddingX
    verticalPadding: Style.spacing.controlPaddingY + Style.space(2)
    bordered: true
    active: pill.chosen
    selected: pill.chosen
    enabled: !root.actionBusy
  }

  component ReadyPill: Rectangle {
    id: pill
    required property string label
    required property bool ok

    radius: Style.cornerRadius
    color: pill.ok ? root.selectedFill : "transparent"
    border.width: 1
    border.color: pill.ok ? Color.accent : root.dim
    implicitWidth: pillLabel.implicitWidth + Style.space(12)
    implicitHeight: pillLabel.implicitHeight + Style.space(8)

    Text {
      id: pillLabel
      anchors.centerIn: parent
      text: pill.label
      color: pill.ok ? root.fg : root.dim
      font.family: root.fontFamily
      font.pixelSize: Style.font.caption
      font.bold: pill.ok
    }
  }

  KeyboardPanel {
    id: panel
    anchorItem: root.anchorItem
    owner: root.barIdentity
    bar: root.bar
    open: root.opened
    focusTarget: keyCatcher
    contentWidth: panel.fittedContentWidth(Style.space(400))
    contentHeight: panel.fittedContentHeight(panelColumn.implicitHeight, Style.space(520))

    PanelKeyCatcher {
      id: keyCatcher
      anchors.fill: parent
      onCloseRequested: root.close()
      onTabRequested: function(direction) { root.switchPanel(direction) }

      Column {
        id: panelColumn
        width: parent.width
        spacing: Style.space(12)

        Text {
          width: parent.width
          wrapMode: Text.WordWrap
          color: root.dim
          font.family: root.fontFamily
          font.pixelSize: Style.font.bodySmall
          text: "DeepFilterNet filtert dein PC-Mikro. Earbuds nur für Ton. In Meet/Teams Mikrofon „Rin Meeting Mic“ wählen."
        }

        Text {
          width: parent.width
          color: root.dim
          font.family: root.fontFamily
          font.pixelSize: Style.font.caption
          text: "Meeting-Filter"
        }

        Row {
          width: parent.width
          spacing: Style.space(8)

          ChoicePill {
            text: "AN"
            chosen: root.meetingMode
            enabled: !root.actionBusy && root.ready
            onClicked: {
              if (!root.meetingMode)
                root.runScript(root.pluginDir + "/lib/toggle.sh", [], "Meeting-Filter an")
            }
          }

          ChoicePill {
            text: "AUS"
            chosen: root.statusLoaded && !root.meetingMode
            enabled: !root.actionBusy && root.ready
            onClicked: {
              if (root.meetingMode)
                root.runScript(root.pluginDir + "/lib/toggle.sh", [], "Meeting-Filter aus")
            }
          }

          Button {
            text: root.actionBusy ? "Bitte warten…" : "Setup"
            foreground: root.fg
            accent: Color.accent
            bordered: true
            enabled: !root.actionBusy
            onClicked: root.runScript(root.pluginDir + "/lib/setup.sh", ["--install"], "Setup")
          }

          Button {
            text: "↻"
            tooltipText: "Status neu laden"
            foreground: root.fg
            accent: Color.accent
            bordered: true
            enabled: !root.actionBusy
            onClicked: root.refreshStatus()
          }
        }

        Text {
          width: parent.width
          color: root.fg
          font.family: root.fontFamily
          font.pixelSize: Style.font.body
          wrapMode: Text.WordWrap
          text: root.statusLine
        }

        Text {
          width: parent.width
          visible: root.actionMessage !== ""
          color: root.dim
          font.family: root.fontFamily
          font.pixelSize: Style.font.caption
          wrapMode: Text.WordWrap
          text: root.actionMessage
        }

        Row {
          width: parent.width
          spacing: Style.space(6)

          ReadyPill { label: "DeepFilter"; ok: root.filterInstalled }
          ReadyPill { label: "PipeWire"; ok: root.filterConfigured }
          ReadyPill { label: "Virtual Mic"; ok: root.filteredVisible }
        }

        Text {
          width: parent.width
          color: root.dim
          font.family: root.fontFamily
          font.pixelSize: Style.font.bodySmall
          text: "Preset: " + root.currentPreset + " (" + root.attenuationDb + " dB)"
        }

        Row {
          id: presetRow
          width: parent.width
          spacing: Style.space(6)

          Repeater {
            model: ["light", "office", "strong"]
            delegate: ChoicePill {
              required property string modelData
              text: modelData.charAt(0).toUpperCase() + modelData.slice(1)
              chosen: root.currentPreset === modelData
              enabled: !root.actionBusy && root.filterConfigured
              onClicked: {
                if (root.currentPreset !== modelData)
                  root.runScript(
                    root.pluginDir + "/lib/set-preset.sh",
                    [modelData],
                    "Preset " + modelData)
              }
            }
          }
        }

        Text {
          width: parent.width
          wrapMode: Text.WordWrap
          color: root.dim
          font.family: root.fontFamily
          font.pixelSize: Style.font.caption
          text: "light=12 dB · office=24 dB · strong=36 dB. Kollegen im Raum: Filter hilft nur begrenzt."
        }

        Button {
          width: parent.width
          text: "Mic-Name kopieren (Rin Meeting Mic)"
          foreground: root.fg
          accent: Color.accent
          bordered: true
          enabled: !root.actionBusy
          onClicked: {
            if (!bar) return
            bar.run("wl-copy \"Rin Meeting Mic\"")
            if (hostWidget) hostWidget.lastActionMessage = "Mic-Name kopiert."
          }
        }
      }
    }
  }
}
