import QtQuick
import org.kde.plasma.configuration

// 设置页模型，Plasma 通过 ConfigModel 列出可配置分类
// Settings page model; Plasma lists the configurable categories through ConfigModel
ConfigModel {
    ConfigCategory {
        name: "General"
        icon: "preferences-system"
        // 分类 source 以 contents/ui 为基准，因此需要回指 config 目录
        // Category sources resolve against contents/ui, so reach back into config
        source: "../config/option.qml"
    }
}
