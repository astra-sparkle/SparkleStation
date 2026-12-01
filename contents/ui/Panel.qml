pragma ComponentBehavior: Bound

import "styles" as Styles
import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Item {
    id: panel

    property var providers: null
    property int currentPage: 0

    implicitWidth: Kirigami.Units.gridUnit * 24
    implicitHeight: implicitWidth * 3 / 4

    StackLayout {
        id: pageStack

        anchors.fill: parent
        currentIndex: panel.currentPage

        ColumnLayout {
            spacing: Kirigami.Units.smallSpacing

            RowLayout {
                Layout.fillWidth: true
                Layout.preferredHeight: Kirigami.Units.gridUnit * 5
                Layout.minimumHeight: Kirigami.Units.gridUnit * 5
                Layout.maximumHeight: Kirigami.Units.gridUnit * 5
                spacing: Kirigami.Units.smallSpacing

                Styles.Tile {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    iconSource: "network-wireless"
                    title: "网络"
                    description: panel.providers.network === null
                        ? ""
                        : (panel.providers.network.wirelessEnabled ? "已开启" : "已关闭")
                    interactive: true
                    showSwitch: true
                    switchChecked: panel.providers.network !== null && panel.providers.network.wirelessEnabled
                    switchEnabled: panel.providers.network !== null
                        && panel.providers.network.hardwareEnabled
                        && !panel.providers.network.airplaneMode
                    onSwitchToggled: checked => {
                        if (panel.providers.network) {
                            panel.providers.network.setWirelessEnabled(checked)
                        }
                    }
                    onClicked: panel.currentPage = 1
                }

                Styles.Tile {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    iconSource: "preferences-system-bluetooth"
                    title: "蓝牙"
                    description: panel.providers.bluetooth === null
                        ? ""
                        : (panel.providers.bluetooth.powered ? "已开启" : "已关闭")
                    interactive: true
                    showSwitch: true
                    switchChecked: panel.providers.bluetooth !== null && panel.providers.bluetooth.powered
                    switchEnabled: panel.providers.bluetooth !== null && panel.providers.bluetooth.available
                    onSwitchToggled: checked => {
                        if (panel.providers.bluetooth) {
                            panel.providers.bluetooth.setPowered(checked)
                        }
                    }
                    onClicked: panel.currentPage = 2
                }
            }

            Styles.SliderRow {
                Layout.fillWidth: true
                visible: panel.providers.audio !== null && panel.providers.audio.available
                iconSource: panel.providers.audio !== null && panel.providers.audio.muted
                    ? "audio-volume-muted"
                    : "audio-volume-high"
                from: 0
                to: 1
                value: panel.providers.audio !== null ? panel.providers.audio.volume : 0
                valueText: `${Math.round(value * 100)}%`
                onMoved: value => {
                    if (panel.providers.audio) {
                        panel.providers.audio.setVolume(value)
                    }
                }
            }

            Repeater {
                model: panel.providers.brightness !== null && panel.providers.brightness.available
                    ? panel.providers.brightness.displays
                    : null

                Styles.SliderRow {
                    id: brightnessRow

                    required property string displayName
                    required property int brightness
                    required property int maxBrightness

                    Layout.fillWidth: true
                    iconSource: "video-display-brightness"
                    from: 0
                    to: Math.max(1, brightnessRow.maxBrightness)
                    value: brightnessRow.brightness
                    valueText: `${Math.round(brightnessRow.brightness * 100 / Math.max(1, brightnessRow.maxBrightness))}%`
                    onMoved: value => {
                        if (panel.providers.brightness) {
                            panel.providers.brightness.setBrightness(brightnessRow.displayName, value)
                        }
                    }
                }
            }

            Item {
                Layout.fillHeight: true
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 1
                color: panel.palette.mid
                opacity: 0.6
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.largeSpacing

                Item {
                    Layout.preferredWidth: Kirigami.Units.iconSizes.small
                    Layout.preferredHeight: Kirigami.Units.iconSizes.small
                    visible: panel.providers.kdeConnect !== null

                    Kirigami.Icon {
                        anchors.fill: parent
                        source: "kdeconnect-tray-symbolic"
                        opacity: panel.providers.kdeConnect !== null
                            && panel.providers.kdeConnect.connectedDeviceCount > 0 ? 1 : 0.45
                    }

                    Controls.ToolTip.visible: kdeConnectArea.containsMouse
                    Controls.ToolTip.text: panel.providers.kdeConnect !== null
                        && panel.providers.kdeConnect.connectedDeviceCount > 0
                        ? `KDE Connect：${panel.providers.kdeConnect.connectedDeviceCount} 台已连接`
                        : "KDE Connect：未连接"

                    MouseArea {
                        id: kdeConnectArea
                        anchors.fill: parent
                        hoverEnabled: true
                    }
                }

                RowLayout {
                    spacing: Kirigami.Units.smallSpacing
                    visible: panel.providers.battery !== null && panel.providers.battery.available

                    Kirigami.Icon {
                        Layout.preferredWidth: Kirigami.Units.iconSizes.small
                        Layout.preferredHeight: Kirigami.Units.iconSizes.small
                        source: panel.providers.battery !== null && panel.providers.battery.pluggedIn
                            ? "battery-charging"
                            : "battery"
                    }

                    Controls.Label {
                        text: panel.providers.battery !== null
                            ? `${panel.providers.battery.percent}%`
                            : ""
                        font: Kirigami.Theme.smallFont
                        opacity: 0.8
                    }
                }

                Controls.ToolButton {
                    visible: panel.providers.keyboard !== null && panel.providers.keyboard.available
                    text: panel.providers.keyboard !== null ? panel.providers.keyboard.currentLayout : ""
                    icon.name: "input-keyboard"
                    display: Controls.AbstractButton.TextBesideIcon
                    flat: true
                    onClicked: {
                        if (panel.providers.keyboard) {
                            panel.providers.keyboard.switchToNextLayout()
                        }
                    }
                }

                Item {
                    Layout.fillWidth: true
                }
            }
        }

        ColumnLayout {
            id: networkPage

            property string pendingSsid: ""
            property string pendingDevicePath: ""
            property string pendingSpecificPath: ""

            spacing: Kirigami.Units.smallSpacing

            onVisibleChanged: {
                if (panel.providers.network) {
                    panel.providers.network.scanningEnabled = visible
                    if (visible) {
                        panel.providers.network.requestScan()
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing

                Controls.ToolButton {
                    icon.name: "go-previous"
                    display: Controls.AbstractButton.IconOnly
                    Accessible.name: "返回"
                    onClicked: panel.currentPage = 0
                }

                Controls.Label {
                    Layout.fillWidth: true
                    text: "网络"
                    font.bold: true
                    elide: Text.ElideRight
                }

                Controls.ToolButton {
                    icon.name: "configure"
                    display: Controls.AbstractButton.IconOnly
                    Accessible.name: "网络设置"
                    enabled: panel.providers.network !== null
                    onClicked: {
                        if (panel.providers.network) {
                            panel.providers.network.openNetworkSettings()
                        }
                    }
                }

                Styles.Switch {
                    id: networkSwitch

                    enabled: panel.providers.network !== null
                        && panel.providers.network.hardwareEnabled
                        && !panel.providers.network.airplaneMode
                    onToggled: {
                        if (panel.providers.network) {
                            panel.providers.network.setWirelessEnabled(checked)
                        }
                    }
                }

                Binding {
                    target: networkSwitch
                    property: "checked"
                    value: panel.providers.network !== null && panel.providers.network.wirelessEnabled
                    when: !networkSwitch.down
                }
            }

            Styles.Card {
                Layout.fillWidth: true
                Layout.preferredHeight: Kirigami.Units.gridUnit * 2.8

                RowLayout {
                    anchors.fill: parent
                    spacing: Kirigami.Units.smallSpacing

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Kirigami.Units.smallSpacing

                        Kirigami.Icon {
                            Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                            Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
                            source: "network-flightmode-on"
                        }

                        Controls.Label {
                            Layout.fillWidth: true
                            text: "飞行模式"
                            elide: Text.ElideRight
                        }

                        Styles.Switch {
                            id: airplaneSwitch

                            enabled: panel.providers.network !== null
                            onToggled: {
                                if (panel.providers.network) {
                                    panel.providers.network.setAirplaneMode(checked)
                                }
                            }
                        }

                        Binding {
                            target: airplaneSwitch
                            property: "checked"
                            value: panel.providers.network !== null && panel.providers.network.airplaneMode
                            when: !airplaneSwitch.down
                        }
                    }

                    Rectangle {
                        Layout.preferredWidth: 1
                        Layout.fillHeight: true
                        color: panel.palette.mid
                        opacity: 0.5
                        visible: panel.providers.network !== null && panel.providers.network.available
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Kirigami.Units.smallSpacing
                        visible: panel.providers.network !== null && panel.providers.network.available

                        Kirigami.Icon {
                            Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                            Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
                            source: "network-wireless-hotspot"
                        }

                        Controls.Label {
                            Layout.fillWidth: true
                            text: "热点"
                            elide: Text.ElideRight
                        }

                        Styles.Switch {
                            id: hotspotSwitch

                            enabled: panel.providers.network !== null
                                && panel.providers.network.hotspotSupported
                                && panel.providers.network.wirelessEnabled
                            onToggled: {
                                if (panel.providers.network) {
                                    panel.providers.network.toggleHotspot()
                                }
                            }
                        }

                        Binding {
                            target: hotspotSwitch
                            property: "checked"
                            value: panel.providers.network !== null && panel.providers.network.hotspotActive
                            when: !hotspotSwitch.down
                        }
                    }
                }
            }

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                Controls.ScrollView {
                    anchors.fill: parent
                    Controls.ScrollBar.horizontal.policy: Controls.ScrollBar.AlwaysOff
                    contentWidth: availableWidth

                    contentItem: ListView {
                        id: networkList

                        model: panel.providers.network !== null ? panel.providers.network.connections : null
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds
                        spacing: Kirigami.Units.smallSpacing / 2

                        section.property: "Section"
                        section.delegate: Controls.Label {
                            required property string section

                            width: networkList.width
                            text: section
                            font: Kirigami.Theme.smallFont
                            opacity: 0.7
                            elide: Text.ElideRight
                        }

                        delegate: Controls.ItemDelegate {
                            id: networkDelegate

                            required property var model

                            width: ListView.view.width
                            highlighted: panel.providers.network !== null
                                && model.ConnectionState === panel.providers.network.activatedState
                            onClicked: {
                                if (panel.providers.network
                                    && panel.providers.network.connectItem(model)) {
                                    networkPage.pendingSsid = model.ItemUniqueName
                                    networkPage.pendingDevicePath = model.DevicePath
                                    networkPage.pendingSpecificPath = model.SpecificPath
                                    passwordField.text = ""
                                    passwordCard.visible = true
                                }
                            }

                            contentItem: RowLayout {
                                spacing: Kirigami.Units.smallSpacing

                                Kirigami.Icon {
                                    Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                                    Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
                                    source: networkDelegate.model.ConnectionIcon || "network-wireless"
                                }

                                Controls.Label {
                                    Layout.fillWidth: true
                                    text: networkDelegate.model.ItemUniqueName
                                    elide: Text.ElideRight
                                }

                                Kirigami.Icon {
                                    Layout.preferredWidth: Kirigami.Units.iconSizes.small
                                    Layout.preferredHeight: Kirigami.Units.iconSizes.small
                                    source: "object-locked"
                                    visible: panel.providers.network !== null
                                        && panel.providers.network.requiresPassword(networkDelegate.model)
                                }
                            }
                        }
                    }
                }

                Controls.Label {
                    anchors.centerIn: parent
                    width: parent.width - Kirigami.Units.gridUnit * 2
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.Wrap
                    opacity: 0.7
                    visible: networkList.count === 0
                    text: {
                        if (panel.providers.network === null) {
                            return "网络服务不可用"
                        }
                        if (panel.providers.network.airplaneMode) {
                            return "飞行模式已开启"
                        }
                        if (!panel.providers.network.wirelessEnabled) {
                            return "Wi‑Fi 已关闭"
                        }
                        return "未找到网络"
                    }
                }
            }

            Styles.Card {
                id: passwordCard

                Layout.fillWidth: true
                Layout.preferredHeight: Kirigami.Units.gridUnit * 6
                visible: false

                ColumnLayout {
                    anchors.fill: parent
                    spacing: Kirigami.Units.smallSpacing

                    Controls.Label {
                        Layout.fillWidth: true
                        text: `连接到 ${networkPage.pendingSsid}`
                        elide: Text.ElideRight
                        font.bold: true
                    }

                    Controls.TextField {
                        id: passwordField

                        Layout.fillWidth: true
                        placeholderText: "密码"
                        echoMode: TextInput.Password
                    }

                    RowLayout {
                        Layout.fillWidth: true

                        Item {
                            Layout.fillWidth: true
                        }

                        Controls.Button {
                            text: "取消"
                            onClicked: passwordCard.visible = false
                        }

                        Controls.Button {
                            text: "连接"
                            enabled: passwordField.text.length > 0
                            onClicked: {
                                if (panel.providers.network) {
                                    panel.providers.network.connectWithPassword(networkPage.pendingDevicePath,
                                                                          networkPage.pendingSpecificPath,
                                                                          passwordField.text)
                                }
                                passwordCard.visible = false
                            }
                        }
                    }
                }
            }
        }

        ColumnLayout {
            spacing: Kirigami.Units.smallSpacing

            onVisibleChanged: {
                if (panel.providers.bluetooth) {
                    if (visible) {
                        panel.providers.bluetooth.startDiscovery()
                    } else {
                        panel.providers.bluetooth.stopDiscovery()
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing

                Controls.ToolButton {
                    icon.name: "go-previous"
                    display: Controls.AbstractButton.IconOnly
                    Accessible.name: "返回"
                    onClicked: panel.currentPage = 0
                }

                Controls.Label {
                    Layout.fillWidth: true
                    text: "蓝牙"
                    font.bold: true
                    elide: Text.ElideRight
                }

                Controls.ToolButton {
                    icon.name: "list-add"
                    display: Controls.AbstractButton.IconOnly
                    Accessible.name: "添加设备"
                    enabled: panel.providers.bluetooth !== null && panel.providers.bluetooth.powered
                    onClicked: {
                        if (panel.providers.bluetooth) {
                            panel.providers.bluetooth.addDevice()
                        }
                    }
                }

                Controls.ToolButton {
                    icon.name: "configure"
                    display: Controls.AbstractButton.IconOnly
                    Accessible.name: "蓝牙设置"
                    enabled: panel.providers.bluetooth !== null
                    onClicked: {
                        if (panel.providers.bluetooth) {
                            panel.providers.bluetooth.openSettings()
                        }
                    }
                }

                Styles.Switch {
                    id: bluetoothSwitch

                    enabled: panel.providers.bluetooth !== null && panel.providers.bluetooth.available
                    onToggled: {
                        if (panel.providers.bluetooth) {
                            panel.providers.bluetooth.setPowered(checked)
                            if (checked) {
                                panel.providers.bluetooth.startDiscovery()
                            } else {
                                panel.providers.bluetooth.stopDiscovery()
                            }
                        }
                    }
                }

                Binding {
                    target: bluetoothSwitch
                    property: "checked"
                    value: panel.providers.bluetooth !== null && panel.providers.bluetooth.powered
                    when: !bluetoothSwitch.down
                }
            }

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                Controls.ScrollView {
                    id: bluetoothScroll

                    anchors.fill: parent
                    visible: panel.providers.bluetooth !== null && panel.providers.bluetooth.powered
                    contentWidth: availableWidth
                    Controls.ScrollBar.horizontal.policy: Controls.ScrollBar.AlwaysOff

                    ColumnLayout {
                        width: bluetoothScroll.availableWidth
                        spacing: Kirigami.Units.smallSpacing / 2

                        Controls.Label {
                            Layout.fillWidth: true
                            Layout.topMargin: Kirigami.Units.smallSpacing
                            text: "已配对设备"
                            font: Kirigami.Theme.smallFont
                            opacity: 0.7
                            elide: Text.ElideRight
                        }

                        Repeater {
                            model: panel.providers.bluetooth !== null
                                ? panel.providers.bluetooth.pairedDevices
                                : null

                            BluetoothDeviceDelegate {}
                        }

                        Controls.Label {
                            Layout.fillWidth: true
                            Layout.topMargin: Kirigami.Units.smallSpacing
                            text: "可用设备"
                            font: Kirigami.Theme.smallFont
                            opacity: 0.7
                            elide: Text.ElideRight
                            visible: availableRepeater.count > 0
                        }

                        Repeater {
                            id: availableRepeater

                            model: panel.providers.bluetooth !== null
                                ? panel.providers.bluetooth.availableDevices
                                : null

                            BluetoothDeviceDelegate {}
                        }
                    }
                }

                Controls.Label {
                    anchors.centerIn: parent
                    width: parent.width - Kirigami.Units.gridUnit * 2
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.Wrap
                    opacity: 0.7
                    visible: panel.providers.bluetooth === null
                        || !panel.providers.bluetooth.powered
                        || (panel.providers.bluetooth.pairedDevices.length === 0
                            && panel.providers.bluetooth.availableDevices.length === 0)
                    text: {
                        if (panel.providers.bluetooth === null) {
                            return "蓝牙服务不可用"
                        }
                        if (!panel.providers.bluetooth.powered) {
                            return "蓝牙已关闭"
                        }
                        return "未找到设备"
                    }
                }
            }
        }
    }

    component BluetoothDeviceDelegate: Controls.ItemDelegate {
        id: deviceDelegate

        required property var modelData

        Layout.fillWidth: true

        contentItem: RowLayout {
            spacing: Kirigami.Units.smallSpacing

            Kirigami.Icon {
                Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
                source: deviceDelegate.modelData.icon || "network-bluetooth"
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                Controls.Label {
                    Layout.fillWidth: true
                    text: deviceDelegate.modelData.name
                        || deviceDelegate.modelData.remoteName
                    elide: Text.ElideRight
                }

                Controls.Label {
                    Layout.fillWidth: true
                    text: deviceDelegate.modelData.connected
                        ? "已连接"
                        : (deviceDelegate.modelData.paired ? "已配对" : "可配对")
                    font: Kirigami.Theme.smallFont
                    opacity: 0.7
                    elide: Text.ElideRight
                }
            }

            Styles.Switch {
                id: deviceSwitch

                visible: deviceDelegate.modelData.paired
                onToggled: {
                    if (panel.providers.bluetooth) {
                        panel.providers.bluetooth.toggleDevice(deviceDelegate.modelData)
                    }
                }
            }

            Binding {
                target: deviceSwitch
                property: "checked"
                value: deviceDelegate.modelData.connected
                when: !deviceSwitch.down
            }

            Controls.Button {
                visible: !deviceDelegate.modelData.paired
                text: "配对"
                onClicked: {
                    if (panel.providers.bluetooth) {
                        panel.providers.bluetooth.pairDevice(deviceDelegate.modelData)
                    }
                }
            }
        }
    }
}
