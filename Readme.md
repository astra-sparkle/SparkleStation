# Sparkle Station

Sparkle Station 是一个面向 KDE Plasma 6 的 Plasma Applet 基础框架，计划以类似 GNOME 的收纳视图集中展示系统托盘图标。

当前版本为 `0.0.1`，包含 Applet 元数据、面板紧凑图标、弹出视图中的卡片网格（`contents/ui/styles/CardView.qml`）
以及“注册为剪贴板提供器”设置项（`contents/ui/configGeneral.qml`）。状态图标的发现、展示数据和交互尚未接入；
后续可将数据提供给 `contents/ui/main.qml` 中的 `statusItems`。

## 剪贴板提供器

设置项“注册为剪贴板提供器”默认开启。开启时 Sparkle Station 通过 Klipper 私有 QML 模块实例化
`KlipperInterface`，使 `org.kde.klipper` D-Bus 服务与剪贴板历史在 Plasma 剪贴板小组件不在面板上时仍可用；
由于 Klipper 在进程内是共享单例，已启用的 Plasma 剪贴板小组件不会被抢占或替换。关闭后不会加载任何剪贴板相关对象。
