# Sparkle Station 界面笔记

## 展开视图样式组件

- `contents/ui/styles/Card.qml` 用 `Kirigami.ShadowedRectangle` 绘制卡片，填充与描边取自继承的
  `QPalette`（`base` / `mid`），圆角取 `Kirigami.Units.cornerRadius`；只保留 1px 描边，无阴影。
- 不要用 `widgets/background` 或 `widgets/frame` 的 `FrameSvgItem` 绘制小尺寸行卡片：其边框在矮行中
  渲染不正确。
- `contents/ui/styles/Tile.qml` 是快捷设置磁贴，显示图标、标题、描述、开关与右侧按钮。**不要**在派生组件中
  重新声明 `default property`，否则组件自身的布局会被塞进该默认属性，导致内容坐标异常（图标左侧出界）。
- `contents/ui/styles/SliderRow.qml` 是带边框的滑动条行：图标 + 滑动条 + 右侧百分比，不含填充计量条。
- `contents/ui/styles/Switch.qml` 保留 Qt Quick Controls 样式，由 Plasma Shell 选定应用外观。
- `contents/ui/Panel.qml` 是展开面板的全部界面：固定 4:3，主面板为网络/蓝牙磁贴、音量/亮度滑动条与
  底栏状态图标；网络页提供飞行模式、热点与网络列表，蓝牙页提供已配对与可用设备。不提供显示器页面，
  也不接入应用托盘项。`main.qml` 只负责 `PlasmoidItem`、配置与提供器实例化，并把 `providers` 传给面板。
- 面板尺寸同时在 `fullRepresentation` 上设置 `Layout.minimum/maximum/preferredWidth|Height`，避免弹窗
  按内容高度自行伸缩；磁贴行也加相同的最小/最大高度，保持固定比例。
- 控件沿用应用当前选定的 Qt Quick Controls 样式；Plasma SVG 卡片沿用当前 Plasma 主题，Plasma 缺省外观为
  Breeze。不要在 QML 中手工重绘 Breeze 控件或覆盖主题颜色。
- `contents/ui/Providers.qml` 统一装载 `contents/ui/Providers/` 中的系统功能提供器；每个提供器单独加载，
  某个 Plasma 私有模块不可用时只隐藏对应功能，并输出警告。
- 功能提供器复用 Plasma 的网络管理、BluezQt、PulseAudio、亮度、电池、键盘布局和 KDE Connect QML API。
- 网络提供器：`NetworkModel` + `AppletProxyModel`；`Configuration.airplaneModeEnabled`；
  `handler.enableAirplaneMode / enableWireless / createHotspot / stopHotspot / activateConnection /
  addAndActivateConnection / deactivateConnection`；加密网络通过 `addAndActivateConnection(device, path, password)`
  就地输入密码。
- 蓝牙提供器：`BluezQt.Manager.devices` 按 `paired/connected` 分为已配对与可用设备，并在展开页启动/停止
  adapter 发现；开关沿用 `bluetoothBlocked` 与适配器 `powered`。

## 尺寸与主题约定

- 展开面板由 `PlasmoidItem.switchWidth` / `switchHeight`、`Panel.implicitWidth/Height` 与
  `fullRepresentation` 上的 `Layout` 最小/最大尺寸共同固定为 4:3。
- 滑动条不要设置 `stepSize`：Plasma/Breeze 的 Qt Quick Controls 样式会在 `stepSize > 0` 时绘制刻度。
- 网络/蓝牙展开页不设底栏；标题栏结构为：返回按钮 → 标题 → 页面操作按钮（蓝牙为添加设备、设置，
  网络为设置）→ 最右侧总开关。
- 颜色、控件状态、圆角和阴影均来自当前应用/Plasma 主题；不要在控件中硬编码 Breeze 颜色、渐变或阴影。
- 数据约定：系统状态与控制统一通过 `Providers.qml` 转发；不要接入应用 StatusNotifier 模型或托盘图标。

## 剪贴板提供器设置

- 配置文件：`contents/config/main.xml` 的 `General/clipboardProvider`（Bool，默认 `true`）；
  设置页：`contents/config/config.qml`（`ConfigModel` 分类）指向 `contents/config/option.qml`（`KCM.SimpleKCM` + `Kirigami.FormLayout`）。
- Plasma 6 只认 `contents/config/config.qml`（`ConfigModel`）里列出的分类；放在 `contents/ui/` 下的
  `configGeneral.qml` 不再被加载，设置对话框会显示为空。分类的 `source` 以 `contents/ui` 为基准解析，
  因此页面放在 `contents/config/` 时需要写成 `../config/option.qml`。
- 运行时：`main.qml` 用 `Loader` 按开关加载 `contents/ui/ClipboardProvider.qml`；关闭时完全不创建
  任何与剪贴板相关的对象，与 Plasma 剪贴板小组件是否存在无关。
- 该文件导入 `org.kde.plasma.private.clipboard` 并实例化 `KlipperInterface`。构造该对象会调用
  `Klipper::self()`，把 `org.kde.klipper` 注册到会话总线并启动剪贴板历史；Plasma 剪贴板小组件加载的
  是同一进程内的同一单例，因此不会重复注册，也不会抢占或破坏已启用的剪贴板小组件。
- 私有模块不可用时，`Loader` 进入 `Error` 状态并输出警告；设置页用 `Qt.createComponent` 编译探针
  （只编译不实例化）检测同一问题，并在页面上显示错误信息，开关保持用户选择。
- 已知限制：`Klipper` 从不调用 `unregisterService`，因此关闭开关后总线上的 `org.kde.klipper` 名称可能
  残留到 plasmashell 退出；这与 Plasma 自身移除剪贴板小组件的行为一致，重新开启会复用同一名称。


## 本地链接安装

- 与 Sparkle Land 相同的做法：把仓库目录直接符号链接到用户 plasma 包目录，改源码后重启 plasmashell 即生效，
  不必打包或 `kpackagetool6 --upgrade`。
  ```sh
  ln -s "<仓库绝对路径>" ~/.local/share/plasma/plasmoids/com.astrasparkle.sparklestation
  ```
- 链接目标必须是包含 `metadata.json` 与 `contents/` 的仓库根目录。
- 新增或删除部件后如需让“添加部件”列表刷新，重启 `plasma-plasmashell.service`；
  仅修改已有 QML 时通常保存后重新打开弹窗即可看到变化。
- 卸载只删除链接本身，仓库内容不受影响。
