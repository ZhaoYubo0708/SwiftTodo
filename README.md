# 小小待办 · SwiftTodo

一个用 Swift 和 SwiftUI 编写的简单 macOS 待办清单，适合学习原生窗口、状态管理和本地 JSON 存储。

## 功能

- 输入任务后按回车或点击“添加”
- 点击圆圈切换完成状态
- 删除任务、筛选未完成任务
- 自动保存，退出后再次打开可恢复任务
- 跟随系统的浅色或深色外观

## 在本机运行

需要 macOS 14 或更新版本，以及 Swift 工具链（可安装 Xcode Command Line Tools）。无第三方依赖。

下载项目后，在项目文件夹中运行：

```sh
zsh build.command
```

脚本会编译、进行本地临时签名并打开“小小待办.app”。之后可以直接双击该应用。

脚本优先使用本机已安装的 macOS 15.4 SDK，否则使用当前工具链的默认 SDK。请确保 Swift 编译器与 SDK 兼容。
程序当前已在 Apple Silicon Mac 上编译和验证，其他环境尚未实测。

## 检查基本功能

```sh
zsh build.command --test
```

自测使用临时目录，检查添加任务、忽略空白、切换完成状态、本地保存与恢复、删除任务，不修改日常使用的数据。

## 文件说明

| 文件 | 用途 |
| --- | --- |
| `main.swift` | SwiftUI 界面、任务模型、本地存储和基本自测 |
| `Info.plist` | macOS 应用信息 |
| `build.command` | 编译、签名、启动或自测 |

## 数据保存

任务保存在 `~/Library/Application Support/SwiftTodo/tasks.json`，程序不调用网络服务。
删除任务会立即更新本地文件；目前没有撤销功能。编译产物和任务数据不会纳入本仓库。

## 开发说明

这是一个小型学习项目，使用 Codex 辅助生成和整理。目前不包含云同步、提醒或任务编辑功能。

## 许可证

MIT，详见 [LICENSE](LICENSE)。
