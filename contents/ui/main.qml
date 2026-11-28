import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root

    property var statusItems: []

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
                    cellWidth: Kirigami.Units.gridUnit * 3
                    cellHeight: Kirigami.Units.gridUnit * 3
                    model: root.statusItems
                    clip: true

                    delegate: Item {
                        required property var modelData

                        width: iconGrid.cellWidth
                        height: iconGrid.cellHeight

                        Kirigami.Icon {
                            anchors.centerIn: parent
                            width: Kirigami.Units.iconSizes.medium
                            height: width
                            source: modelData.icon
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
