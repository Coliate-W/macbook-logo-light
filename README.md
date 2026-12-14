# Logo Light

一个原生 macOS 小 app，用于开关支持机型的 MacBook Pro 背面 Apple logo 灯。

## 支持机型

仅适用于带 PROLED XDR 显示屏的 2026 款 14 英寸和 16 英寸 MacBook Pro，机型标识为 `Mac17,10`、`Mac17,11`、`Mac17,12` 或 `Mac17,13`。普通款 MacBook Pro 没有可控制的背面 logo 灯，app 会禁用按钮并显示当前机型。

## 构建和打开

需要 macOS 13 或更新版本，以及 Swift 工具链。运行：

```sh
./build-app.sh
open "build/Logo Light.app"
```

点击“开灯”或“关灯”后，macOS 会弹出管理员授权对话框。此设置影响这台 Mac 上的所有用户。开灯操作会恢复系统默认行为；关灯操作会按 Apple 文档将 `LEBacklightMode` 设为 `0`。

Apple 官方说明：[关于带 PROLED XDR 显示屏的 MacBook Pro 上的发光 Apple logo](https://support.apple.com/en-us/149248)。
