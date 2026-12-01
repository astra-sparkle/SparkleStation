import QtQuick
import org.kde.bluezqt as BluezQt
import org.kde.kcmutils
import org.kde.plasma.private.bluetooth as PlasmaBt

Item {
    id: root

    readonly property var manager: BluezQt.Manager
    readonly property bool available: manager.adapters.length > 0
    readonly property bool powered: manager.bluetoothOperational
    readonly property bool discovering: manager.usableAdapter
        ? manager.usableAdapter.discovering
        : false

    // 设备列表本身没有变更通知，用信号驱动绑定重新求值
    // The device list itself has no change signal, so re-evaluate bindings from these signals
    property int devicesRevision: 0

    Connections {
        target: root.manager

        function onDeviceAdded() {
            root.devicesRevision++
        }

        function onDeviceRemoved() {
            root.devicesRevision++
        }

        function onDeviceChanged() {
            root.devicesRevision++
        }
    }

    readonly property var pairedDevices: root.devicesRevision >= 0
        ? root.manager.devices
            .filter(device => device.paired || device.connected)
            .sort((left, right) => (left.name || "").localeCompare(right.name || ""))
        : []

    readonly property var availableDevices: root.devicesRevision >= 0
        ? root.manager.devices
            .filter(device => !device.paired && !device.connected && !device.blocked
                && device.remoteName !== "")
            .sort((left, right) => (left.name || "").localeCompare(right.name || ""))
        : []

    function setPowered(enabled) {
        manager.bluetoothBlocked = !enabled
        manager.adapters.forEach(adapter => {
            adapter.powered = enabled
        })
    }

    function startDiscovery() {
        const adapter = manager.usableAdapter ?? manager.adapters[0]
        if (adapter && !adapter.discovering) {
            adapter.startDiscovery()
        }
    }

    function stopDiscovery() {
        const adapter = manager.usableAdapter ?? manager.adapters[0]
        if (adapter && adapter.discovering) {
            adapter.stopDiscovery()
        }
    }

    function toggleDevice(device) {
        if (device.connected) {
            device.disconnectFromDevice()
        } else {
            device.connectToDevice()
        }
    }

    function pairDevice(device) {
        device.pair()
    }

    function addDevice() {
        PlasmaBt.LaunchApp.launchWizard()
    }

    function openSettings() {
        KCMLauncher.openSystemSettings("kcm_bluetooth")
    }
}
