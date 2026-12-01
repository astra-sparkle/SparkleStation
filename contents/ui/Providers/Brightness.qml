import QtQuick
import org.kde.plasma.private.brightnesscontrolplugin

Item {
    ScreenBrightnessControl {
        id: screenBrightnessControl
        isSilent: true
    }

    readonly property bool available: screenBrightnessControl.isBrightnessAvailable
    readonly property var displays: screenBrightnessControl.displays

    function setBrightness(displayName, value) {
        screenBrightnessControl.setBrightness(displayName, Math.round(value))
    }
}
