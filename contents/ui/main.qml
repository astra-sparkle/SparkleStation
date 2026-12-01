import "styles" as Styles
import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root

    property var statusItems: []

    signal statusItemActivated(var item)

    // 缺失配置键时按 KConfigXT 默认值视为启用
    // Treat a missing config key as enabled, matching the KConfigXT default
    readonly property bool clipboardProviderEnabled: plasmoid.configuration.clipboardProvider !== false

    // 仅在启用时加载，避免关闭后仍持有任何与剪贴板相关的对象
    // Loaded only while enabled so nothing clipboard-related is kept alive after disabling
    Loader {
        id: clipboardProviderLoader

        active: root.clipboardProviderEnabled
        source: Qt.resolvedUrl("ClipboardProvider.qml")
        visible: false

        onStatusChanged: if (status === Loader.Error)
            console.warn("Sparkle Station: Klipper clipboard provider unavailable")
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

    fullRepresentation: Item {
        implicitWidth: 280
        implicitHeight: 200

        ColumnLayout {
            anchors.fill: parent
            spacing: Kirigami.Units.smallSpacing

            Controls.Label {
                Layout.fillWidth: true
                text: "System Icons"
                font.bold: true
            }

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                GridView {
                    id: iconGrid

                    anchors.fill: parent
                    cellWidth: Math.round(Kirigami.Units.gridUnit * 4.5)
                    cellHeight: Math.round(Kirigami.Units.gridUnit * 4.5)
                    model: root.statusItems
                    clip: true

                    delegate: Item {
                        required property var modelData

                        width: iconGrid.cellWidth
                        height: iconGrid.cellHeight

                        Styles.CardView {
                            anchors.fill: parent
                            anchors.margins: Math.round(Kirigami.Units.smallSpacing / 2)
                            iconSource: modelData ? modelData.icon : ""
                            title: modelData ? (modelData.name || "") : ""
                            onClicked: root.statusItemActivated(modelData)
                        }
                    }
                }

                Controls.Label {
                    anchors.centerIn: parent
                    visible: root.statusItems.length === 0
                    text: "No system icons"
                    opacity: 0.6
                }
            }
        }
    }
}
