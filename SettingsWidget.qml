import QtQuick
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "io.github.peterszarvas94.keyboard-backlight"

  readonly property int brightness: panelLoader.item ? panelLoader.item.brightness : 0
  readonly property int maxBrightness: panelLoader.item ? panelLoader.item.maxBrightness : 0
  readonly property bool opened: panelLoader.item ? panelLoader.item.opened : false

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  function injectPanel() {
    var panel = panelLoader.item
    if (!panel || !root.bar) return
    panel.bar = root.bar
    panel.anchorItem = button
    panel.hostWidget = root
  }

  function toggle() { if (panelLoader.item) panelLoader.item.toggle() }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: root.maxBrightness > 0 ? "󰌌" : "󰌐"
    tooltipText: root.maxBrightness > 0
      ? "Keyboard backlight: " + Math.round(root.brightness / root.maxBrightness * 100) + "%"
      : "Keyboard backlight unavailable"
    onPressed: root.toggle()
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

  onBarChanged: root.injectPanel()
}
