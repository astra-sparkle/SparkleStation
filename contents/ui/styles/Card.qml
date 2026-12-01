import QtQuick
import org.kde.kirigami as Kirigami

// 表面颜色与描边取自继承的 QPalette，缺失时回退到 Kirigami 主题
// Surface and outline colors come from the inherited QPalette with a Kirigami fallback
Kirigami.ShadowedRectangle {
    id: card

    default property alias content: contentArea.data
    property int padding: Kirigami.Units.smallSpacing

    readonly property var colorGroup: card.palette ? card.palette.active : null
    readonly property color surfaceColor: colorGroup ? colorGroup.base : Kirigami.Theme.backgroundColor
    readonly property color outlineColor: colorGroup ? colorGroup.mid : Kirigami.Theme.disabledTextColor

    implicitWidth: Kirigami.Units.gridUnit * 12
    implicitHeight: Kirigami.Units.gridUnit * 8

    color: card.surfaceColor
    radius: typeof Kirigami.Units.cornerRadius === "number"
        ? Kirigami.Units.cornerRadius
        : Kirigami.Units.gridUnit / 4
    border.width: 1
    border.color: card.outlineColor
    shadow.size: 0

    Item {
        id: contentArea

        anchors.fill: parent
        anchors.margins: card.padding
    }
}
