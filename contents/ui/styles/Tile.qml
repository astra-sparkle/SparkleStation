import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Card {
    id: tile

    property var iconSource: ""
    property string title: ""
    property string description: ""
    property bool interactive: false
    property bool showSwitch: false
    property bool switchChecked: false
    property bool switchEnabled: true
    property string trailingIcon: ""

    signal clicked()
    signal switchToggled(bool checked)
    signal trailingClicked()

    implicitWidth: Kirigami.Units.gridUnit * 10
    implicitHeight: Kirigami.Units.gridUnit * 4.5

    activeFocusOnTab: tile.interactive
    Accessible.role: tile.interactive ? Accessible.Button : Accessible.NoRole
    Accessible.name: tile.title
    Accessible.onPressAction: tile.clicked()

    MouseArea {
        anchors.fill: parent
        enabled: tile.interactive
        cursorShape: tile.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: tile.clicked()
        onPressed: tile.forceActiveFocus()
    }

    Keys.onReturnPressed: tile.clicked()
    Keys.onSpacePressed: tile.clicked()

    RowLayout {
        anchors.fill: parent
        spacing: Kirigami.Units.smallSpacing

        Kirigami.Icon {
            Layout.preferredWidth: Kirigami.Units.iconSizes.medium
            Layout.preferredHeight: Kirigami.Units.iconSizes.medium
            source: tile.iconSource
            visible: tile.iconSource !== "" && tile.iconSource !== null && tile.iconSource !== undefined
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing / 2

            Controls.Label {
                Layout.fillWidth: true
                text: tile.title
                elide: Text.ElideRight
                maximumLineCount: 1
            }

            Controls.Label {
                Layout.fillWidth: true
                text: tile.description
                font: Kirigami.Theme.smallFont
                opacity: 0.7
                elide: Text.ElideRight
                maximumLineCount: 1
                visible: text.length > 0
            }
        }

        Switch {
            id: tileSwitch

            visible: tile.showSwitch
            enabled: tile.switchEnabled
            onToggled: tile.switchToggled(checked)
        }

        Binding {
            target: tileSwitch
            property: "checked"
            value: tile.switchChecked
            when: !tileSwitch.down
        }

        Controls.ToolButton {
            visible: tile.trailingIcon !== ""
            icon.name: tile.trailingIcon
            display: Controls.AbstractButton.IconOnly
            onClicked: tile.trailingClicked()
        }
    }
}
