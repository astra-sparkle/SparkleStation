import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// 小组件展开视图中的选项卡片，颜色取自继承的 QPalette
// Option card for the expanded widget view, colored from the inherited QPalette
Kirigami.ShadowedRectangle {
    id: card

    property string iconSource: ""
    property string title: ""
    property string description: ""
    property bool interactive: true
    property bool hovered: card.interactive && mouseArea.containsMouse
    property bool pressed: card.interactive && mouseArea.pressed

    signal clicked()

    implicitWidth: Math.round(Kirigami.Units.gridUnit * 4.5)
    implicitHeight: Math.round(Kirigami.Units.gridUnit * 4.5)

    // 直接使用 QPalette 角色，使强调色跟随 Plasma 主题，而非会回退到默认蓝的 Kirigami 强调色
    // Keep QPalette roles so the accent follows the Plasma theme instead of Kirigami's fallback blue
    readonly property var colorGroup: card.palette ? card.palette.active : null
    readonly property color surfaceColor: card.colorGroup ? card.colorGroup.base : Kirigami.Theme.backgroundColor
    readonly property color contentColor: card.colorGroup ? card.colorGroup.text : Kirigami.Theme.textColor
    readonly property color outlineColor: card.colorGroup ? card.colorGroup.mid : Kirigami.Theme.disabledTextColor
    readonly property color accentColor: card.colorGroup ? card.colorGroup.highlight : Kirigami.Theme.highlightColor
    readonly property color hoverColor: card.mixColor(card.surfaceColor, card.accentColor, 0.12)
    readonly property color pressedColor: card.mixColor(card.surfaceColor, card.accentColor, 0.24)

    function mixColor(baseColor, tintColor, ratio) {
        return Qt.rgba(baseColor.r + (tintColor.r - baseColor.r) * ratio,
                       baseColor.g + (tintColor.g - baseColor.g) * ratio,
                       baseColor.b + (tintColor.b - baseColor.b) * ratio,
                       baseColor.a);
    }

    color: card.pressed ? card.pressedColor : (card.hovered ? card.hoverColor : card.surfaceColor)
    radius: Math.round(typeof Kirigami.Units.cornerRadius === "number"
        ? Kirigami.Units.cornerRadius
        : Kirigami.Units.gridUnit / 4)
    border.width: 1
    border.color: card.activeFocus ? card.accentColor : card.outlineColor
    shadow.size: Kirigami.Units.smallSpacing
    shadow.color: Qt.rgba(0, 0, 0, 0.12)
    shadow.yOffset: Math.round(Kirigami.Units.smallSpacing / 2)

    activeFocusOnTab: card.interactive
    Accessible.role: card.interactive ? Accessible.Button : Accessible.NoRole
    Accessible.name: card.title.length > 0 ? card.title : card.description
    Accessible.onPressAction: card.clicked()

    Behavior on color {
        ColorAnimation {
            duration: Kirigami.Units.shortDuration
            easing.type: Easing.OutCubic
        }
    }

    ColumnLayout {
        anchors.centerIn: parent
        width: parent.width - Kirigami.Units.smallSpacing * 4
        spacing: Kirigami.Units.smallSpacing

        Kirigami.Icon {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: Kirigami.Units.iconSizes.medium
            Layout.preferredHeight: Kirigami.Units.iconSizes.medium
            source: card.iconSource
            visible: card.iconSource.length > 0
        }

        Controls.Label {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: card.title
            color: card.contentColor
            elide: Text.ElideRight
            maximumLineCount: 2
            wrapMode: Text.Wrap
            visible: card.title.length > 0
        }

        Controls.Label {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: card.description
            color: card.contentColor
            font: Kirigami.Theme.smallFont
            opacity: 0.7
            elide: Text.ElideRight
            visible: card.description.length > 0
        }
    }

    MouseArea {
        id: mouseArea

        anchors.fill: parent
        acceptedButtons: Qt.LeftButton
        cursorShape: card.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor
        enabled: card.interactive
        hoverEnabled: card.interactive
        onClicked: card.clicked()
        onPressed: card.forceActiveFocus()
    }

    Keys.onReturnPressed: card.clicked()
    Keys.onSpacePressed: card.clicked()
}
