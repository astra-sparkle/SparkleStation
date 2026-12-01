import QtQuick
import org.kde.kcmutils
import org.kde.plasma.networkmanagement as PlasmaNM

Item {
    id: root

    PlasmaNM.AvailableDevices {
        id: availableDevices
    }

    PlasmaNM.EnabledConnections {
        id: enabledConnections
    }

    PlasmaNM.Handler {
        id: handler
    }

    PlasmaNM.NetworkModel {
        id: networkModel
    }

    PlasmaNM.AppletProxyModel {
        id: connectionProxy

        sourceModel: networkModel
    }

    property bool scanningEnabled: false

    readonly property alias connections: connectionProxy
    readonly property bool available: availableDevices.wirelessDeviceAvailable
    readonly property bool hardwareEnabled: enabledConnections.wirelessHwEnabled
    readonly property bool wirelessEnabled: enabledConnections.wirelessEnabled
    readonly property bool airplaneMode: PlasmaNM.Configuration.airplaneModeEnabled
    readonly property bool hotspotSupported: handler.hotspotSupported
    readonly property bool hotspotActive: handler.hotspotActive
    readonly property int activatedState: PlasmaNM.Enums.Activated
    readonly property int activatingState: PlasmaNM.Enums.Activating

    Timer {
        interval: 10000
        repeat: true
        running: root.scanningEnabled && root.wirelessEnabled
        onTriggered: handler.requestScan()
    }

    function setWirelessEnabled(enabled) {
        handler.enableWireless(enabled)
    }

    function setAirplaneMode(enabled) {
        handler.enableAirplaneMode(enabled)
        PlasmaNM.Configuration.airplaneModeEnabled = enabled
    }

    function toggleHotspot() {
        if (PlasmaNM.Configuration.hotspotConnectionPath) {
            handler.stopHotspot()
        } else {
            handler.createHotspot()
        }
    }

    function requestScan() {
        handler.requestScan()
    }

    function openNetworkSettings() {
        KCMLauncher.openSystemSettings("kcm_networkmanagement")
    }

    function connectItem(item) {
        if (item.ConnectionState === root.activatedState) {
            handler.deactivateConnection(item.ConnectionPath, item.DevicePath)
            return false
        }

        if (item.Uuid !== "") {
            handler.activateConnection(item.ConnectionPath, item.DevicePath, item.SpecificPath)
            return false
        }

        if (requiresPassword(item)) {
            return true
        }

        handler.addAndActivateConnection(item.DevicePath, item.SpecificPath)
        return false
    }

    function connectWithPassword(devicePath, specificPath, password) {
        handler.addAndActivateConnection(devicePath, specificPath, password)
    }

    function requiresPassword(item) {
        return item.Uuid === ""
            && item.SecurityType !== PlasmaNM.Enums.NoneSecurity
            && item.SecurityType !== PlasmaNM.Enums.UnknownSecurity
    }
}
