import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami

KCM.SimpleKCM {
    id: page

    property alias cfg_clipboardProvider: providerSwitch.checked

    Kirigami.FormLayout {
        Controls.Switch {
            id: providerSwitch

            Kirigami.FormData.label: "Clipboard:"
            text: "Register as clipboard provider"
        }

        Controls.Label {
            id: availabilityWarning

            Layout.fillWidth: true
            color: Kirigami.Theme.negativeTextColor
            font: Kirigami.Theme.smallFont
            text: "Klipper clipboard integration is unavailable."
            visible: false
            wrapMode: Text.Wrap
        }

        Controls.Label {
            Layout.fillWidth: true
            font: Kirigami.Theme.smallFont
            opacity: 0.7
            text: "Keeps Klipper's clipboard history and D-Bus service running while the Plasma Clipboard widget is not on the panel. Sparkle Station reuses Plasma's existing Klipper instance, so an enabled Clipboard widget is never taken over. When disabled, Sparkle Station does not touch the clipboard at all."
            wrapMode: Text.Wrap
        }
    }

    Component.onCompleted: {
        // 编译探针文件即可检测私有 Klipper 模块是否可用，无需实例化
        // Compiling the probe file detects whether the private Klipper module is available
        const probe = Qt.createComponent(Qt.resolvedUrl("../ui/ClipboardProvider.qml"));
        if (probe.status === Component.Error) {
            availabilityWarning.text = "Klipper clipboard integration is unavailable: " + probe.errorString();
            availabilityWarning.visible = true;
        }
    }
}
