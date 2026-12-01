pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root

    readonly property real panelWidth: Kirigami.Units.gridUnit * 24
    readonly property real panelHeight: panelWidth * 3 / 4

    switchWidth: root.panelWidth
    switchHeight: root.panelHeight

    readonly property var appletConfiguration: plasmoid.configuration
    readonly property bool clipboardProviderEnabled: appletConfiguration["clipboardProvider"] !== false

    Providers {
        id: providerHub
    }

    Loader {
        id: clipboardProviderLoader

        active: root.clipboardProviderEnabled
        source: Qt.resolvedUrl("ClipboardProvider.qml")
        visible: false

        onStatusChanged: if (status === Loader.Error)
            console.warn("Sparkle Station: Klipper clipboard provider unavailable")
    }

    onExpandedChanged: {
        if (!expanded) {
            if (providerHub.bluetooth) {
                providerHub.bluetooth.stopDiscovery()
            }
            if (providerHub.network) {
                providerHub.network.scanningEnabled = false
            }
        }
    }

    compactRepresentation: Item {
        implicitWidth: Kirigami.Units.iconSizes.small
        implicitHeight: Kirigami.Units.iconSizes.small

        Kirigami.Icon {
            anchors.fill: parent
            source: "preferences-system"
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.expanded = !root.expanded
        }
    }

    fullRepresentation: Panel {
        Layout.minimumWidth: root.panelWidth
        Layout.maximumWidth: root.panelWidth
        Layout.preferredWidth: root.panelWidth
        Layout.minimumHeight: root.panelHeight
        Layout.maximumHeight: root.panelHeight
        Layout.preferredHeight: root.panelHeight

        providers: providerHub
    }
}
