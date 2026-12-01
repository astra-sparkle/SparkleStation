import QtQuick
import org.kde.plasma.workspace.keyboardlayout

Item {
    KeyboardLayout {
        id: keyboardLayout
        Component.onCompleted: initialize()
    }

    readonly property var layouts: keyboardLayout.layoutsList
    readonly property bool available: layouts.length > 0
    readonly property bool multipleLayouts: layouts.length > 1
    readonly property string currentLayout: keyboardLayout.layout < layouts.length
        ? layouts[keyboardLayout.layout].shortName
        : ""

    function switchToNextLayout() {
        if (multipleLayouts)
            keyboardLayout.switchToNextLayout()
    }
}
