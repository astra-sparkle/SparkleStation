import QtQuick
import org.kde.plasma.private.battery

Item {
    BatteryControlModel {
        id: batteryControl
    }

    readonly property bool available: batteryControl.hasBatteries
    readonly property bool pluggedIn: batteryControl.pluggedIn
    readonly property int percent: batteryControl.percent
}
