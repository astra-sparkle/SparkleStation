import QtQuick

Item {
    id: root

    implicitWidth: 0
    implicitHeight: 0

    readonly property var network: networkLoader.item
    readonly property var bluetooth: bluetoothLoader.item
    readonly property var audio: audioLoader.item
    readonly property var brightness: brightnessLoader.item
    readonly property var battery: batteryLoader.item
    readonly property var keyboard: keyboardLoader.item
    readonly property var kdeConnect: kdeConnectLoader.item

    Loader {
        id: networkLoader
        active: true
        source: Qt.resolvedUrl("Providers/Network.qml")
        visible: false
        onStatusChanged: if (status === Loader.Error)
            console.warn("Sparkle Station: network provider unavailable")
    }

    Loader {
        id: bluetoothLoader
        active: true
        source: Qt.resolvedUrl("Providers/Bluetooth.qml")
        visible: false
        onStatusChanged: if (status === Loader.Error)
            console.warn("Sparkle Station: Bluetooth provider unavailable")
    }

    Loader {
        id: audioLoader
        active: true
        source: Qt.resolvedUrl("Providers/Audio.qml")
        visible: false
        onStatusChanged: if (status === Loader.Error)
            console.warn("Sparkle Station: audio provider unavailable")
    }

    Loader {
        id: brightnessLoader
        active: true
        source: Qt.resolvedUrl("Providers/Brightness.qml")
        visible: false
        onStatusChanged: if (status === Loader.Error)
            console.warn("Sparkle Station: brightness provider unavailable")
    }

    Loader {
        id: batteryLoader
        active: true
        source: Qt.resolvedUrl("Providers/Battery.qml")
        visible: false
        onStatusChanged: if (status === Loader.Error)
            console.warn("Sparkle Station: battery provider unavailable")
    }

    Loader {
        id: keyboardLoader
        active: true
        source: Qt.resolvedUrl("Providers/Keyboard.qml")
        visible: false
        onStatusChanged: if (status === Loader.Error)
            console.warn("Sparkle Station: keyboard-layout provider unavailable")
    }

    Loader {
        id: kdeConnectLoader
        active: true
        source: Qt.resolvedUrl("Providers/KDEConnect.qml")
        visible: false
        onStatusChanged: if (status === Loader.Error)
            console.warn("Sparkle Station: KDE Connect status provider unavailable")
    }
}
