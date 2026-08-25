import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui

Panel {
  id: root
  moduleName: "io.github.peterszarvas94.keyboard-backlight"
  ipcTarget: ""
  manageIpc: false

  property Item anchorItem: null
  property Item hostWidget: null
  property int brightness: 0
  property int maxBrightness: 0
  property string deviceName: ""
  readonly property color foreground: Color.foreground
  readonly property color dim: Qt.darker(foreground, 1.45)
  readonly property string fontFamily: Style.font.family

  function open() {
    refresh()
    root.controller.show()
  }

  function close() { root.controller.hide() }
  function toggle() { root.opened ? root.close() : root.open() }
  function refresh() { readProcess.running = true }

  function setBrightness(value) {
    if (!root.deviceName || root.maxBrightness < 1) return
    var next = Math.max(0, Math.min(root.maxBrightness, Math.round(value)))
    root.brightness = next
    setProcess.command = ["brightnessctl", "--device", root.deviceName, "set", String(next)]
    setProcess.running = true
  }

  Timer {
    interval: 5000
    running: root.opened
    repeat: true
    onTriggered: root.refresh()
  }

  Process {
    id: readProcess
    command: ["bash", "-c", "for d in /sys/class/leds/*kbd_backlight; do if [[ -d \"$d\" ]]; then printf '%s\\t%s\\t%s\\n' \"$(basename \"$d\")\" \"$(cat \"$d/brightness\")\" \"$(cat \"$d/max_brightness\")\"; break; fi; done"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        var parts = String(text || "").trim().split("\t")
        if (parts.length !== 3 || !parts[0]) {
          root.deviceName = ""
          root.brightness = 0
          root.maxBrightness = 0
          return
        }
        root.deviceName = parts[0]
        root.brightness = Math.max(0, parseInt(parts[1], 10) || 0)
        root.maxBrightness = Math.max(0, parseInt(parts[2], 10) || 0)
      }
    }
  }

  Process {
    id: setProcess
    stdout: StdioCollector { waitForEnd: true }
  }

  Component.onCompleted: root.refresh()

  KeyboardPanel {
    id: panel
    anchorItem: root.anchorItem
    owner: root.hostWidget || root
    bar: root.bar
    open: root.opened
    focusTarget: keyCatcher
    contentWidth: fittedContentWidth(Style.space(380))
    contentHeight: fittedContentHeight(content.implicitHeight, Style.space(300))

    PanelKeyCatcher {
      id: keyCatcher
      anchors.fill: parent
      onMoveRequested: function(dx, dy) {
        if (dy !== 0) root.setBrightness(root.brightness + dy)
        else if (dx !== 0) root.setBrightness(root.brightness + dx)
      }
      onCloseRequested: root.close()

      ColumnLayout {
        id: content
        anchors.fill: parent
        spacing: Style.space(12)

        PanelHero {
          Layout.fillWidth: true
          title: "Keyboard Backlight"
          meta: root.maxBrightness > 0 ? (root.brightness === 0 ? "Off" : "On") : "Unavailable"
          foreground: root.foreground
          fontFamily: root.fontFamily
          iconComponent: Component { Text { text: "󰌌"; color: root.foreground; font.family: root.fontFamily; font.pixelSize: Style.font.display } }
        }

        PanelSeparator { Layout.fillWidth: true; visible: root.maxBrightness > 0; foreground: root.foreground }

        ColumnLayout {
          Layout.fillWidth: true
          visible: root.maxBrightness > 0
          spacing: Style.space(6)

          Item {
            Layout.fillWidth: true
            implicitHeight: Math.max(label.implicitHeight, value.implicitHeight)
            PanelSectionHeader { id: label; text: "BRIGHTNESS"; foreground: root.foreground; fontFamily: root.fontFamily }
            Text {
              id: value
              anchors.right: parent.right
              anchors.rightMargin: Style.space(6)
              anchors.verticalCenter: parent.verticalCenter
              text: Math.round(root.brightness / root.maxBrightness * 100) + "%"
              color: root.dim
              font.family: root.fontFamily
              font.pixelSize: Style.font.caption
              font.bold: true
            }
          }

          CursorSurface {
            Layout.fillWidth: true
            implicitHeight: slider.implicitHeight + Style.spacing.controlGap
            foreground: root.foreground
            outline: true
            PanelSlider {
              id: slider
              anchors.fill: parent
              anchors.leftMargin: Style.space(6)
              anchors.rightMargin: Style.space(6)
              bar: root.bar
              minimum: 0
              maximum: Math.max(1, root.maxBrightness)
              step: 1
              integer: true
              tickCount: root.maxBrightness + 1
              value: root.brightness
              onReleased: function(v) { root.setBrightness(v) }
            }
          }
        }

        Text {
          Layout.fillWidth: true
          visible: root.maxBrightness === 0
          text: "No keyboard backlight was detected."
          color: root.dim
          font.family: root.fontFamily
          font.pixelSize: Style.font.body
        }
      }
    }
  }
}
