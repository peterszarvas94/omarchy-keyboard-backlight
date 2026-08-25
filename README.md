# Keyboard Backlight

`io.github.peterszarvas94.keyboard-backlight` adds a bar widget for laptop keyboard backlights
exposed through `/sys/class/leds/*kbd_backlight`.

Click the keyboard icon to open a familiar Omarchy panel slider. The slider
supports mouse dragging, wheel changes, and keyboard movement. It uses
`brightnessctl`, so no device-specific path is stored in the plugin.

Validate with:

```sh
omarchy plugin validate .
qmllint -I "${OMARCHY_PATH:-/usr/share/omarchy}/shell" SettingsWidget.qml Panel.qml
```
