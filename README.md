# Logo Light

一个原生 macOS app，用于开关支持机型的 MacBook Pro 背面 Apple logo 灯。

## 支持机型

仅适用于带 PROLED XDR 显示屏的 2026 款 14 英寸和 16 英寸 MacBook Pro，机型标识为 `Mac17,10`、`Mac17,11`、`Mac17,12` 或 `Mac17,13`。普通款 MacBook Pro 没有可控制的背面 logo 灯，app 会禁用按钮并显示当前机型。

## 构建和打开

需要 macOS 13 或更新版本，以及 Swift 工具链。运行：

```sh
./build-app.sh
open "build/Logo Light.app"
```

首次操作时，macOS 会请求允许 Logo Light 后台助手。助手由 `SMAppService` 注册为按需启动的系统服务，只接受当前登录用户的连接，并只读写 Apple 的 `LEBacklightMode` 偏好项。允许后，开关会通过本机 XPC 调用助手，不再每次请求管理员密码。此系统级设置会影响这台 Mac 上的所有用户。

开灯会删除 `LEBacklightMode` 覆盖值，恢复系统默认行为；关灯会将该值设为 `0`。两个按钮会根据助手读取到的实际系统状态切换高亮；状态还未读取时不会预先高亮任一按钮。app 图标由 `Scripts/GenerateAppIcon.swift` 生成，并随构建嵌入 `.app`。

Apple 官方说明：[关于带 PROLED XDR 显示屏的 MacBook Pro 上的发光 Apple logo](https://support.apple.com/en-us/149248)。
