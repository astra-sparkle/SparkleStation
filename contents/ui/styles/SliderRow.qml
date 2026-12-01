import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Card {
    id: row

    property string iconSource: ""
    property real from: 0
    property real to: 1
    property real value: 0
    property string valueText: ""

    signal moved(real value)

    implicitWidth: Kirigami.Units.gridUnit * 12
    implicitHeight: Kirigami.Units.gridUnit * 2.6

    RowLayout {
        anchors.fill: parent
        spacing: Kirigami.Units.smallSpacing

        Kirigami.Icon {
            Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
            Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
            source: row.iconSource
            visible: row.iconSource !== ""
        }

        Controls.Slider {
            id: slider

            Layout.fillWidth: true
            from: row.from
            to: row.to
            onMoved: row.moved(value)
        }

        Binding {
            target: slider
            property: "value"
            value: row.value
            when: !slider.pressed
        }

        Controls.Label {
            Layout.minimumWidth: Kirigami.Units.gridUnit * 2.2
            horizontalAlignment: Text.AlignRight
            text: row.valueText
            font: Kirigami.Theme.smallFont
            opacity: 0.75
        }
    }
}
