import QtQuick
import org.kde.plasma.private.clipboard as Private

// 实例化 Klipper 接口会把 org.kde.klipper 注册到会话总线；与 Plasma 剪贴板共享同一单例
// Instantiating the Klipper interface registers org.kde.klipper on the session bus and
// shares Plasma's clipboard singleton instead of taking anything over
QtObject {
    readonly property var klipperInterface: Private.KlipperInterface {}
}
