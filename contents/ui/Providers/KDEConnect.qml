import QtQuick
import org.kde.kdeconnect as KDEConnect

Item {
    KDEConnect.DevicesModel {
        id: connectedDevices
        displayFilter: KDEConnect.DevicesModel.Paired | KDEConnect.DevicesModel.Reachable
    }

    readonly property int connectedDeviceCount: connectedDevices.count
}
