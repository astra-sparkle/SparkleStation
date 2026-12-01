# Sparkle Station 界面笔记

## 展开视图的卡片组件

- 实现文件：`contents/ui/styles/CardView.qml`，由 `contents/ui/main.qml` 的 `GridView` 委托实例化，
  用于在展开视图中把每个状态图标渲染为一张选项卡片。
- 结构：`Kirigami.ShadowedRectangle`（背景、描边、阴影）+ 图标 / 标题 / 描述 + `MouseArea`；
  对外暴露 `clicked`、`hovered`、`pressed`，并支持键盘回车 / 空格与 `Accessible` 语义。

## 属性来源

尽可能使用 Plasma / Kirigami 提供的数值，避免自行写死：

| 属性 | 来源 |
| --- | --- |
| 圆角 | `Kirigami.Units.cornerRadius`（读取 Plasma 样式提示），旧版本回退 `gridUnit / 4` |
| 间距、图标尺寸、动画时长 | `Kirigami.Units.smallSpacing` / `iconSizes` / `shortDuration` |
| 阴影 | `Kirigami.ShadowedRectangle` 的 `shadow.size` / `color` / `yOffset` |
| 颜色 | 继承的 `QQuickItem.palette`（QPalette） |

## 为什么主题色要用 QPalette

`Kirigami.Theme.highlightColor` 会经过配色方案的语义映射：部分旧配色方案（例如 Orchis）没有按新标准提供
动态强调色，Kirigami 便会回退到 Plasma 默认蓝，与系统实际主题色不一致。

因此卡片直接读取继承自小组件的 `QPalette`：

| 角色 | 用途 |
| --- | --- |
| `base` | 卡片底色（内容表面，在弹窗窗口色之上可区分） |
| `text` | 卡片文字 |
| `mid` | 描边 |
| `highlight` | 强调色，用于悬停 / 按下 / 焦点描边 |
| `highlightedText` | 强调前景 |

悬停与按下状态用 `mixColor(base, highlight, 0.12 / 0.24)` 做线性混色，而不是直接叠加半透明色，
以免在深浅主题下发灰或失去对比度。

## 注意事项

- 不要在组件内声明名为 `palette` 的自定义属性，否则会遮蔽 `QQuickItem.palette` 内建属性；
  直接使用继承值即可（`QtQuick/Palette` 自 Qt 6.0 起提供，Plasma 6 环境满足要求）。
- 若脱离小组件单独预览、`palette` 为空，颜色回退到 `Kirigami.Theme` 对应角色，仅用于预览。
- 数据约定：`statusItems` 每项至少提供 `icon`，可选 `name` 作为卡片标题；
  点击卡片时 `main.qml` 发出 `statusItemActivated(item)`，后续接入图标动作时在 `main.qml` 中处理。

## 剪贴板提供器设置

- 配置文件：`contents/config/main.xml` 的 `General/clipboardProvider`（Bool，默认 `true`）；
  设置页：`contents/ui/configGeneral.qml`（`KCM.SimpleKCM` + `Kirigami.FormLayout`）。
- 运行时：`main.qml` 用 `Loader` 按开关加载 `contents/ui/ClipboardProvider.qml`；关闭时完全不创建
  任何与剪贴板相关的对象，与 Plasma 剪贴板小组件是否存在无关。
- 该文件导入 `org.kde.plasma.private.clipboard` 并实例化 `KlipperInterface`。构造该对象会调用
  `Klipper::self()`，把 `org.kde.klipper` 注册到会话总线并启动剪贴板历史；Plasma 剪贴板小组件加载的
  是同一进程内的同一单例，因此不会重复注册，也不会抢占或破坏已启用的剪贴板小组件。
- 私有模块不可用时，`Loader` 进入 `Error` 状态并输出警告；设置页用 `Qt.createComponent` 编译探针
  （只编译不实例化）检测同一问题，并在页面上显示错误信息，开关保持用户选择。
- 已知限制：`Klipper` 从不调用 `unregisterService`，因此关闭开关后总线上的 `org.kde.klipper` 名称可能
  残留到 plasmashell 退出；这与 Plasma 自身移除剪贴板小组件的行为一致，重新开启会复用同一名称。

