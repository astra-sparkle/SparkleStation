# Sparkle Station

Sparkle Station 是一个面向 KDE Plasma 6 的 Plasma Applet，展开视图采用 GNOME 式快捷设置布局，并使用 Plasma 的主题外观。

当前版本为 `0.0.1`，展开面板固定为 4:3 比例。主面板包含网络、蓝牙两个磁贴，音量与亮度滑动条
（带边框并显示百分比），底栏以小图标显示 KDE Connect 状态、电量与键盘布局。网络与蓝牙拥有独立展开页：
网络页提供飞行模式、热点、已连接与可用网络列表（加密网络就地输入密码）；蓝牙页提供开关、
已配对设备与可用设备。所有网络相关功能统一从“网络”页进入。界面通过 `QtQuick.Controls` 使用
Plasma Shell 当前选定的应用控件样式，卡片表面使用当前 Plasma SVG 主题；不硬编码 Breeze 外观，
缺省外观沿用 Plasma 的 Breeze 主题。卡片、磁贴、滑动条与开关位于 `contents/ui/styles/`，展开面板界面集中在 `contents/ui/Panel.qml`。
系统功能由 `contents/ui/Providers.qml` 统一管理，各项功能在 `contents/ui/Providers/` 中独立接入。
不会接入应用的 StatusNotifier 托盘图标。
“注册为剪贴板提供器”设置项位于 `contents/config/config.qml` 与 `contents/config/option.qml`。

## 剪贴板提供器

设置项“注册为剪贴板提供器”默认开启。开启时 Sparkle Station 通过 Klipper 私有 QML 模块实例化
`KlipperInterface`，使 `org.kde.klipper` D-Bus 服务与剪贴板历史在 Plasma 剪贴板小组件不在面板上时仍可用；
由于 Klipper 在进程内是共享单例，已启用的 Plasma 剪贴板小组件不会被抢占或替换。关闭后不会加载任何剪贴板相关对象。

## 本地链接安装

开发时以符号链接方式安装，使源码改动无需重新打包即可生效（与 Sparkle Land 相同）：

```sh
ln -s "/media/Applications/Dev/Projects/KDE SparkleStation" \
      ~/.local/share/plasma/plasmoids/com.astrasparkle.sparklestation
```

- 校验安装：`kpackagetool6 --type Plasma/Applet --list | grep sparklestation`
- 若“添加部件”列表中暂时看不到新部件，重启一次 shell 让插件缓存刷新：
  `systemctl --user restart plasma-plasmashell.service`
- 卸载：`rm ~/.local/share/plasma/plasmoids/com.astrasparkle.sparklestation`（只删除链接，不影响仓库）
